"""Reddit promo-code fulfillment bot for LinguaTomo Plus test codes.

Checks Reddit for people asking for a test code (comments on our LinguaTomo posts, chat
requests, and replies in chat threads), hands out one unused Google Play promo code per
person, and sends it by Reddit chat. No Reddit API keys are needed: it drives the logged-in
Chrome through the local Browser MCP daemon and talks to Reddit Chat's Matrix endpoint from
inside the reddit.com page.

Usage:
  python scripts/reddit_bot.py --status
  python scripts/reddit_bot.py --dry-run        # gather and show what would happen; no messages
  python scripts/reddit_bot.py --init           # save the baseline (existing chats/comments), send nothing
  python scripts/reddit_bot.py --send           # deliver codes (max 5 per run, 10 per day)
  python scripts/reddit_bot.py --send --max 1   # extra careful manual run

Requirements:
  - Chrome open and signed in to Reddit as u/jadax, with the Browser MCP extension connected
  - Chrome signed in to Google Play (for the codes, only needed when the recipient redeems)
  - Python 3.10+, Node.js
"""
from __future__ import annotations

import argparse
import base64
import csv
import json
import random
import re
import subprocess
import sys
import time
from datetime import datetime, date
from pathlib import Path

if sys.stdout is not None:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
if sys.stderr is not None:
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parents[1]
BOT_DIR = ROOT / "marketing" / "reddit-bot"
CODES_CSV = ROOT / "marketing" / "promo-codes" / "linguatomo-plus-lifetime-50-2026-12-30.csv"
LEDGER = BOT_DIR / "ledger.csv"
STATE_FILE = BOT_DIR / "state.json"
WATCHLIST = BOT_DIR / "watchlist.json"
LOG_FILE = BOT_DIR / "bot.log"
CLI_JS = ROOT / "tool" / "bmcp_cli.mjs"

REDDIT_USER = "jadax"
PLAY_URL = "https://play.google.com/store/apps/details?id=com.astraiva.linguatomo"
POST_REGEX = r"linguatomo|japanese|hiragana|katakana|jlpt|kana"
REDEEM_URL = "https://play.google.com/redeem"
MAX_PER_RUN = 5
MAX_PER_DAY = 10
PAUSE_BETWEEN_SENDS = 6

LEDGER_FIELDS = [
    "username", "matrix_user", "code", "source", "request_text", "request_url",
    "requested_at", "delivered_at", "delivery_method", "room_id", "status", "notes",
]

STATE_DEFAULT = {
    "initialized": False,
    "known_invites": [],
    "last_event_ts": 0,
    "seen_comments": [],
    "delivered": {"date": "", "count": 0},
    "last_run": None,
}


def now_ms() -> int:
    return int(time.time() * 1000)


def today_str() -> str:
    return date.today().isoformat()


def log(message: str) -> None:
    line = f"{datetime.now().strftime('%Y-%m-%d %H:%M:%S')} {message}"
    print(line, flush=True)
    BOT_DIR.mkdir(parents=True, exist_ok=True)
    with LOG_FILE.open("a", encoding="utf-8") as fh:
        fh.write(line + "\n")


def mask_code(code: str) -> str:
    if not code:
        return "(none)"
    return code[:3] + "***" + code[-1:] if len(code) > 6 else "***"


def read_json(path: Path, default):
    if not path.exists():
        return default
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return default


def save_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)


def read_codes() -> list[str]:
    if not CODES_CSV.exists():
        raise SystemExit(f"Promo codes CSV not found: {CODES_CSV}")
    raw = CODES_CSV.read_text(encoding="utf-8-sig").splitlines()
    codes = []
    for row in csv.reader(raw):
        if not row:
            continue
        value = row[0].strip()
        if not value or value.lower() == "promotion code":
            continue
        codes.append(value)
    return codes


def read_ledger() -> list[dict]:
    if not LEDGER.exists():
        return []
    with LEDGER.open("r", encoding="utf-8-sig", newline="") as fh:
        return list(csv.DictReader(fh))


