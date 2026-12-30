#!/usr/bin/env python3
"""Hand out LinguaTomo Plus lifetime promo codes, one per person, without leaks.

The code CSV and tracking file live in `marketing/promo-codes/` and are ignored
by git because the repository is public.

Quick start (manual):
    python tool/promo_codes.py status
    python tool/promo_codes.py assign --recipient u/example --channel reddit-comment --source <permalink>
    python tool/promo_codes.py add-thread --url <reddit post url>

Automatic Reddit replies and DMs (needs a free Reddit script app):
    set REDDIT_CLIENT_ID=...
    set REDDIT_CLIENT_SECRET=...
    set REDDIT_USERNAME=jadax
    set REDDIT_PASSWORD=...
    python tool/promo_codes.py process
    python tool/promo_codes.py watch --interval 180

When credentials are missing, `process --input comments.json` still reads a
saved comment list, assigns codes and writes ready-to-send messages to
`marketing/promo-codes/outbox/`. No code is ever posted in public: the code goes
by private message and the public reply only says a message was sent.
"""
from __future__ import annotations

import argparse
import base64
import csv
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASE = ROOT / "marketing" / "promo-codes"
DEFAULT_CODES = BASE / "linguatomo-plus-lifetime-50-2026-12-30.csv"
DEFAULT_TRACKING = BASE / "tracking.csv"
DEFAULT_OUTBOX = BASE / "outbox"
DEFAULT_THREADS = BASE / "reddit-threads.json"

FIELDS = [
    "code",
    "recipient",
    "channel",
    "source",
    "thread",
    "comment_id",
    "status",
    "assigned_at",
    "sent_at",
    "note",
]

USER_AGENT = "windows:linguatomo-promo-codes:1.0 (by /u/jadax)"
DM_SUBJECT = "Your LinguaTomo Plus code"

NEGATIVE_CONTEXT = re.compile(
    r"(source code|codebase|open[- ]source|github|qr code|code review|coding|no code|promo codes? (?:are|were) public)",
    re.I,
)
CODE_WORD = re.compile(r"\bcode(s)?\b", re.I)
ASK_WORD = re.compile(
    r"\b(send|dm|pm|message|want|like|love|need|please|pls|could i|can i|may i|give|share|try|test|testing|interested|yes|sure)\b",
    re.I,
)
SEND_ONE = re.compile(r"\b(send|dm|pm|message|give|share)\b.{0,25}\b(one|it|me|code)\b", re.I)
WANT_ONE = re.compile(r"\b(want|like|love|try|test|testing|interested|need)\b.{0,25}\b(one|it|this|plus|lifetime)\b", re.I)
DIRECT_CODE = re.compile(r"(?:\b(send|dm|pm|message|want|like|love|need|please|pls|could i|can i|may i|give|share|try|test)\b.{0,30}\bcode|\bcode\b.{0,30}\b(please|pls|dm|pm|send|try|test|me)\b)", re.I)


def now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def normalize_recipient(value: str) -> str:
    value = value.strip()
    if not value:
        raise SystemExit("recipient is required")
    if value.lower().startswith(("u/", "/u/")):
        return "u/" + value.split("/")[-1]
    return value


def display_name(recipient: str) -> str:
    return recipient[2:] if recipient.lower().startswith("u/") else recipient


def slug(value: str) -> str:
    clean = re.sub(r"[^a-zA-Z0-9]+", "-", value.strip().lower()).strip("-")
    return clean or "person"


# --------------------------------------------------------------------------- files
def load_codes(path: Path) -> list[str]:
    if not path.exists():
        raise SystemExit(f"Codes file not found: {path}")
    with path.open(newline="", encoding="utf-8-sig") as handle:
        reader = csv.reader(handle)
        rows = list(reader)
    codes: list[str] = []
    for row in rows:
        if not row:
            continue
        value = row[0].strip()
        if not value or value.lower() in {"promotion code", "code", "promo code"}:
            continue
        codes.append(value)
    if not codes:
        raise SystemExit(f"No codes found in {path}")
    return codes


def load_tracking(path: Path) -> list[dict[str, str]]:
    if not path.exists():
        return []
    with path.open(newline="", encoding="utf-8-sig") as handle:
        return [dict(row) for row in csv.DictReader(handle)]


