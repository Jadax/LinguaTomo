# LinguaTomo comms runbook

**Purpose:** keep replies to testers, readers and communities warm, short and human. No em dashes. No AI filler words. No over-explaining. Say what is fixed and what is next. Never ask for reviews or ratings in exchange for a code.

## Where to check (daily, 10 minutes)

| Channel | Where | What to look for |
|---|---|---|
| Reddit posts | https://www.reddit.com/r/SideProject/comments/1yx7gyi/linguatomo_a_warm_offline_japanese_learning_app/ and https://www.reddit.com/r/IMadeThis/comments/1yx7h85/i_made_a_free_adfree_japanese_learning_app_with_a/ | New comments, questions, bug reports, code asks |
| Reddit chat | `python tool/reddit_bot.py --status` and `marketing/reddit-bot/bot.log` (tail) | Follow-ups logged as "Follow-up (no auto reply)" and chat messages left for manual review |
| Anoncracy | https://anoncracy.com/a/indiedev/comments/fw/three_lessons_in_linguatomo_which_one_would_you_review_first and https://anoncracy.com/messages and the notification bell | Replies to the post, new DMs, upvotes (no reply needed for upvotes) |
| Gmail | https://mail.google.com/mail/u/6/#inbox, label `App/LinguaTomo` on astraiva.apps@gmail.com | Tester emails, platform invites, contact form messages about LinguaTomo |
| GitHub | https://github.com/Jadax/LinguaTomo/issues | Bug reports and grammar corrections |
| Google Play reviews | https://play.google.com/console/u/6/developers/7858612360490046837/app/4972316353536891816/user-feedback/reviews | New ratings and written reviews |

Also check the EOSEN listing comments or messages if they appear: https://eosen.vercel.app/creation/creation-d7b7b5b7-1c68-4aad-b21a-d18db3f063dd

## Voice rules

- Write like a real person typing on their phone. Warm, calm, cheerful.
- No em dashes or en dashes.
- No AI words: unlock, elevate, seamless, harness, leverage, game-changer, robust, delve, empower, unleash, supercharge, effortless, testament, boast, embark, journey (as marketing), landscape (figurative).
- Keep it short. 1 to 4 sentences for replies, 2 short paragraphs max for emails.
- Say what is fixed or what the next step is, not a long story about why the bug existed. "Fixed in 1.20.2. The three lessons now have clear labels and the endings are corrected. Thanks for reading it closely."
- Say thank you and be specific about what they spotted.
- Ask a question only when it helps: phone model, Android version, lesson title, what they expected.
- Never ask for a review or a rating in exchange for a code or a fix. Never promise a rating.
- For bug reports, ask for version (Account page), lesson title or screen, and what they expected. Log it in the issues tracker.

## Code asks

- One code per person. Send by private message or chat, never in a public comment.
- Bots handle new asks. Check `tool/reddit_bot.py --status` for counts.
- If someone asks after the 50 run out, say so plainly and share the free web app instead.
- If someone says they will not use the code, thank them and leave it.

## Where to log

- Issues and testers' feedback: Astraiva Ops Google Sheet, tab LinguaTomo Issues, and local backup `C:\Users\Tushant\Documents\Astraiva\feedback-log.md` / `.csv`.
- Code hand-outs: `marketing/reddit-bot/ledger.csv` (private, gitignored).
- Email/community conversations that matter: add a row to `C:\Users\Tushant\Documents\Astraiva\comms-log.csv` (date, channel, person, what they said, reply sent, follow-up).
- Update `marketing-actions-2026-12-30.md` with anything that changes the plan.

## Reply starters

- Bug: "Thanks for flagging this. I can reproduce it on <device/version>. I'm fixing it for the next update. If you have a screenshot or the lesson title, send it over and I'll check the same path."
- Grammar: "Good catch. The lesson now reads <correct form>, and I added a test so it stays that way. Thanks for reading the notes closely."
- Feature ask: "That's a fair ask. I'm keeping the core focused on <kana/vocab/grammar> for now, but I've noted it. Out of curiosity, how would you use it in your study routine?"
- Code ask: handled by bot chat: "hey u/name, saw your comment on r/sub. here's a free Plus test code for LinguaTomo: CODE ... no review needed. if something breaks or feels off, reply here and tell me."
- Cold pitch or partnership: read it, take the useful bit, reply in one or two lines. If it is not a fit: "Thanks for thinking of LinguaTomo. Not something we need right now. Good luck with <product>."

## Automation

An OpenCode automation named "LinguaTomo daily comms check" runs this sweep every morning at 10:00 Africa/Johannesburg. It only reads and replies to real people; it does not send codes (the Reddit bot does that).
