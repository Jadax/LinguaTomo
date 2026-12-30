# LinguaTomo Plus lifetime promo codes

Campaign: LinguaTomo launch Plus lifetime 2026 (Play Console promotion ID 132035076).
Product: linguatomo_plus_lifetime (one-time purchase, lifetime Plus).
Codes: 50 one-time codes, each redeemable once.
Scheduled: 31 December 2026 10:51 (local console time) to 28 February 2027 00:00.
File: `linguatomo-plus-lifetime-50-2026-12-30.csv` (column `Promotion code`, no header rows other than the column name).

The CSV, `tracking.csv` and `outbox/` are private and gitignored. Never commit them to the public repo.

## How to hand them out honestly

- Give codes to real people who ask to try the app, test it, or give feedback: commenters, people who DM you, teachers, micro creators, testers.
- Say plainly that the code is for testing and that no review, rating or post is expected. If they like it, they can tell a friend who is learning Japanese. Never trade a code for a review or rating.
- Put the offer in posts and replies in plain words, for example:
  - "I have some free lifetime Plus codes for people who want to test it and share honest feedback. Comment or send me a DM and I will send one. No review or post needed."
  - "If you want to test it, send me a DM and I will send you a free lifetime code. It is just for testing, so no pressure to post about it."
- One code per person. Send the code by private message or email, never in a public comment. In public, reply only after the private message went out, for example: "I sent you a message with a code. No review needed, just tell me if anything feels off."
- The codes are redeemable from 31 December 2026 10:51 console time to 28 February 2027 00:00. If someone asks earlier, tell them the code starts working on 31 December.
- Keep the message human and short. No em dashes, no hype, no "unlock", "elevate", "seamless" or other marketing filler.

## Automation: `tool/promo_codes.py`

The script is stdlib only. It reads the code CSV, checks `tracking.csv` so each person gets one code and each code is used once, picks the next unused code, writes a short private message and logs everything. It only replies in public after a private message was sent, and never posts a code in public.

```powershell
# How many codes are left
python tool/promo_codes.py status

# Hand out a code by hand (for a DM, Reddit comment, email, or a teacher)
python tool/promo_codes.py assign --recipient u/name --channel reddit-dm --source "<link to comment>"

# Track another Reddit thread (for example r/LearnJapanese daily thread or r/Android Saturday thread)
python tool/promo_codes.py add-thread --url "<reddit post url>"
```

`assign` saves a ready-to-send message in `marketing/promo-codes/outbox/` and prints it.

### Automatic Reddit checking and replies

To let the script read tracked Reddit threads, send a private message with the code, and reply under the comment, create a free Reddit script app:

1. Open https://www.reddit.com/prefs/apps while signed in as `jadax`.
2. Click "create another app", pick "script", name it `LinguaTomo promo helper`, redirect uri `http://localhost:8080`, then create.
3. Copy the client ID (short string under the app name) and the secret.
4. Set these environment variables in the same terminal (or as user environment variables in Windows):

```powershell
$env:REDDIT_CLIENT_ID = "..."
$env:REDDIT_CLIENT_SECRET = "..."
$env:REDDIT_USERNAME = "jadax"
$env:REDDIT_PASSWORD = "your reddit password"
```

Then run once or keep it running:

```powershell
python tool/promo_codes.py process
python tool/promo_codes.py watch --interval 180
```

`process` checks every thread in `reddit-threads.json`. A comment counts as a request when it clearly asks for a code or to test the app ("could I get a code", "send me one", "I'd love to test it"). Questions about source code, GitHub or bugs are ignored. New requests get the next unused code, a private message with the code, and a public reply saying a message was sent. Comments from you, AutoModerator and deleted accounts are skipped. Running it again never sends a second code to the same person.

Without credentials you can still test the flow on a saved comment list:

```powershell
python tool/promo_codes.py process --input comments.json
```

`comments.json` is a list of objects with `id`, `author`, `body`, `permalink` and optionally `thread_id`. Drafts land in `outbox/`.

### Notes

- Reddit's API password login does not work if the account has two-factor authentication turned on. If Reddit rejects the login, use `assign` for manual DMs or create a refresh token flow later.
- Reddit may rate limit replies. The script waits about a second between the private message and the public reply and refuses to double-send.
- If a private message fails (some users disable messages), the script leaves the request queued in `outbox/` and tells you, so you can send it another way. It does not post a public reply for a failed message.
- Check `status` every day while a giveaway is running. When codes run low, stop offering more or ask for a new batch in Play Console (50 codes per promotion, up to 500 non-subscription codes per quarter).
- Keep the database private: `tracking.csv` holds recipient names and `outbox/` holds unredeemed codes. Both are in `.gitignore`.