def save_tracking(path: Path, rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS)
        writer.writeheader()
        for row in rows:
            writer.writerow({field: row.get(field, "") for field in FIELDS})


def already_has(row: dict[str, str]) -> bool:
    return row.get("status", "") not in {"", "void", "cancelled"}


def find_for_recipient(rows: list[dict[str, str]], recipient: str) -> dict[str, str] | None:
    key = recipient.strip().lower()
    for row in rows:
        if row.get("recipient", "").strip().lower() == key and already_has(row):
            return row
    return None


def find_for_comment(rows: list[dict[str, str]], comment_id: str) -> dict[str, str] | None:
    if not comment_id:
        return None
    for row in rows:
        if row.get("comment_id") == comment_id:
            return row
    return None


def used_codes(rows: list[dict[str, str]]) -> set[str]:
    return {row["code"].strip() for row in rows if row.get("code", "").strip() and row.get("status", "") != "void"}


def assign_code(
    codes: list[str],
    rows: list[dict[str, str]],
    recipient: str,
    channel: str,
    source: str = "",
    thread: str = "",
    comment_id: str = "",
    note: str = "",
    status: str = "assigned",
) -> tuple[dict[str, str], bool]:
    recipient = normalize_recipient(recipient)
    existing = find_for_comment(rows, comment_id) if comment_id else None
    if existing:
        return existing, False
    existing = find_for_recipient(rows, recipient)
    if existing:
        return existing, False
    used = used_codes(rows)
    code = next((value for value in codes if value not in used), None)
    if code is None:
        raise SystemExit("All promo codes have been assigned. Check tracking.csv before asking for more.")
    row = {
        "code": code,
        "recipient": recipient,
        "channel": channel,
        "source": source,
        "thread": thread,
        "comment_id": comment_id,
        "status": status,
        "assigned_at": now_iso(),
        "sent_at": "",
        "note": note,
    }
    rows.append(row)
    return row, True


# --------------------------------------------------------------------------- messages
def dm_text(recipient: str, code: str) -> str:
    name = display_name(recipient)
    return (
        f"Hi {name},\n\n"
        "Here is a free lifetime LinguaTomo Plus code, as promised. It turns on unlimited Snap & Grade photo checks and cloud backup for your account.\n\n"
        f"{code}\n\n"
        "It is just for testing, so please do not feel any pressure to leave a review or post about it. If something feels off or broken, reply and tell me and I will take a look.\n\n"
        "Thanks for trying it,\n"
        "Tushant (the developer)"
    )


def public_reply_text(recipient: str, delivered_by: str) -> str:
    name = display_name(recipient)
    where = "message" if delivered_by == "dm" else "chat"
    return (
        f"Hi u/{name}, I sent you a {where} with a free lifetime Plus code. "
        "It is just for testing, so no review or post needed. If anything feels off, tell me here and I will fix it."
    )


def write_outbox(outbox: Path, row: dict[str, str], public_reply: str = "") -> Path:
    outbox.mkdir(parents=True, exist_ok=True)
    path = outbox / f"{slug(row['recipient'])}-{row['code']}.md"
    lines = [
        f"To: {row['recipient']}",
        f"Channel: {row['channel']}",
        f"Source: {row.get('source', '')}",
        f"Code: {row['code']}",
        "",
        "--- private message ---",
        dm_text(row["recipient"], row["code"]),
        "",
    ]
    if public_reply:
        lines.extend(["--- public reply after the message is sent ---", public_reply, ""])
    path.write_text("\n".join(lines), encoding="utf-8")
    return path


# --------------------------------------------------------------------------- intent
def is_code_request(body: str) -> bool:
    """Return True when a comment looks like a real request for a code, not a code question."""
    text = " ".join((body or "").split())
    if not text or len(text) > 600:
        return False
    low = text.lower()
    if NEGATIVE_CONTEXT.search(low):
        # Only allow it through when the person clearly asks for one to be sent.
        return bool(re.search(r"\b(send|dm|pm|message)\b.{0,25}\b(code|one)\b", low)) and bool(
            re.search(r"\b(please|pls|can i|could i|would love|i'd like|i want)\b", low)
        )
    if CODE_WORD.search(low):
        if DIRECT_CODE.search(low):
            return True
        if ASK_WORD.search(low) and re.search(r"\b(want|like|love|need|get|have|grab|take|request|ask|dm|pm|send)\b", low):
            return True
        if len(low) <= 40 and re.search(r"\b(me|please|pls|yes|sure|here|too)\b", low):
            return True
        return False
    if SEND_ONE.search(low):
        return True
    if WANT_ONE.search(low) and re.search(r"\b(app|plus|lifetime|testing|test|try)\b", low):
        return True
    return False