def append_ledger(row: dict) -> None:
    exists = LEDGER.exists()
    LEDGER.parent.mkdir(parents=True, exist_ok=True)
    with LEDGER.open("a", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=LEDGER_FIELDS)
        if not exists:
            writer.writeheader()
        clean = {k: str(row.get(k, "") or "").replace("\r", " ").replace("\n", " ").strip() for k in LEDGER_FIELDS}
        writer.writerow(clean)


def used_codes() -> set[str]:
    return {r.get("code", "").strip() for r in read_ledger() if r.get("status") == "delivered" and r.get("code")}


def known_users() -> dict[str, dict]:
    users: dict[str, dict] = {}
    for r in read_ledger():
        if r.get("username"):
            users[r["username"].lower()] = r
        if r.get("matrix_user"):
            users[r["matrix_user"].lower()] = r
    return users


def next_known_invites(state: dict, data: dict) -> list[str]:
    """Keep old known invites plus current ones, except brand new invites that failed to join."""
    prev = set(state.get("known_invites", []))
    current = set(data.get("invites_current", []) or [])
    new = data.get("new_invites", []) or []
    new_ids = {rec.get("room_id") for rec in new}
    joined_new = {rec.get("room_id") for rec in new if rec.get("joined")}
    keep = prev | (current - new_ids) | joined_new
    return sorted(x for x in keep if x)


def next_unused_code() -> str | None:
    used = used_codes()
    for code in read_codes():
        if code not in used:
            return code
    return None


# ---------- Browser bridge ----------

class BotError(RuntimeError):
    pass


def run_eval(js_file: Path, payload: dict, timeout_ms: int = 150000) -> dict:
    js = js_file.read_text(encoding="utf-8")
    js_b64 = base64.b64encode(js.encode("utf-8")).decode("ascii")
    in_b64 = base64.b64encode(json.dumps(payload, ensure_ascii=False).encode("utf-8")).decode("ascii")
    wrapper = (
        "async () => { const dec = (s) => new TextDecoder().decode(Uint8Array.from(atob(s), (c) => c.charCodeAt(0))); "
        "const fn = (0, eval)('(' + dec('" + js_b64 + "') + ')'); "
        "const res = await fn(JSON.parse(dec('" + in_b64 + "'))); "
        "return 'REDDITBOT:' + JSON.stringify(res); }"
    )
    commands = (
        "tab new https://www.reddit.com/settings/profile\n"
        "wait 3500\n"
        f'eval "{wrapper}"\n'
        "tab close\n"
    )
    proc = subprocess.run(
        ["node", str(CLI_JS), "--stdin", "--json", str(timeout_ms)],
        input=commands.encode("utf-8"),
        capture_output=True,
        timeout=timeout_ms / 1000 + 30,
        cwd=str(ROOT),
    )
    out = proc.stdout.decode("utf-8", errors="replace").strip()
    err = proc.stderr.decode("utf-8", errors="replace").strip()
    if not out:
        raise BotError(f"browser bridge gave no output (exit {proc.returncode}): {err[:300]}")
    try:
        envelope = json.loads(out.splitlines()[-1])
    except Exception as exc:
        raise BotError(f"browser bridge returned bad JSON: {exc}: {out[:300]}")
    text = envelope.get("text", "")
    if envelope.get("isError"):
        raise BotError("browser batch failed: " + text[-400:])
    for line in text.splitlines():
        line = line.strip()
        if line.startswith('"REDDITBOT:'):
            try:
                decoded = json.loads(line)
            except Exception:
                continue
            if isinstance(decoded, str) and decoded.startswith("REDDITBOT:"):
                return json.loads(decoded[len("REDDITBOT:"):])
    raise BotError("no bot result in browser output: " + text[-400:])


def gather(payload: dict) -> dict:
    return run_eval(BOT_DIR / "gather.js", payload)


def send_actions(actions: list[dict]) -> list[dict]:
    if not actions:
        return []
    result = run_eval(BOT_DIR / "send.js", {"actions": actions})
    return result.get("results", [])


# ---------- Intent detection ----------

