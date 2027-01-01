# LinguaTomo comms runbook

**Purpose:** keep replies to testers, readers and communities warm, short and human. No em dashes. No AI filler words. No over-explaining. Say what is fixed and what is next. Never ask for reviews or ratings in exchange for a code.

## Where to check (twice a day, 10:00 and 18:00 SAST, about 10 minutes)

| Channel | Where | What to look for |
|---|---|---|
| Reddit launch posts | https://www.reddit.com/r/SideProject/comments/1yx7gyi/linguatomo_a_warm_offline_japanese_learning_app/ and https://www.reddit.com/r/IMadeThis/comments/1yx7h85/i_made_a_free_adfree_japanese_learning_app_with_a/ | New comments, questions, bug reports, code asks |
| Reddit tester posts | https://www.reddit.com/r/TestMyApp/comments/1yxhvzm/looking_for_testers_linguatomo_japanese_learning/ , https://www.reddit.com/r/betatests/comments/1yxhx4h/testers_wanted_linguatomo_a_calm_japanese/ and https://www.reddit.com/r/alphaandbetausers/comments/1yxhxw1/android_beta_linguatomo_a_calm_japanese_learning/ | Tester questions, feedback, code asks (old.reddit works well) |
| Reddit chat and codes | `python tool/reddit_bot.py --status`, `--dry-run` and `marketing/reddit-bot/bot.log` + `ledger.csv` (tail) | Codes sent, follow-ups, messages left for manual review. The bot sends one code per person by chat; never post a code in public |
| IndieAppCircle | https://www.indieappcircle.com (Feedback received, LinguaTomo listing comments), listing https://www.indieappcircle.com/apps/j57582aqfqxnx7pr530qrqfp2x8n2m14 | New tester feedback, comments, replies. Approve genuine LinguaTomo feedback only when the shared credit balance keeps a 10 credit buffer (see `accounts.md` in Documents/Astraiva) |
| Anoncracy | https://anoncracy.com/a/indiedev/comments/fw/three_lessons_in_linguatomo_which_one_would_you_review_first , https://anoncracy.com/messages and https://anoncracy.com/inbox | Replies to the post, new DMs, upvotes (no reply needed for upvotes) |
| Gmail | https://mail.google.com/mail/u/6/ inbox and all unread, label `App/LinguaTomo` and new inbox threads mentioning LinguaTomo, on astraiva.apps@gmail.com | Tester emails, platform invites, contact form messages, Play review and testing feedback notifications. Open every unread email, reply where needed, ignore cold pitches unless a one-line no is clearly right, and leave every handled email marked read so the company inbox ends at zero unread. Read SnapSquish/Silvae mail so it is not left unread but leave replies to their chats |
| GitHub | https://github.com/Jadax/LinguaTomo/issues | Bug reports and grammar corrections |
| Google Play reviews | https://play.google.com/console/u/6/developers/7858612360490046837/app/4972316353536891816/user-feedback/reviews | New ratings and written reviews |
| Play promo codes | https://play.google.com/console/u/6/developers/7858612360490046837/app/4972316353536891816/promotions | 50 lifetime codes for `linguatomo_plus_lifetime`, window 31 Dec 2026 09:00 (was 10:51) to 28 Feb 2027, redeemed count (0/50 at start). Codes activate on the schedule set in Play Console |
| EOSEN | https://eosen.vercel.app/creation/creation-d7b7b5b7-1c68-4aad-b21a-d18db3f063dd | Replies, comments or invites |

Additional LinguaTomo listings to check each run (shared Astraiva accounts, see `Documents/Astraiva/accounts.md`):

- AppTesters.io: https://app.apptesters.io/my-apps and https://app.apptesters.io/apps/23-linguatomo (Feedback received, Chat, tests given). Keep at least 5 credits so the LinguaTomo listing stays unpaused; approving a tester costs 5 credits and balances under 5 pause it. Earn credits by testing a short web app in the feed and submit specific feedback.
- BetaLoop: https://www.betaloop.app/products/c2bd97c8-81d0-496e-a61e-8474dc99a224 and the account inbox/feedback.
- Makers Wall: https://makerswall.io/projects/dd8672b7-a6a5-4ca0-9016-92ebd496264a (reports, testers, My tests).
- AppSwap: https://appswap.net/dashboard (requests, chats, feedback).
- TestMyBuild: https://testmybuild.app/apps/0138a52e-7117-4f06-8d47-4198c9ae0696 (draft; finish and submit once 10 credits are earned by testing).

Community-first approach on Reddit and forums: lead with context (what you are building and the problem it solves), not "looking for testers"; let people opt in. Ask for one focused thing, keep the test window short, then ship a fix and tell testers what changed. Watch r/AndroidAppTesters, r/TestersCommunity, r/AndroidClosedTesting, Get12Testers and Tester Streak for useful threads, but do not post LinguaTomo there: those are closed-test swaps and LinguaTomo is already live. See `marketing/tester-outreach-tracker-2026-12-31.md` for the single tracker of threads, feedback, fixes and codes.

Tester and reader feedback is the priority. Log it, fix what is real, then check related screens, copy, tests, pricing and store facts for knock-on effects before calling it done.

## Weekly store and pricing check (Mondays)

- Play Console products: `linguatomo_plus` has active base plans `monthly`, `yearly` and active offer `free-trial` (7 days) on yearly; `linguatomo_plus_lifetime` is active. Prices in Play Console should match the site (EUR 3.99 monthly, EUR 24.99 yearly, EUR 49.99 lifetime; Play shows local tax-inclusive prices).
- Confirm the site table and FAQ on astraiva.app/apps/linguatomo.html still match, and that the app Plus page loads store prices from Google Play rather than hardcoded numbers.
- Check the Play release status and promo code redemptions.

## Account rule

Always use the company email astraiva.apps@gmail.com and the company profile on every platform, signup, reply and browser session. Never use sharma.tushant@gmail.com or the personal Gmail. Before submitting a form or OAuth consent, check which Google account is selected in the account chooser. Avoid "Continue with GitHub" for new company signups unless the GitHub account primary email is a company address; it pulled the personal email into AppSwap (now being merged into the company account by support).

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

- An OpenCode automation named "LinguaTomo comms check (10:00 and 18:00)" runs this sweep twice a day at 10:00 and 18:00 Africa/Johannesburg. It reads the channels above, replies to real people, logs feedback and conversations, and commits any repo doc or fix changes. It does not send promo codes; the Reddit bot delivers one code per person by chat.
- The Windows task "LinguaTomo Reddit Code Bot" runs `tool/reddit_bot.py --send` every 10 minutes so a code ask gets a quick reply. It keeps its own ledger and state in `marketing/reddit-bot/` (private).
- Google Play email notifications are on for Testing feedback and all App reviews (1 to 5 star and updated reviews) to astraiva.apps@gmail.com.
- If `bot.log` shows "No browser is connected", Chrome or the Browser MCP extension is closed. Open Chrome with the extension, then the next 10 minute run recovers. This happened briefly 08:30 to 09:00 on 1 Jan and cleared by 09:10.