# --------------------------------------------------------------------------- reddit
class RedditError(RuntimeError):
    pass


class RedditClient:
    def __init__(self, client_id: str, client_secret: str, username: str, password: str, user_agent: str = USER_AGENT):
        self.client_id = client_id
        self.client_secret = client_secret
        self.username = username
        self.password = password
        self.user_agent = user_agent
        self._token: str | None = None
        self._token_time = 0.0

    @classmethod
    def from_env(cls) -> "RedditClient | None":
        client_id = os.environ.get("REDDIT_CLIENT_ID", "").strip()
        client_secret = os.environ.get("REDDIT_CLIENT_SECRET", "").strip()
        username = os.environ.get("REDDIT_USERNAME", "").strip()
        password = os.environ.get("REDDIT_PASSWORD", "").strip()
        if not all([client_id, client_secret, username, password]):
            return None
        return cls(client_id, client_secret, username, password, os.environ.get("REDDIT_USER_AGENT", USER_AGENT).strip() or USER_AGENT)

    @property
    def username_lower(self) -> str:
        return self.username.lower()

    def token(self) -> str:
        if self._token and time.time() - self._token_time < 3000:
            return self._token
        payload = urllib.parse.urlencode(
            {
                "grant_type": "password",
                "username": self.username,
                "password": self.password,
                "scope": "read submit privatemessages identity",
            }
        ).encode()
        basic = base64.b64encode(f"{self.client_id}:{self.client_secret}".encode()).decode()
        request = urllib.request.Request(
            "https://www.reddit.com/api/v1/access_token",
            data=payload,
            method="POST",
            headers={
                "Authorization": f"Basic {basic}",
                "User-Agent": self.user_agent,
                "Content-Type": "application/x-www-form-urlencoded",
            },
        )
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                data = json.loads(response.read().decode("utf-8"))
        except urllib.error.HTTPError as exc:
            detail = exc.read().decode("utf-8", "replace")[:300]
            raise RedditError(f"Reddit login failed ({exc.code}): {detail}. Check REDDIT_CLIENT_ID, REDDIT_CLIENT_SECRET, REDDIT_USERNAME, REDDIT_PASSWORD.") from exc
        except urllib.error.URLError as exc:
            raise RedditError(f"Could not reach Reddit: {exc.reason}") from exc
        if "access_token" not in data:
            raise RedditError(f"Reddit login failed: {data}")
        self._token = data["access_token"]
        self._token_time = time.time()
        return self._token

    def call(self, method: str, path: str, data: dict[str, str] | None = None, params: dict[str, str] | None = None):
        url = "https://oauth.reddit.com" + path
        if params:
            url += "?" + urllib.parse.urlencode(params)
        body = urllib.parse.urlencode(data).encode() if data is not None else None
        headers = {"Authorization": f"Bearer {self.token()}", "User-Agent": self.user_agent}
        if body is not None:
            headers["Content-Type"] = "application/x-www-form-urlencoded"
        request = urllib.request.Request(url, data=body, method=method, headers=headers)
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.loads(response.read().decode("utf-8"))
        except urllib.error.HTTPError as exc:
            detail = exc.read().decode("utf-8", "replace")[:300]
            raise RedditError(f"Reddit API {method} {path} failed ({exc.code}): {detail}") from exc
        except urllib.error.URLError as exc:
            raise RedditError(f"Could not reach Reddit: {exc.reason}") from exc

    def post_comments(self, subreddit: str, post_id: str) -> list[dict]:
        data = self.call(
            "GET",
            f"/r/{subreddit}/comments/{post_id}",
            params={"limit": "200", "sort": "new", "depth": "10", "raw_json": "1"},
        )
        if not isinstance(data, list) or len(data) < 2:
            return []
        comments: list[dict] = []

        def walk(children):
            for child in children or []:
                if child.get("kind") != "t1":
                    continue
                node = child.get("data", {})
                if node:
                    comments.append(node)
                    replies = node.get("replies")
                    if isinstance(replies, dict):
                        walk(replies.get("data", {}).get("children", []))

        walk(data[1].get("data", {}).get("children", []))
        return comments

    def send_private_message(self, to: str, subject: str, text: str) -> None:
        result = self.call(
            "POST",
            "/api/compose",
            data={"api_type": "json", "to": to, "subject": subject, "text": text},
        )
        errors = (result or {}).get("json", {}).get("errors", [])
        if errors:
            raise RedditError(f"Reddit private message failed: {errors}")

    def reply_to_comment(self, comment_id: str, text: str) -> str:
        result = self.call(
            "POST",
            "/api/comment",
            data={"api_type": "json", "thing_id": "t1_" + comment_id, "text": text},
        )
        errors = (result or {}).get("json", {}).get("errors", [])
        if errors:
            raise RedditError(f"Reddit reply failed: {errors}")
        try:
            return result["json"]["data"]["things"][0]["data"]["id"]
        except (KeyError, IndexError, TypeError):
            return ""