CODE_WORD = re.compile(r"\b(code|codes|promo|voucher|coupon)\b", re.I)
TEST_TRY = re.compile(r"\b(test|testing|tester|try|beta|trial)\b", re.I)
APP_WORD = re.compile(r"\b(app|plus|it|this|version|build|out|linguatomo|lingua\s?tomo|japanese|japanese app|course)\b", re.I)
INTEREST = re.compile(
    r"\b(me|please|pls|plz|interested|yes|yep|yeah|sure|would love|i'?d love|i'?d like|i would like|"
    r"want|send|share|give|dm|message|sign me up|count me in|happy to)\b",
    re.I,
)
ASK = re.compile(r"\b(can i|could i|may i|any chance|do you have|would you|mind sending|send me|dm me|message me)\b", re.I)
NEGATIVE = re.compile(
    r"\b(no thanks|no thank you|not interested|don'?t want|do not want|don'?t need|do not need|no need|scam|spam|trash|garbage|worst)\b|"
    r"\bno\s+(plus|promo|test)?\s*codes?\b",
    re.I,
)
# The Reddit account is shared by several apps, so a DM only counts as a LinguaTomo request
# when it mentions something Japanese-learning related. Everything else goes to manual review.
LINGUA_KEYWORDS = re.compile(
    r"\b(lingua\s?tomo|linguatomo|japanese|hiragana|katakana|kanji|jlpt|kana|grammar|lesson|lessons|vocab|vocabulary|snap\s*&\s*grade|photo checks?)\b|linguatomo",
    re.I,
)
ALREADY_DM = re.compile(
    r"\b(sent|dropped|slid)\b.{0,24}\b(dm|dms|message|msg|chat)\b|"
    r"\b(dm|dmed|messaged)\s+(you|u)\b|"
    r"\bi\s+(just\s+)?(dm|dmed|messaged|chatted)\b|"
    r"\bcheck\s+(your|ur)\s+(dm|dms|messages|inbox|chat)\b",
    re.I,
)


def looks_like_code_request(body: str, *, replied_to_me: bool = False, dm: bool = False) -> bool:
    """Conservative classifier. Returns True only for clear asks or likely testers."""
    if not body:
        return False
    text = " ".join(body.strip().split())
    low = text.lower()
    if NEGATIVE.search(low):
        return False
    # "sent you a dm" means the request arrives through chat, not that we should start a new chat.
    if ALREADY_DM.search(low):
        return False
    if len(text) > 700:
        return False
    if CODE_WORD.search(low) and (
        INTEREST.search(low) or ASK.search(low) or TEST_TRY.search(low) or dm
        or re.search(r"\b(any|left|available|still|more)\b", low)
        or re.search(r"\bfor (me|my|test|testing|a test|this|the app|linguatomo)\b", low)
    ):
        return True
    if TEST_TRY.search(low) and APP_WORD.search(low):
        return True
    if dm and len(text) <= 180 and (INTEREST.search(low) or ASK.search(low) or len(text) <= 40):
        return True
    if replied_to_me and len(text) <= 220 and (INTEREST.search(low) or ASK.search(low)):
        return True
    if len(text) <= 80 and (INTEREST.search(low) or ASK.search(low)) and not re.search(r"\b(link|website|github|source|repo)\b", low):
        return True
    return False


def looks_like_dm_request(text: str) -> bool:
    """DM requests must mention LinguaTomo or Japanese learning; the account is shared."""
    if not text or not text.strip():
        return False
    if NEGATIVE.search(text):
        return False
    if not LINGUA_KEYWORDS.search(text):
        return False
    if len(text.strip()) <= 180:
        return True
    return looks_like_code_request(text, dm=True)


# ---------- Message templates (plain, human) ----------

def comment_dm(username: str, subreddit: str, code: str) -> str:
    where = f" on r/{subreddit}" if subreddit else ""
    return (
        f"hey u/{username}, saw your comment{where}. here's a free Plus test code for LinguaTomo: {code}\n\n"
        f"redeem it at play.google.com/redeem (or Play Store > profile pic > Payments & subscriptions > Redeem code). "
        f"just use the Google account you have on Play. it turns on unlimited Snap & Grade photo checks and cloud backup.\n\n"
        f"it's a test code, so no review needed. if something breaks or feels off, reply here and tell me. "
        f"if Play says it isn't active yet, wait a little and try again, the batch opens on 31 Dec."
    )


