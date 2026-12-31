# LinguaTomo Plus lifetime promo codes

Campaign: LinguaTomo launch Plus lifetime 2026 (Play Console promotion ID 132035076).
Product: linguatomo_plus_lifetime (one-time purchase, lifetime Plus: unlimited Snap & Grade photo checks and cloud backup).
Codes: 50 one-time codes, each redeemable once.
Window: 31 December 2026 10:51 (console time) to 28 February 2027 00:00.
Batch file: `linguatomo-plus-lifetime-50-2026-12-30.csv` (column `Promotion code`).

The batch file, the ledger and the bot state are private and ignored by git. Never commit them or paste codes in public.

## How to hand them out

- Offer them in plain words where the community allows it: "I have some free lifetime Plus codes for people who want to test it and share honest feedback. Comment or send me a DM. No review or post needed."
- One code per person. Send by Reddit chat or DM, never in a public comment.
- Codes are for testing. Never ask for a review, rating, upvote or post, and never trade a code for one.
- Codes start working on 31 December 2026 at 10:51 SAST. If someone redeems earlier, Play says it is not valid yet; ask them to wait a little and try again after 10:51 SAST. Play Console showed the promotion as Scheduled at 10:00 SAST.
- The Reddit account `u/jadax` is shared by three apps. A DM only counts as a LinguaTomo request when it mentions LinguaTomo or Japanese learning (hiragana, katakana, kanji, JLPT, kana, grammar, lessons, vocabulary, Snap & Grade). "No code needed" replies and messages about Silvae or SnapSquish are ignored.

## Reddit bot: `tool/reddit_bot.py`

This is the same Browser MCP bot style used for SnapSquish and Silvae. It uses the logged-in Reddit session in Chrome, so no Reddit API keys or passwords are stored. It checks chat requests, chat replies and comments on our LinguaTomo posts, sends one unused code per person, never posts a code in public, and keeps a ledger.

Run from `D:\Dev\NekoKana\nekokana`:

```powershell
python tool/reddit_bot.py --status      # codes left, sent today, recent hand-outs
python tool/reddit_bot.py --dry-run     # show what it would do, send nothing
python tool/reddit_bot.py --send        # deliver up to 5 codes this run, 10 a day
python tool/reddit_bot.py --send --max 1
python tool/reddit_bot.py --init        # reset baseline; never run while real requests are waiting
```

Requirements: Chrome open and signed in to Reddit as `u/jadax`, with the Browser MCP extension connected. Python 3.10+ and Node.js are already installed on this machine.

What it does:

- Reads Reddit chat requests, existing chat replies and comments on our posts (auto-found from `u/jadax/submitted.json` by title/body keywords, plus `marketing/reddit-bot/watchlist.json`).
- Sends a casual chat message with the code and redeem steps. If the person commented on our post, it starts a chat with them. It never comments a code in public.
- Caps: 5 codes per run, 10 per day, 6 seconds between sends, 50 total. One code per Reddit username, ever.
- A code only counts as used after the message sends. Codes are masked in `bot.log`; full codes live only in `ledger.csv` and the Play CSV.
- Follow-ups from testers are not auto-replied. They appear in `bot.log` as `Follow-up (no auto reply)` for a human reply.

Scheduled task: **LinguaTomo Reddit Code Bot** runs `pythonw.exe D:\Dev\NekoKana\nekokana\tool\reddit_bot.py --send` every 10 minutes while Tushant is logged on. Check it with:

```powershell
Get-ScheduledTask -TaskName "LinguaTomo Reddit Code Bot" | Select-Object TaskName,State
Get-Content marketing\reddit-bot\bot.log -Tail 20
```

Pause it with `Disable-ScheduledTask -TaskName "LinguaTomo Reddit Code Bot"`, resume with `Enable-ScheduledTask`.

## Files

| File | What it is | Git |
|---|---|---|
| `marketing/promo-codes/linguatomo-plus-lifetime-50-2026-12-30.csv` | The 50 Play codes, read only | ignored |
| `marketing/reddit-bot/ledger.csv` | One row per delivered code: username, code, source, request text/url, timestamps, room, status, notes | ignored |
| `marketing/reddit-bot/state.json` | Baseline, seen comments, last check, daily count | ignored |
| `marketing/reddit-bot/bot.log` | Run history without full codes | ignored |
| `marketing/reddit-bot/watchlist.json` | Extra threads to watch besides auto-found posts | tracked |
| `marketing/reddit-bot/gather.js`, `send.js` | Browser-side scripts run through Browser MCP | tracked |
| `tool/bmcp_cli.mjs` | Thin client to the local Browser MCP daemon | tracked |

If a send fails, the code stays unused and the failure is logged. Reply by hand at `https://www.reddit.com/message/compose/?to=<username>` if needed. When codes run low, ask in Play Console for a new promotion; the current batch is 50 codes.

Testers' bug reports and follow-ups are tracked in the central log at `C:\Users\Tushant\Documents\Astraiva\feedback-log.md`.