def load_threads(path: Path) -> list[dict[str, str]]:
    if not path.exists():
        return []
    return json.loads(path.read_text(encoding="utf-8-sig"))


def save_threads(path: Path, threads: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(threads, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def parse_thread_url(url: str) -> dict[str, str] | None:
    match = re.search(r"reddit\.com/r/([^/]+)/comments/([a-z0-9]+)", url, re.I)
    if not match:
        return None
    return {"subreddit": match.group(1), "post_id": match.group(2), "url": url.strip()}


# --------------------------------------------------------------------------- processing
def process_comment_list(
    comments: list[dict],
    codes: list[str],
    rows: list[dict[str, str]],
    outbox: Path,
    tracking_path: Path,
    client: RedditClient | None = None,
    allow_send: bool = True,
    owner: str = "jadax",
) -> dict[str, int]:
    stats = {"checked": 0, "requests": 0, "assigned": 0, "sent": 0, "queued": 0, "skipped": 0}
    owner_lower = owner.lower()
    for comment in comments:
        stats["checked"] += 1
        author = str(comment.get("author", "")).strip()
        body = str(comment.get("body", "")).strip()
        comment_id = str(comment.get("id", "")).strip()
        if not author or author in {"[deleted]", "AutoModerator"} or author.lower() == owner_lower:
            continue
        if comment.get("removed_by_category") or body in {"[removed]", "[deleted]"}:
            continue
        if not is_code_request(body):
            continue
        stats["requests"] += 1
        recipient = f"u/{author}"
        existing = find_for_comment(rows, comment_id)
        if existing and existing.get("status") == "sent":
            stats["skipped"] += 1
            continue
        if existing is None:
            existing = find_for_recipient(rows, recipient)
            if existing is not None:
                stats["skipped"] += 1
                continue
            row, created = assign_code(
                codes,
                rows,
                recipient,
                channel="reddit-comment",
                source=str(comment.get("permalink", "")),
                thread=str(comment.get("thread", "")),
                comment_id=comment_id,
                note=f"comment by {recipient}",
            )
            if created:
                stats["assigned"] += 1
                save_tracking(tracking_path, rows)
        else:
            row = existing
        reply = public_reply_text(recipient, "dm")
        sent = False
        if allow_send and client is not None:
            try:
                client.send_private_message(display_name(recipient), DM_SUBJECT, dm_text(recipient, row["code"]))
                time.sleep(1.2)
                client.reply_to_comment(comment_id, reply)
                row["status"] = "sent"
                row["sent_at"] = now_iso()
                save_tracking(tracking_path, rows)
                sent = True
                stats["sent"] += 1
            except RedditError as exc:
                row["note"] = (row.get("note", "") + f" | send failed: {exc}").strip(" |")
                save_tracking(tracking_path, rows)
                print(f"  ! {recipient}: {exc}")
                write_outbox(outbox, row, reply)
                stats["queued"] += 1
        else:
            if row.get("status") == "assigned":
                row["status"] = "queued"
                save_tracking(tracking_path, rows)
            write_outbox(outbox, row, reply)
            stats["queued"] += 1
        if sent:
            print(f"  sent {recipient} -> {row['code']} (comment {comment_id})")
        else:
            print(f"  queued {recipient} -> {row['code']} (comment {comment_id})")
    return stats


def process_threads(
    threads: list[dict[str, str]],
    codes: list[str],
    rows: list[dict[str, str]],
    outbox: Path,
    tracking_path: Path,
    client: RedditClient,
    allow_send: bool = True,
) -> dict[str, int]:
    totals = {"checked": 0, "requests": 0, "assigned": 0, "sent": 0, "queued": 0, "skipped": 0}
    for thread in threads:
        sub = thread.get("subreddit", "")
        post_id = thread.get("post_id", "")
        if not sub or not post_id:
            continue
        comments = client.post_comments(sub, post_id)
        for comment in comments:
            comment["thread"] = thread.get("url", "")
        stats = process_comment_list(
            comments, codes, rows, outbox, tracking_path, client=client, allow_send=allow_send, owner=client.username
        )
        for key in totals:
            totals[key] += stats.get(key, 0)
    return totals


# --------------------------------------------------------------------------- CLI
def cmd_status(args) -> int:
    codes = load_codes(Path(args.codes_file))
    rows = load_tracking(Path(args.tracking_file))
    used = used_codes(rows)
    remaining = len(codes) - len([c for c in codes if c in used])
    print(f"Codes: {len(codes)} total, {len([c for c in codes if c in used])} assigned, {remaining} left")
    if rows:
        print("Recent hand-outs:")
        for row in rows[-8:]:
            print(f"  {row.get('assigned_at', '')[:10]}  {row.get('recipient', ''):22}  {row.get('status', ''):8}  {row.get('code', '')}")
    else:
        print("No codes handed out yet. Tracking file:", args.tracking_file)
    return 0


def cmd_assign(args) -> int:
    codes = load_codes(Path(args.codes_file))
    rows = load_tracking(Path(args.tracking_file))
    recipient = normalize_recipient(args.recipient)
    existing = find_for_recipient(rows, recipient)
    if existing:
        print(f"{recipient} already has a code ({existing['code']}, {existing['status']}). Not sending another.")
        return 0
    row, _ = assign_code(
        codes,
        rows,
        recipient,
        channel=args.channel,
        source=args.source,
        note=args.note,
        status="manual",
    )
    save_tracking(Path(args.tracking_file), rows)
    outbox = Path(args.outbox)
    path = write_outbox(outbox, row, public_reply_text(recipient, "dm"))
    print(f"Assigned {row['code']} to {recipient}. Saved message: {path}")
    print()
    print(dm_text(recipient, row["code"]))
    return 0


def cmd_add_thread(args) -> int:
    path = Path(args.threads)
    threads = load_threads(path)
    parsed = parse_thread_url(args.url)
    if not parsed:
        raise SystemExit("That does not look like a Reddit thread URL.")
    if any(t.get("post_id") == parsed["post_id"] for t in threads):
        print("Thread already tracked:", parsed["post_id"])
        return 0
    threads.append(parsed)
    save_threads(path, threads)
    print("Tracking thread:", parsed["subreddit"], parsed["post_id"])
    return 0


def _load_input(path: str, threads_by_id: dict[str, str]) -> list[dict]:
    data = json.loads(Path(path).read_text(encoding="utf-8-sig"))
    if isinstance(data, dict) and "comments" in data:
        data = data["comments"]
    comments = []
    for item in data:
        if not isinstance(item, dict):
            continue
        comment = dict(item)
        if comment.get("thread_url"):
            comment["thread"] = comment["thread_url"]
        elif comment.get("thread_id"):
            comment["thread"] = threads_by_id.get(comment["thread_id"], "")
        comments.append(comment)
    return comments


def cmd_process(args) -> int:
    codes = load_codes(Path(args.codes_file))
    tracking_path = Path(args.tracking_file)
    rows = load_tracking(tracking_path)
    outbox = Path(args.outbox)
    threads = load_threads(Path(args.threads))
    client = None if args.input else RedditClient.from_env()
    if args.input:
        comments = _load_input(args.input, {t.get("post_id", ""): t.get("url", "") for t in threads})
        stats = process_comment_list(comments, codes, rows, outbox, tracking_path, client=None, allow_send=False, owner=args.owner)
    else:
        if client is None:
            print(
                "Reddit credentials are not set, so I cannot read or reply to Reddit directly.\n"
                "Set REDDIT_CLIENT_ID, REDDIT_CLIENT_SECRET, REDDIT_USERNAME and REDDIT_PASSWORD, or use --input comments.json.\n"
                "See marketing/promo-codes/README.md for the two minute setup."
            )
            return 2
        if not threads:
            print("No threads tracked yet. Add one with: python tool/promo_codes.py add-thread --url <url>")
            return 2
        try:
            stats = process_threads(threads, codes, rows, outbox, tracking_path, client, allow_send=not args.no_send)
        except RedditError as exc:
            print(f"Reddit error: {exc}")
            return 1
    print(
        "Checked {checked} comments, found {requests} requests, assigned {assigned}, sent {sent}, queued {queued}, skipped {skipped}.".format(
            **stats
        )
    )
    if stats["queued"]:
        print("Draft messages are in", outbox)
    return 0


def cmd_watch(args) -> int:
    client = RedditClient.from_env()
    if client is None:
        print(
            "Reddit credentials are not set. Create a free script app at https://www.reddit.com/prefs/apps and set "
            "REDDIT_CLIENT_ID, REDDIT_CLIENT_SECRET, REDDIT_USERNAME and REDDIT_PASSWORD.\n"
            "See marketing/promo-codes/README.md."
        )
        return 2
    print(f"Watching tracked threads every {args.interval} seconds. Press Ctrl+C to stop.")
    while True:
        try:
            codes = load_codes(Path(args.codes_file))
            tracking_path = Path(args.tracking_file)
            rows = load_tracking(tracking_path)
            threads = load_threads(Path(args.threads))
            stats = process_threads(threads, codes, rows, Path(args.outbox), tracking_path, client, allow_send=not args.no_send)
            stamp = datetime.now().strftime("%H:%M:%S")
            print(f"[{stamp}] checked {stats['checked']}, new {stats['assigned']}, sent {stats['sent']}, queued {stats['queued']}")
        except RedditError as exc:
            print(f"Reddit error (will retry): {exc}")
            if "login failed" in str(exc).lower():
                return 1
        except KeyboardInterrupt:
            print("Stopped.")
            return 0
        try:
            time.sleep(max(30, args.interval))
        except KeyboardInterrupt:
            print("Stopped.")
            return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Hand out LinguaTomo Plus lifetime codes safely.")
    parser.add_argument("--codes-file", default=str(DEFAULT_CODES))
    parser.add_argument("--tracking-file", default=str(DEFAULT_TRACKING))
    parser.add_argument("--outbox", default=str(DEFAULT_OUTBOX))
    parser.add_argument("--threads", default=str(DEFAULT_THREADS))
    sub = parser.add_subparsers(dest="command", required=True)

    sub.add_parser("status", help="show how many codes are left")

    assign = sub.add_parser("assign", help="assign one code by hand and print the message")
    assign.add_argument("--recipient", required=True, help="Reddit handle like u/name, or an email")
    assign.add_argument("--channel", default="reddit-dm")
    assign.add_argument("--source", default="", help="link to the comment or message that asked")
    assign.add_argument("--note", default="")

    add = sub.add_parser("add-thread", help="track another Reddit thread")
    add.add_argument("--url", required=True)

    proc = sub.add_parser("process", help="scan tracked Reddit threads once and hand out codes")
    proc.add_argument("--input", help="JSON list of comments (for testing without credentials)")
    proc.add_argument("--no-send", action="store_true", help="assign and draft messages, do not send")
    proc.add_argument("--owner", default="jadax", help="your Reddit username, used with --input")

    watch = sub.add_parser("watch", help="keep scanning tracked threads")
    watch.add_argument("--interval", type=int, default=180, help="seconds between checks (minimum 30)")
    watch.add_argument("--no-send", action="store_true")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if args.command == "status":
        return cmd_status(args)
    if args.command == "assign":
        return cmd_assign(args)
    if args.command == "add-thread":
        return cmd_add_thread(args)
    if args.command == "process":
        return cmd_process(args)
    if args.command == "watch":
        return cmd_watch(args)
    parser.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