def request_reply(username: str, code: str) -> str:
    hello = f"hey u/{username}" if username else "hey"
    return (
        f"{hello}, thanks for the message. here's a free Plus test code for LinguaTomo: {code}\n\n"
        f"redeem at play.google.com/redeem (or Play Store > profile pic > Payments & subscriptions > Redeem code). "
        f"use the Google account you have on Play. it turns on unlimited Snap & Grade photo checks and cloud backup.\n\n"
        f"it's for testing, so no review needed. if anything breaks or feels weird, just reply here and tell me what happened. "
        f"if Play says it isn't active yet, wait a little and try again, the batch opens on 31 Dec."
    )


# ---------- Main flows ----------

def do_status() -> int:
    codes = read_codes()
    ledger = read_ledger()
    used = used_codes()
    state = read_json(STATE_FILE, dict(STATE_DEFAULT))
    day = state.get("delivered", {})
    count_today = day.get("count", 0) if day.get("date") == today_str() else 0
    print(f"Codes total: {len(codes)}")
    print(f"Delivered: {len(used)}")
    print(f"Remaining: {len(codes) - len(used)}")
    print(f"Sent today: {count_today} / {MAX_PER_DAY}")
    print(f"Ledger entries: {len(ledger)}")
    for row in ledger[-10:]:
        print(f"  {row.get('delivered_at','')}  u/{row.get('username','?')}  {row.get('source','?')}  {mask_code(row.get('code',''))}  {row.get('status','')}")
    if state.get("last_run"):
        print(f"Last run: {state['last_run']}")
    print("Initialized: " + ("yes" if state.get("initialized") else "no (run --init once)"))
    return 0


def baseline_payload(extra_threads: list[dict]) -> dict:
    state = read_json(STATE_FILE, dict(STATE_DEFAULT))
    return {
        "me": REDDIT_USER,
        "known_invites": state.get("known_invites", []),
        "last_event_ts": now_ms(),
        "seen_comments": [c.get("id", "") for c in state.get("seen_comments_list", [])],
        "extra_threads": extra_threads,
        "join_new_invites": False,
        "post_regex": POST_REGEX,
    }


def load_extra_threads() -> list[dict]:
    data = read_json(WATCHLIST, {"extra_threads": []})
    return data.get("extra_threads", []) if isinstance(data, dict) else []


def refresh_token_page() -> None:
    """Open the Reddit chat page once so its script refreshes the Matrix token in localStorage."""
    commands = "tab new https://www.reddit.com/chat/requests\nwait 7000\nget title\ntab close\n"
    try:
        subprocess.run(
            ["node", str(CLI_JS), "--stdin", "--json", "60000"],
            input=commands.encode("utf-8"),
            capture_output=True,
            timeout=90,
            cwd=str(ROOT),
        )
    except Exception as exc:
        log(f"token refresh attempt failed: {exc}")


def do_init() -> int:
    state = read_json(STATE_FILE, dict(STATE_DEFAULT))
    started = now_ms()
    extra = load_extra_threads()
    data = gather({
        "me": REDDIT_USER,
        "known_invites": [],
        "last_event_ts": 0,
        "seen_comments": [],
        "extra_threads": extra,
        "join_new_invites": False,
        "post_regex": POST_REGEX,
    })
    if not data.get("invites_current") and any("matrix_sync" in e for e in data.get("errors", [])):
        raise BotError("Could not read Reddit chat. Open reddit.com/chat in Chrome once, then run --init again. Errors: " + "; ".join(data.get("errors", [])))
    comment_ids = [c["id"] for c in data.get("comments", [])]
    state.update({
        "initialized": True,
        "known_invites": data.get("invites_current", []),
        "last_event_ts": started,
        "seen_comments": comment_ids[-400:],
        "delivered": {"date": today_str(), "count": 0},
        "last_run": datetime.now().isoformat(timespec="seconds"),
    })
    save_json(STATE_FILE, state)
    print(f"Baseline saved: {len(state['known_invites'])} existing chat requests ignored, {len(comment_ids)} existing comments marked seen, watching {len(data.get('threads_watched', []))} post(s).")
    print("Watched posts:")
    for th in data.get("threads_watched", []):
        print(f"  r/{th.get('subreddit')}  {th.get('id')}  {th.get('title')}")
    if data.get("errors"):
        print("Gather notes: " + "; ".join(data["errors"][:5]))
    return 0


def do_check(send: bool, max_per_run: int) -> int:
    state = read_json(STATE_FILE, dict(STATE_DEFAULT))
    extra = load_extra_threads()
    started = now_ms()
    started_local = datetime.now().isoformat(timespec="seconds")

    if send and not state.get("initialized"):
        print("Not initialized. Saving the baseline first; nothing is sent on this run.")
        do_init()
        return 0

    if send:
        initial_left = len(read_codes()) - len(used_codes())
        if initial_left <= 0:
            log("No unused codes left. Add more codes to the CSV before running.")
            return 1
        day_state = state.get("delivered", {"date": "", "count": 0})
        if day_state.get("date") == today_str() and int(day_state.get("count", 0)) >= MAX_PER_DAY:
            log(f"Daily cap reached ({MAX_PER_DAY}). Not checking Reddit this run.")
            return 0

    payload = {
        "me": REDDIT_USER,
        "known_invites": state.get("known_invites", []),
        "last_event_ts": state.get("last_event_ts", 0) if state.get("initialized") else now_ms(),
        "seen_comments": state.get("seen_comments", []),
        "extra_threads": extra,
        "join_new_invites": bool(send),
        "post_regex": POST_REGEX,
    }

    data = gather(payload)
    errors = data.get("errors", []) or []
    if any(e.startswith("matrix_sync_401") for e in errors):
        log("Reddit chat token expired. Opening the chat page once to refresh it.")
        refresh_token_page()
        data = gather(payload)
        errors = data.get("errors", []) or []
    if not data.get("invites_current") and any(e.startswith("matrix_sync") for e in errors):
        log("Could not read Reddit chat: " + "; ".join(errors))
        return 2
    if errors:
        log("Gather notes: " + "; ".join(errors[:6]))

    users = known_users()
    codes_left = len(read_codes()) - len(used_codes())
    deliv = state.get("delivered", {"date": "", "count": 0})
    if deliv.get("date") != today_str():
        deliv = {"date": today_str(), "count": 0}
    sent_today = int(deliv.get("count", 0))

    actions: list[dict] = []
    planned_logs: list[str] = []
    handled_comment_ids: set[str] = set()
    followups: list[str] = []
    scheduled_users: set[str] = set()
    overflow = False

    def can_send_more() -> bool:
        return len(actions) < max_per_run and (sent_today + len(actions)) < MAX_PER_DAY and codes_left > len(actions)

    # 1. New chat requests (invites)
    for rec in data.get("new_invites", []):
        inviter = (rec.get("inviter") or "").strip()
        inviter_matrix = rec.get("inviter_matrix") or ""
        key = inviter.lower() if inviter else inviter_matrix.lower()
        msgs = rec.get("messages", []) or []
        text = "\n".join(m.get("body", "") for m in msgs).strip()
        if key and key in users:
            followups.append(f"u/{inviter or key} sent a new chat request but already has a code ({mask_code(users[key].get('code',''))}).")
            continue
        if not rec.get("joined"):
            if send:
                log(f"New chat request from {inviter or inviter_matrix} could not be opened: {rec.get('join_error') or rec.get('messages_error') or 'unknown'}")
            else:
                planned_logs.append(f"[dry-run] new chat request from u/{inviter or inviter_matrix}: would open and check the message")
            continue
        if not msgs:
            log(f"New chat request from {inviter or inviter_matrix} opened but had no readable message ({rec.get('messages_error','')}).")
            continue
        if not looks_like_dm_request(text):
            log(f"New chat request from u/{inviter or inviter_matrix} left for manual review: {text[:120]!r}")
            continue
        if not can_send_more():
            overflow = True
            log("Cap reached before replying to a chat request; it will be picked up on the next run.")
            continue
        scheduled_users.add(key)
        if send:
            actions.append({
                "id": f"invite:{rec.get('room_id')}",
                "type": "matrix_reply",
                "room_id": rec.get("room_id"),
                "username": inviter,
                "body": request_reply(inviter, "{{CODE}}"),
                "_meta": {
                    "username": inviter, "matrix_user": inviter_matrix, "source": "dm_request",
                    "request_text": text[:300], "request_url": "Reddit chat request", "room_id": rec.get("room_id"),
                    "delivery_method": "chat_reply", "requested_at": "",
                },
            })
        planned_logs.append(f"[{ 'send' if send else 'dry-run' }] chat request from u/{inviter or inviter_matrix}: {text[:90]!r}")

    # 2. New messages in existing DM rooms
    seen_rooms: set[str] = set()
    for msg in data.get("joined_messages", []):
        room = msg.get("room_id") or ""
        sender = (msg.get("sender_name") or "").strip()
        key = sender.lower() if sender else (msg.get("sender_matrix") or "").lower()
        body = (msg.get("body") or "").strip()
        if not key or not body:
            continue
        if key in users:
            followups.append(f"u/{sender or key} replied in chat: {body[:160]!r}")
            continue
        if room in seen_rooms:
            continue
        if not looks_like_dm_request(body):
            log(f"Chat message from u/{sender or key} left for manual review: {body[:120]!r}")
            continue
        if not can_send_more():
            overflow = True
            log("Cap reached before replying in chat; message stays for the next run.")
            continue
        seen_rooms.add(room)
        scheduled_users.add(key)
        if send:
            actions.append({
                "id": f"room:{room}",
                "type": "matrix_reply",
                "room_id": room,
                "username": sender,
                "body": request_reply(sender, "{{CODE}}"),
                "_meta": {
                    "username": sender, "matrix_user": msg.get("sender_matrix") or "", "source": "chat_message",
                    "request_text": body[:300], "request_url": "Reddit chat", "room_id": room,
                    "delivery_method": "chat_reply", "requested_at": "",
                },
            })
        planned_logs.append(f"[{ 'send' if send else 'dry-run' }] chat message from u/{sender or key}: {body[:90]!r}")

    # 3. Comments on our posts
    comments = sorted(data.get("comments", []), key=lambda c: c.get("created_utc", 0))
    seen_this_run: set[str] = set()
    for c in comments:
        author = (c.get("author") or "").strip()
        body = (c.get("body") or "").strip()
        cid = c.get("id") or ""
        if not author or not body or not cid:
            continue
        if not looks_like_code_request(body, replied_to_me=bool(c.get("replied_to_me")), dm=False):
            handled_comment_ids.add(cid)
            continue
        if author.lower() in users or author.lower() in seen_this_run or author.lower() in scheduled_users:
            handled_comment_ids.add(cid)
            continue
        if not can_send_more():
            log(f"Cap reached; comment {cid} by u/{author} will be picked up on the next run.")
            continue
        seen_this_run.add(author.lower())
        scheduled_users.add(author.lower())
        if send:
            actions.append({
                "id": f"comment:{cid}",
                "type": "matrix_send_new",
                "username": author,
                "body": comment_dm(author, c.get("subreddit", ""), "{{CODE}}"),
                "_comment_id": cid,
                "_meta": {
                    "username": author, "matrix_user": "", "source": "comment",
                    "request_text": body[:300],
                    "request_url": f"https://www.reddit.com/r/{c.get('subreddit','')}/comments/{c.get('thread_id','')}/comment/{cid}/",
                    "room_id": "", "delivery_method": "chat_request",
                    "requested_at": datetime.utcfromtimestamp(c.get("created_utc", 0)).isoformat(timespec="seconds"),
                },
            })
        planned_logs.append(f"[{ 'send' if send else 'dry-run' }] comment by u/{author} on r/{c.get('subreddit','')}: {body[:90]!r}")

    for line in planned_logs:
        log(line)

    if not actions:
        # Nothing to send. Persist what we saw so it is not re-read forever.
        if send:
            new_seen = sorted(set(state.get("seen_comments", [])) | handled_comment_ids | {c["id"] for c in comments})
            state.update({
                "known_invites": next_known_invites(state, data),
                "last_event_ts": started - 3000,
                "seen_comments": new_seen[-600:],
                "delivered": deliv,
                "last_run": started_local,
            })
            save_json(STATE_FILE, state)
        for line in followups:
            log("Follow-up (no auto reply): " + line)
        log("No new code requests to deliver." if send else "Dry run finished. No messages were sent and state was not changed.")
        return 0

    if not send:
        for line in followups:
            log("Follow-up (no auto reply): " + line)
        log(f"Dry run: {len(actions)} request(s) would get a code. Run with --send to deliver.")
        return 0

    # Real delivery: assign a unique code per action, send one by one, record only successes.
    new_seen = set(state.get("seen_comments", [])) | handled_comment_ids
    successes = 0
    failures = 0
    last_ts = started - 3000
    for idx, action in enumerate(actions):
        code = next_unused_code()
        if not code:
            log("No unused codes left. Stopping.")
            break
        meta = action.pop("_meta", {})
        comment_id = action.pop("_comment_id", None)
        action["body"] = action.get("body", "{{CODE}}").replace("{{CODE}}", code)
        if idx > 0:
            time.sleep(PAUSE_BETWEEN_SENDS)
        try:
            results = send_actions([action])
        except Exception as exc:
            failures += 1
            log(f"Sending to u/{action.get('username')} failed at browser level: {exc}")
            continue
        res = results[0] if results else {"ok": False, "error": "no_result"}
        if res.get("ok"):
            successes += 1
            if comment_id:
                new_seen.add(comment_id)
            row = dict(meta)
            row.update({
                "code": code,
                "delivered_at": datetime.now().isoformat(timespec="seconds"),
                "room_id": res.get("room_id") or meta.get("room_id", ""),
                "matrix_user": res.get("matrix_user") or meta.get("matrix_user", ""),
                "status": "delivered",
            })
            append_ledger(row)
            log(f"Delivered a code to u/{row.get('username')} via {row.get('delivery_method')} (code {mask_code(code)}).")
        else:
            failures += 1
            log(f"Could not deliver to u/{action.get('username')}: {res.get('stage','')} {res.get('error','')}")

    new_seen_sorted = sorted(new_seen)
    if successes:
        deliv = {"date": today_str(), "count": sent_today + successes}
    state.update({
        "known_invites": next_known_invites(state, data),
        "last_event_ts": last_ts if (failures == 0 and not overflow) else state.get("last_event_ts", 0),
        "seen_comments": new_seen_sorted[-600:],
        "delivered": deliv,
        "last_run": started_local,
    })
    save_json(STATE_FILE, state)
    for line in followups:
        log("Follow-up (no auto reply): " + line)
    log(f"Run finished. Delivered {successes} code(s), {failures} failure(s). Sent today: {deliv.get('count', 0)}/{MAX_PER_DAY}. Codes remaining: {len(read_codes()) - len(used_codes())}.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Reddit code fulfillment bot for LinguaTomo Plus test codes")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--status", action="store_true", help="show code pool and recent deliveries")
    group.add_argument("--init", action="store_true", help="save the baseline of existing chats/comments (sends nothing)")
    group.add_argument("--dry-run", action="store_true", help="check for requests without sending or changing state")
    group.add_argument("--send", action="store_true", help="deliver codes to new requests")
    parser.add_argument("--max", type=int, default=MAX_PER_RUN, help="max codes to send this run")
    args = parser.parse_args()

    try:
        if args.status:
            return do_status()
        if args.init:
            return do_init()
        return do_check(send=bool(args.send), max_per_run=max(1, min(args.max, MAX_PER_RUN)))
    except BotError as exc:
        log(f"Bot error: {exc}")
        return 2
    except KeyboardInterrupt:
        return 130


if __name__ == "__main__":
    sys.exit(main())
