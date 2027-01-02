# Marketing and release actions log for LinguaTomo, 30 December 2026

Repo: pushed to `main` at https://github.com/Jadax/LinguaTomo in commits `0ac8c70`, `0ba1a50` (1.20.1 release, tests, docs, store and marketing assets) and `081d5a1` (1.20.2 grammar fixes and promo code automation); promo code CSVs and outbox are excluded because the repo is public.

No em dashes in copy. No paid promotion, no upvote services, no review incentives. Disclose that you are the developer.

## App changes shipped in 1.20.1 (build 47)

Uncommitted work at the start of the day was fixed, tested, version-bumped and released for review.

| Change | File | Why |
|---|---|---|
| Whole-lesson totals kept across retries | `lib/views/word_lesson_view.dart` | A retry used to replace the lesson list with only the missed words, so first-pass correct answers were never credited. Now tracks `_lessonWords` and `_masteredEarlier`, and results show the whole lesson (for example "5 of 5 correct") |
| Memory Garden crash fixed | `lib/views/review_view.dart` | `ResponsiveContent` now passes `fillHeight: true`. Without it the kanji garden threw "RenderFlex children have non-zero flex but incoming height constraints are unbounded" |
| Stale kanji symbols tolerated | `lib/views/review_view.dart` | `_kanjiEntryFor()` skips stored kanji symbols that no longer exist in the bundled set instead of crashing |
| Empty Memory Garden polished | `lib/views/review_view.dart` | The curious Leo sprite is hidden when `totalDue == 0`, so the empty state does not stack Leo sprites |
| Continue routes to due kanji too | `lib/views/dashboard_view.dart` | `_continue()` now includes `kanjiGardenProvider.dueCount`. Before, a day with only kanji due opened a new word lesson |
| Cloud outbox cleared on sign-out and delete | `lib/providers/sync_state.dart`, `lib/views/account_view.dart` | New `forgetCloudState()` clears `cloud_sync_outbox` and `cloud_last_sync` so a signed-out device cannot push the previous account's pending changes into a new account |
| Plus page legal links | `lib/views/plus_view.dart` | Fine print now links the Privacy Policy and Terms of Use and states that the core course is free |
| Version and docs | `pubspec.yaml`, `lib/config/app_info.dart`, `supabase/linguatomo.sql`, `README.md`, `docs/QUALITY.md`, `docs/ROADMAP.md` | 1.20.1+47 everywhere |

New regression tests in `test/hardening_test.dart` (4 tests): retry credit, dashboard kanji route opens Memory Garden, stale kanji symbol tolerated, `forgetCloudState`. Full suite: **77/77 tests pass**; `flutter analyze` clean.

## 1.20.2 (build 48): grammar corpus corrections after tester feedback

A tester (u/AnoncracyHQ on r/IMadeThis) read `grammar_N3.json` on GitHub and found three entries with the same title `～ように` at lines 3111, 3139 and 3167. The middle one listed `な-Adjective + だように` while the other two listed `な-Adjective + に`, and the tester asked for short labels if the three lessons teach different uses.

What we found:

- The file matched the upstream Hanabira source revision `fb2d03f` byte for byte (all 132 N3 records and every field identical), so the defect came from the imported corpus itself. It was copied in without a formation audit.
- The upstream corpus really does have three near-identical `～ように` entries. On the な-adjective formation, `だように` is wrong and `に` is also wrong for `ように` (the right form is `な-Adjective + な + ように`, as in the entry's own example 元気なように). Each entry also mixed purpose and similarity examples, and two shared the same 美しい花のように example.
- The same kind of bad な-adjective/noun ending appeared in other entries: `だおかげで`, `だかわりに`, `だかなあ`, `だかもしれない`, `だらしい`, `だわけではない`, `だわりには`, `だに決まっている`, `だとおり`, `だからには`, `だ ばかり`, `だにしても`, `だといったらない`, plus a few patterns that attached `に` or `だ` where the grammar needs `である`, `な`, `の` or a plain form.

What changed:

- N3 111 to 113 are now three labelled lessons: `～ように (so that / in order to) (〜you ni)`, `～ように (like / as) (〜you ni)` and `～ように (in a way that) (〜you ni)`. Each has its own explanation, accurate formation table and four distinct examples.
- Formation tables and matching example sentences were corrected across N3, N2, N4, N1 and N5 (おかげで, かなあ, かわりに, ことは…が, にしても, によって, に対して, に比べて, ばかりか, らしい, わけではない, わりには, ばかり, かもしれない, からには, とおり, にかかわらず, にほかならない, に決まっている, に過ぎない, に関わって, とあれば, といったらない).
- Every duplicate example sentence within and across levels was replaced with a fresh one. All 828 entries now have unique examples.
- `test/grammar_repository_test.dart` grew from 1 to 5 tests: unique titles per level, unique example sentences across the corpus, banned nonstandard endings, and the labelled ように lessons. Total suite now **81 tests**, all passing; `flutter analyze` clean.
- `THIRD_PARTY_CONTENT.md` records the local corrections under the same CC BY-SA 3.0 terms. `docs/QUALITY.md`, `docs/ROADMAP.md`, `README.md`, `pubspec.yaml`, `lib/config/app_info.dart` and `supabase/linguatomo.sql` are on **1.20.2+48**.
- Built Web, release APK (90.7 MB) and release AAB (72.9 MB), then stripped/re-signed upload AAB (46,308,472 bytes). Uploaded as production release 48 (1.20.2), full rollout, with release notes about the grammar fixes.

## Builds

| Artifact | Size | Notes |
|---|---|---|
| Release APK | 90.7 MB | versionCode 47, versionName 1.20.1 |
| Release AAB | 72.9 MB | Play upload bundle before stripping |
| Upload AAB | 46,308,170 bytes | `app-release-upload.aab`, debug symbols and META-INF stripped and re-signed with the upload key by `make_upload_aab.py` |
| Web build | `build/web` | Built from the same 1.20.1 source |

Build note: remove `build/app/outputs/bundle/release/app-release-nosymbols.aab` and `app-release-upload.aab` before `flutter build appbundle` or Flutter's apkanalyzer check reads the stale stripped file and fails with "Release app bundle failed to strip debug symbols".

## Emulator QA on API 36 (1080x2400 and 1080x1920 layouts)

- Fresh install of the signed release APK on the `snapsquish_api36` AVD, onboarding completed.
- Word lesson: first pass 2 of 5 correct, "Try again" retry of the 3 missed words, then results showed **3 of 5 correct, 3 x 10 XP = 30 XP**. Confirms the whole-lesson credit fix.
- Learn hub showed 5/1575 words and 5/110 words in the current tier.
- Memory Garden opened cleanly with "Your memory garden is tidy" and no exceptions in logcat. The crash is fixed.
- Account and Plus pages render. Plus shows the benefits and, on this emulator without Play sign-in, the honest "billing unavailable" state.
- No crashes or Flutter exceptions in logcat across the session.

## Store assets produced

- `store/marketing/01_home.png` to `06_passport.png`: six 1080x1920 framed Play screenshots with captions and chips, built from real 1.20.1 emulator screens by `tool/make_store_assets.py`.
- `store/feature_graphic_1024x500.png`: new 1024x500 feature graphic (Leo logo, "Free core course. No ads. No tracking.", 1,575 words / 241 kanji / 828 grammar points, phone frames).
- `store/producthunt/01_home.png`, `02_write.png`, `03_snap.png`: three 1280x720 gallery images for Product Hunt by `tool/make_ph_gallery.py`.
- `store/screens/`: the six raw 1080x1920 source screens.

## Google Play Console

App: `com.astraiva.linguatomo`, Play Console app 4972316353536891816.

| Change | Status at end of day |
|---|---|
| Production release 47 (1.20.1), full rollout, 178 countries/regions | In review. Uploaded `app-release-upload.aab`; Play shows 47 (1.20.1), min SDK 24, target SDK 36, 19.5 MB download for new installs |
| Release notes | `<en-GB>Memory Garden now opens reliably, lesson retries keep credit for every word you answered correctly, and the Continue button now leads to due kanji reviews too. The Plus page links the Privacy Policy and Terms of Use.</en-GB>` |
| Short description | Changed to "Learn Japanese with Leo: kana, kanji, JLPT words, no ads" and submitted for review |
| Phone screenshots | Old 1080x1920 phone screenshots removed; six new 01_home to 06_passport screenshots attached and submitted for review |
| Feature graphic | Replaced with `feature_graphic_1024x500.png` and submitted for review |
| Publishing overview | All 4 changes submitted via "Send changes for review"; quick checks running with up to 14 minutes remaining at submission time |

Previous live state: version 46 (1.20.0) available on Google Play since 20 December 2026, 100% rollout, 178 countries; policy centre "No issues found". Products active: subscription `linguatomo_plus` (monthly EUR 3.99, yearly EUR 24.99, 7-day free trial) and one-time `linguatomo_plus_lifetime` (EUR 49.99).

## Google Play promo codes

- Promotion: "LinguaTomo launch Plus lifetime 2026" (Play Console promotion ID 132035076)
- Product: LinguaTomo Plus Lifetime, `linguatomo_plus_lifetime`, purchase option `lifetime`
- Codes: 50 one-time codes, each redeemable once
- Window: scheduled 31 December 2026 10:51 to 28 February 2027 00:00 console time (the first attempt with a same-minute start time was rejected: "Start and end dates must be in the future")
- Status: Scheduled, 0/50 redeemed
- CSV: `marketing/promo-codes/linguatomo-plus-lifetime-50-2026-12-30.csv` (50 rows plus header). Private, gitignored, never commit it to the public repo
- Usage rules and tracking template in `marketing/promo-codes/README.md`. One code per person by DM, never the whole list in public, never in exchange for a review or rating

## astraiva.app website (AstraivaWebsite repo)

Pushed to `main` and live. Two commits:

| Commit | Content |
|---|---|
| `64b6ab1` | Expanded `apps/linguatomo.html` (rewritten product page, 1.20.1 details, six real screenshots, Plus pricing, FAQ and JSON-LD); added `tools/hiragana-katakana-trainer.html`; added `guides/learn-hiragana-fast.html`, `guides/learn-japanese-offline.html`, `guides/jlpt-n5-vocabulary-list.html`; added `assets/img/linguatomo/{home,word,write,snap,learn,passport}.webp` (540x960 from the 1080x1920 emulator screens); updated `sitemap.xml` |
| `0eb2c19` | Home page: LinguaTomo card refreshed with 1,575 words, 241 kanji and 828 grammar points; added "Free kana trainer" link; quick-view product data updated with new features and links to the kana trainer and three guides; added the Hiragana and Katakana Trainer to the SoftwareApplication ItemList JSON-LD |

Validation: `validate_site.py` reported all JSON-LD valid, all local links present, 18 product-data entries and a valid sitemap. Live checks returned HTTP 200 for the product page, kana trainer, all three guides, `assets/img/linguatomo/home.webp` and `index.html`.

Kana trainer bug found and fixed before commit: `pickQuestion` referenced `missed` instead of `misses`, which threw a ReferenceError on load and stopped the quiz script. After the fix, the live trainer was tested in the browser: it served a prompt (for example ち), four options, accepted the right reading and showed "Correct! ち = chi". The chart toggle showed 92 cells (46 hiragana + 46 katakana).

## Product Hunt

- Draft launch page created: https://www.producthunt.com/products/linguatomo
- Tagline: "Learn Japanese with Leo. Free, offline, no ads."
- Tags: Languages, Education, Productivity. Role: Maker. Pricing: Free Options.
- Gallery: three 1280x720 images plus the site preview image.
- First comment saved (founder story, honest limits, Play and web links).
- Setup state: all 7 required items complete, 10 of 14 total. Not scheduled yet: launch only when the demo Short is ready and there is a small warm audience.
- Full record in `marketing/producthunt-launch.md`.
- Note for next time: paste the product URL without `https://` in Product Hunt's link field. With the scheme it stored `https://https://...` and the Continue button stayed disabled.

## Reddit

| Subreddit | Post | Status |
|---|---|---|
| r/SideProject | https://www.reddit.com/r/SideProject/comments/1yx7gyi/linguatomo_a_warm_offline_japanese_learning_app/ | Live, not removed at check. Founder story from the copy pack, one Play link and one web link, developer identity clear |
| r/IMadeThis | https://www.reddit.com/r/IMadeThis/comments/1yx7h85/i_made_a_free_adfree_japanese_learning_app_with_a/ | Live, not removed at check. Separate short post, not a copy of the r/SideProject text |

Replies and comment checks are still to do. No other subreddits were posted to today; r/LearnJapanese and r/JLPT need helpful answers in existing threads rather than link posts.

## Directories

| Directory | Result | Link |
|---|---|---|
| Get Indie Apps | Live, listed 30 December 2026, category Education. Free, no account needed | https://getindieapps.com/app/linguatomo |
| Bentavo | Live, category Education, free listing (paid Featured declined) | https://bentavo.com/app/android/com.astraiva.linguatomo |

Pending free directories from the playbook: AlternativeTo, SaaSHub, TinyLaunch, OpenHunts, LaunchWren, SideProjectors, Uneed (likely skip), Fazier, PitchWall, PeerPush, AppAgg/AppBrain claim later. Use the 80-word or 220-word blurb from the copy pack; add badges to the product page one at a time.

## YouTube

Not uploaded today. The upload script `D:\Dev\Monetization Project\youtube_api.py` exists with `token.json`, but `whoami` returned "AUTH ERROR: YouTube authorization missing/expired. Run: python youtube_api.py auth", which needs an interactive browser sign-in. Also no video renderer or ffmpeg is installed in this environment. Next step: re-auth the YouTube channel, build the 20 second vertical demo from `store/marketing/` screens, upload to @AstraivaApps, then add the video link to the Play listing video field, the Product Hunt launch page and `apps/linguatomo.html`.

## New marketing and tool docs today

- `marketing/pricing-research-2026-12-30.md`: pricing research and recommendation
- `marketing/copy-pack-2026-12-30.md`: taglines, Play short descriptions, directory blurbs, Reddit posts, Show HN, X, LinkedIn, press pitch, creator DM, Quora answers, rules checklist
- `marketing/seo-keywords-2026-12-30.md`: keyword clusters, Play copy, YouTube titles, guide plan
- `marketing/growth-playbook-2026-12-30.md`: channels in priority order, communities, directory list, 14-day plan
- `marketing/launch-kit.md`: messaging cheat sheet, scripts, ASO cheat sheet, measurement
- `marketing/viral-playbooks-2026-12-30.md`: viral formats and hooks for language learning
- `marketing/hidden-gems-mass-reach-2026-12-30.md`: people to reach first, free tools, communities, short-form video, promo codes, teachers, press, 7-day plan
- `marketing/producthunt-launch.md`: Product Hunt draft record and launch checklist
- `marketing/marketing-actions-2026-12-30.md`: this log
- `marketing/promo-codes/README.md`: rules for the 50 codes (CSV itself is gitignored)
- `tool/build_site_pages.py`: generator for the astraiva.app pages (re-runnable)
- `tool/make_store_assets.py`: Play screenshots and feature graphic generator
- `tool/make_ph_gallery.py`: Product Hunt gallery generator

## Afternoon update: tester code offer, Reddit edits and automation

- **Reddit posts edited** to add the tester code offer in plain words:
  - r/SideProject: https://www.reddit.com/r/SideProject/comments/1yx7gyi/linguatomo_a_warm_offline_japanese_learning_app/ now says: "I also have some free lifetime Plus codes for people who want to test it and share honest feedback. If you would like one, just comment or send me a DM. No review or post needed."
  - r/IMadeThis: https://www.reddit.com/r/IMadeThis/comments/1yx7h85/i_made_a_free_adfree_japanese_learning_app_with_a/ now says: "I have some free lifetime Plus codes for people who want to test it out. Comment or DM me and I will send one. No review or post needed, just honest feedback if you have any." Also added the missing web link.
- **Replied to the tester** (u/AnoncracyHQ) under the r/IMadeThis comment. The reply admits the mistake, explains the three ように lessons are now labelled (so that / in order to, like / as, in a way that), says the formation tables and examples are fixed and a test now guards them, and offers a free lifetime code by DM for testing with no review needed.
- **Promo code automation switched to the Browser MCP bot** used for SnapSquish and Silvae: `tool/reddit_bot.py` + `tool/bmcp_cli.mjs` + `marketing/reddit-bot/gather.js` and `send.js`.
  - Uses the logged-in Reddit session in Chrome, so no Reddit API keys or passwords are stored.
  - `python tool/reddit_bot.py --status` shows 50 total, 0 delivered, 50 left.
  - `--send` checks chat requests, chat replies and comments on LinguaTomo posts (auto-found from u/jadax/submitted.json plus `watchlist.json`), sends one unused code per Reddit username by chat and logs it in `marketing/reddit-bot/ledger.csv`.
  - Caps: 5 per run, 10 per day, 6 seconds between sends. One code per person. Codes masked in `bot.log`. Follow-ups from testers are logged for manual reply.
  - Shared-account safety: a DM only counts as a LinguaTomo request when it mentions LinguaTomo or Japanese learning; "no code needed" replies and messages about Silvae or SnapSquish are ignored (tested with sample messages).
  - Baseline saved with `--init` (12 existing chat requests and 1 existing comment ignored, watching the two launch posts). Scheduled task **LinguaTomo Reddit Code Bot** runs `--send` every 10 minutes; first run confirmed working.
  - The earlier draft API script `promo_codes.py` and its tracking files were removed so there is only one ledger per app. Code CSV, ledger, state and log are gitignored.
  - Codes are scheduled in Play Console from 31 Dec 2026 10:51 to 28 Feb 2027 00:00. The chat template tells testers to try again tomorrow if Play says the code is not active yet.
- **Tester follow-up**: u/AnoncracyHQ sent a chat message saying they would ignore the two codes (one SnapSquish code misrouted by the shared-account bot, one Silvae code). Replied in chat with the grammar fix commit link (github.com/Jadax/LinguaTomo/commit/081d5a1), the three lesson labels, and that 1.20.2 is in review on Play. No further codes sent. The misroute and fix are logged in the central feedback log at `C:\Users\Tushant\Documents\Astraiva\feedback-log.md`.
- **Copy pack updated**: sections 4.1 to 4.5 now include the code offer and testing wording; new section 12 has ready lines for posts, replies, the DM, follow-ups, early requests and review offers; new section 13 lists human voice rules and words to avoid. `launch-kit.md` and `hidden-gems-mass-reach-2026-12-30.md` carry the same offer and automation notes.
- **New doc**: `marketing/how-products-start-2026-12-30.md` looks at how top products actually got their first users and what to do next for LinguaTomo.
- **Test count in copy**: updated to 81 automated tests; fixed copy-pack source label to public.

## Release 47 went live, release 48 fixes the grammar data

- Play published release 47 (1.20.1) on 30 December 2026 ("App update published" in Play Console). It is the live production release on 178 countries.
- Because 1.20.1 shipped with the imported grammar defects, 1.20.2 (build 48) was built, uploaded to Play as production release 48 with full rollout, and submitted with release notes describing the grammar fixes. It is in review.

## Anoncracy (new forum from tester feedback)

- Tester u/AnoncracyHQ (who also helps run Anoncracy, a Reddit-style site in beta) invited us to share the three new ように lesson titles in the maker thread and ask which one people would review.
- Posted in a/indiedev: https://anoncracy.com/a/indiedev/comments/fw/three_lessons_in_linguatomo_which_one_would_you_review_first
- Post title: "Three ように lessons in LinguaTomo, which one would you review first?" It lists the three labels (so that / in order to, like / as, in a way that), asks which one a beginner would review first and what makes a grammar note click, and offers tester codes by reply or DM with no review needed. One Play link at the end.
- Add Anoncracy to the weekly check: reply to comments, share the free kana trainer or guides only when relevant, and log any bug reports in `C:\Users\Tushant\Documents\Astraiva\feedback-log.md`.
- Copy added to `copy-pack-2026-12-30.md` section 4.6 and the communities table in `hidden-gems-mass-reach-2026-12-30.md`.

## Anoncracy (Reddit alternative)

- Forum: https://anoncracy.com (small Fediverse-style communities with elected moderators). The tester u/AnoncracyHQ helps run it and invited a maker thread.
- Account: u/jadax already logged in. Joined a/indiedev (15 members).
- Live post: https://anoncracy.com/a/indiedev/comments/fw/three_lessons_in_linguatomo_which_one_would_you_review_first
  Title: "Three ように lessons in LinguaTomo, which one would you review first?"
  Body asks makers which of the three labelled lessons they would review first, what makes a grammar note click, and offers tester codes by reply or DM (no review needed) with the Play link.
- Status: live, 0 comments at first check. Post copy is casual, no em dashes, no AI filler. Anoncracy added to the playbook in `launch-kit.md` and `hidden-gems-mass-reach-2026-12-30.md`.
- Next: check replies every day, answer as a person, send a code to anyone who asks. Do not cross-post the same text across communities. A follow-up maker update can go in a/indiedev after 3 to 4 days if there is something new to show.

## GitHub marketing resources review and repo polish

- Reviewed all 12 supplied GitHub links and wrote `marketing/github-marketing-resources-2026-12-30.md` with a link by link verdict and action checklist.
- Best finds:
  - `pr124/app-development-marketing-links`: Remotion/animockup for repeatable Shorts, Postiz/Post Bridge for scheduling, onboarding teardown patterns (goal question, personalise, value first, soft paywall), Reddit first-100 playbook. Skip AI UGC/avatar factories and astroturf tools.
  - `AsoBeast/asobeast`: open-source ASO keyword rank tracker for App Store and Google Play. Self-host with Docker (AGPL-3.0) or 7-day hosted trial. `google-play-scraper` for quick competitor checks.
  - `Gingiris/gingiris-aso-growth`: on Google Play the long description carries real search weight, Android vitals affect ranking, and store listing experiments do not need review.
  - GitHub blog 5 tips for promoting an open-source project: clear problem, docs and screenshots, fast replies, easy contributor/reporting path.
- Skipped: AI ad generators and agency-style AI marketing stacks (generic voice, heavy setup), Mautic/phpList email suites (no list yet), GitHub Marketplace apps (dev tools), GitHub's 2026 AI/Git blog roundup (not marketing), dead github.pluskevin.com mirror (HTTP 550).
- Repo polish done on `Jadax/LinguaTomo`:
  - Description: "Free core Japanese learning app with Leo the cat: kana, kanji, 1,575 words, N5 to N1 grammar, offline lessons and spaced repetition. Flutter for Android, web and iOS."
  - Website: https://astraiva.app/apps/linguatomo.html
  - Topics: android, flutter, japanese, jlpt, language-learning, offline-first, spaced-repetition.
  - README now opens with a Try LinguaTomo block (Play, web, product page, free kana trainer, privacy policy), three real screenshots, and a link to open issues.
  - Added `.github/ISSUE_TEMPLATE/bug_report.md` and `grammar_fix.md` so testers can report bugs or grammar corrections easily.
  - Published GitHub release v1.20.2: https://github.com/Jadax/LinguaTomo/releases/tag/v1.20.2

## ASO check, Play description, Kana Short and vitals

- **Release 48 (1.20.2) is live** in Play Console production: Latest release 48 (1.20.2), 178 countries/regions.
- **First ASO keyword check done** with `google-play-scraper` (US Play storefront, 46 keywords plus 16 long-tail phrases). LinguaTomo ranks #1 for "LinguaTomo" and not in the top 25 for any head keyword yet, which is expected with 1 install and 0 ratings. Head terms are held by apps with 50k to 5M installs. Better early targets: japanese handwriting practice app, learn japanese offline, japanese writing, jlpt n5, learn japanese offline free, japanese kana writing app, katakana practice offline. Full data and competitor table in `marketing/aso-keyword-check-2026-12-30.md`.
- **Play full description updated** (2,945 characters) and submitted for review:
  - Corrected facts: 1,575 words, 46 hiragana, 46 katakana, 241 curated kanji (N5 to N3 core sets), 828 grammar points N5 to N1, context sentences for beginner words, Snap & Grade Android-only with 3 free checks a day.
  - Natural search phrases added: learn Japanese offline, hiragana, katakana, kanji, JLPT N5/N4/N3, Japanese grammar, Japanese vocabulary, kana writing, spaced repetition, free, no ads.
  - Short description kept as "Learn Japanese with Leo: kana, kanji, JLPT words, no ads" (56 characters).
  - Play store listing experiments redirect to Listings at current traffic (1 visitor, 0 experiments). Deferred until there are a few hundred visitors; no custom listing needed yet.
- **Android vitals checked** (30 Dec): crash, ANR, LMK, memory, start-up and rendering all show "Data unavailable" because 1 install is below the reporting threshold. No Play warnings. Check weekly at the vitals overview link in the ASO report.
- **Kana Short template built**: `tool/make_kana_short.py` uses Pillow and local ffmpeg to render a 1080x1920, 16 second vertical video with hooks, stroke count, real word, real app writing screen and end card. Sample outputs: `marketing/demo/kana_ki_16s.mp4` (1.0 MB), `kana_ki_16s.jpg` cover and `kana_ki_16s.txt` title + description. Reusable with `--kana`, `--romaji`, `--strokes`, `--word`, `--word-romaji`, `--word-meaning`. Uses local ffmpeg already installed, so no Remotion install was needed. Ready to post on Shorts, TikTok and Reels once YouTube auth is refreshed.
- **Onboarding goal question (deferred)**: not shipped in this pass. Most first-time users pick their level on the loading screen, so a goal question needs a flow change plus a way to read day-2 return. Play Console only shows 7-day device retention and data is unavailable at 1 install. Keep it as the next product experiment after more users; do not add an analytics SDK without revisiting the privacy promise.

## Comms handling and EOSEN listing

- Wrote `marketing/comms-runbook.md` with where to check, voice rules, reply starters, code rules and logging. Added `C:\Users\Tushant\Documents\Astraiva\comms-log.csv` for conversations.
- Checked all live channels on 30 Dec:
  - Reddit posts: no new comments on r/SideProject or r/IMadeThis since the tester thread. No new LinguaTomo chat asks (bot status: 50 codes left, 0 sent; log shows only two manual-review messages that were about Silvae, left for Silvae's own channel).
  - Anoncracy: 3 notifications, all first upvotes (LinguaTomo, SnapSquish, Silvae). 0 comments, 0 messages.
  - GitHub: 0 issues.
  - Play reviews: 0 reviews.
  - Gmail `App/LinguaTomo`: 4 conversations. Two are old (IARC rating notice from Aug, old policy rejection from Aug 21 already resolved; app is live now). Two new:
    - **EOSEN** (Taeheon Kim): invited LinguaTomo to a discovery site for indie browser apps. Replied yes in Gmail. Created an EOSEN account for astraiva.apps@gmail.com, verified the email, and published **LinguaTomo** publicly under Education with the feature graphic as cover and a clear description. Live: https://eosen.vercel.app/creation/creation-d7b7b5b7-1c68-4aad-b21a-d18db3f063dd. Account details saved privately at `C:\Users\Tushant\Documents\Astraiva\eosen-account.txt`.
    - **TapTry** (Romil): cold pitch offering a browser demo link. LinguaTomo already has a free web app, so no reply sent; logged as cold pitch and skipped.
- Added a daily OpenCode automation "LinguaTomo daily comms check" at 10:00 Africa/Johannesburg to sweep Reddit, Anoncracy, Gmail label App/LinguaTomo, GitHub issues and Play reviews, reply to real people in the LinguaTomo voice and log anything important.

## Tester and testing resources review

- Reviewed 13 supplied GitHub, forum and XDA links. Full verdicts are in `marketing/testing-resources-review-2026-12-30.md`.
- Useful:
  - GitHub Community discussion 212996 recommends **Maestro** (open-source YAML UI flows, works with Flutter, CI) and **Patrol** (Flutter integration tests with native dialogs). Best next step for on-device smoke flows.
  - `takahirom/arbigent` and `pierridotite/mobile-agent-testers` are AI exploratory testers for Android, iOS and web. Good for a one-off pre-release bug hunt with API keys, not a release gate.
  - `android/testing-samples` and `android/android-test` are official native Android testing references. Useful only if we add native Kotlin tests for billing, permissions or notifications.
- Not useful right now:
  - `assessment-platform` topic is online exam software, not app testing.
  - `android-app-test-automation` has 2 tiny repos; `android-unit-testing` is small sample apps; `testers-wanted` has 7 tiny repos.
  - XDA "12 Testers GT" thread, Fossify discussion 57 and closed-test reciprocity groups are for apps trying to meet Play closed testing requirements. LinguaTomo is already live, so do not post it there. Keep as a fallback for future closed feature tests.
- Added `docs/TESTER-GUIDE.md`: clear 10 minute tester checklist (onboarding, word lesson and retry, Memory Garden, writing studio and Snap & Grade, N3 ように labels, offline, Plus page) and exactly how to report with version and device. Linked from README.
- No app code changes in this pass; LinguaTomo stays on 1.20.2+48 with 81 tests passing and `flutter analyze` clean.

## Tester communities research (update to old r/AndroidAppTesters guide)

- The r/AndroidAppTesters post is 10 months old and is about Google Play's 12 testers / 14 days closed-test rule. LinguaTomo is already live, so closed-test swap groups are a fallback only, not a growth channel.
- Added `marketing/tester-communities-2026-12-30.md` with active 2026 options:
  - Reddit: r/TestMyApp (about 33k), r/betatests (about 30k, Discord), r/alphaandbetausers (about 51k), r/AndroidTesting (newer, Discord), r/AndroidClosedTesting, r/AndroidAppTesters, r/12TestersIn12Hours, r/12TesterFor14Day, r/AndroidAppTesting, r/TestersCommunity.
  - Free closed-test swap platforms: TestLoop (testloop.community), AndroidBetaTesting.com, Betabee (betabee.app), BetaLobby (Play app), TestTrack (new 2026 Play app), Testers Community (free peer app, paid upsell), PlayTestStore, CloseBeta, 12Tester, 12 Testers GT.
  - General feedback and launch: BetaTesting.com/BetaBound (managed panels), BetaList, Product Hunt, Hacker News Show HN, Indie Hackers, EOSEN and Anoncracy.
  - Discord/Telegram: r/betatests Discord, r/AndroidTesting Discord, Telegram "Google Play testing group". Read rules before posting.
- Plan for LinguaTomo: keep learner communities and direct tester codes for real feedback. If a closed feature beta is needed later, start with TestLoop, AndroidBetaTesting or Betabee (free, track opt-ins), not paid testers.
- **Posted LinguaTomo tester calls** (30 Dec, live):
  - r/TestMyApp: https://www.reddit.com/r/TestMyApp/comments/1yxhvzm/looking_for_testers_linguatomo_japanese_learning/
  - r/betatests: https://www.reddit.com/r/betatests/comments/1yxhx4h/testers_wanted_linguatomo_a_calm_japanese/
  - r/alphaandbetausers: https://www.reddit.com/r/alphaandbetausers/comments/1yxhxw1/android_beta_linguatomo_a_calm_japanese_learning/
  - Each post is slightly different, points to `docs/TESTER-GUIDE.md`, offers lifetime test codes with no review needed, and asks for phone/browser details. The Reddit bot auto-discovers comments on these posts because they mention LinguaTomo.
- Added GitHub repo topics `testers-wanted`, `beta-testers` and `app-testing` so the repo shows up in those topic lists.
- Also added the "Android smoke (API 36)" workflow note above.

## On-device smoke test (Maestro/Patrol recommendation put to work)

- Added Flutter `integration_test` dev dependency and `integration_test/smoke_test.dart`.
- The smoke test runs the real app on the Android 16 (API 36) emulator and covers: fresh onboarding (Starter), the first word lesson (intro, all 5 words introduced and quizzed correctly, "5 of 5 correct" result), Memory Garden opening from the Nest card, Writing studio and Passport.
- Ran locally with `flutter test integration_test/smoke_test.dart -d emulator-5554`: **passed** (28s after build).
- Added `.github/workflows/android-smoke.yml`: manual run or on pull requests touching lib/test/integration_test/pubspec/android; runs `flutter pub get`, `flutter analyze`, `flutter test`, then the smoke test on an API 36 emulator via reactivecircus/android-emulator-runner.
- README documents how to run it. The existing 81 unit and widget tests stay the fast gate.

## IndieAppCircle listing (same tester exchange as Silvae)

- Listed LinguaTomo on IndieAppCircle under the same astraiva.apps account as Silvae: https://www.indieappcircle.com/apps/j57582aqfqxnx7pr530qrqfp2x8n2m14
- Setup: Web + Android, Education, 5 credits per test, 5 minutes. Android access is "Anyone on Google Play" so the live Play link just works. Tester instructions ask for the first lesson, one wrong answer and the retry, then searching the grammar library for ように, and to say what confused them or broke. No signup or review asked.
- Credits: added the IndieAppCircle feedback badge to the LinguaTomo page footer on astraiva.app (commit 87bdb09), next to the other product badges. It uses the Ask badge until the listing has approved tests to show. The shared balance at check is 60 credits, 22 pending from 4 tests sent, and Silvae, LinguaTomo and SnapSquish are all visible in the feed and taking tests. LinguaTomo is around #178 of 460 (feed page 9).
- Filled the IndieAppCircle discoverability page to 8 of 8: Education + Freemium, three key features, two use cases, alternatives (Duolingo, Anki, WaniKani), three FAQs (who it is for, account needed, data safety) and a 356-character summary for AI assistants. Links are rejected in FAQ answers, and auto-answered questions (Is LinguaTomo free?) cannot be added; those were left to the automatic answers.
- This listing is now a tester channel alongside the Reddit tester posts and direct codes. Testing other IndieAppCircle apps is what funds the credits that keep the listing live, so keep the balance at 10 credits or more.

## IndieAppCircle tester feedback: web link and emoji cleanup (31 December)

First IndieAppCircle test feedback arrived from Amy. She could not open the app because the listing only linked Google Play and no web link, found the course path unclear and said emoji throughout the app made it feel lower quality. Actions:

- **Listing fixed on IndieAppCircle**:
  - App link is now https://astraiva.app/apps/linguatomo.html so the Visit button opens a page with both "Get it on Google Play" and "Try the web app" (https://jadax.github.io/LinguaTomo-Web/). Google Play testers are one tap away and web testers can open the app without installing.
  - Description rewritten with the course path (start with hiragana and katakana, then 1,575 words, 241 curated kanji and 828 grammar points from N5 to N1) and the source (grammar library adapted from the open Hanabira collection, CC BY-SA, credited in the app).
  - Testing instructions updated with both links. The description URLs show as plain text on the public page, so the Visit button is the reliable route.
- **Tester response**: approved and paid 5 credits, replied on the feedback page with the web link, the course summary and what changed. Grew the shared account to Verified Tester (balance after approving was 85 credits).
- **App 1.20.3+49 (submitted to Play Production, full rollout, in review)**: removed emoji glyphs from every view and widget and replaced them with Material icons:
  - word categories, difficulty tiers, growth stages, weekly challenges, achievements, trophies, missions, postcards, seasonal stories, festival calendar, conversations, Memory Garden chips, rank markers, Nest memories and Leo pose badges
  - word lesson intro uses the category icon; the quiz uses a speaker icon and reveals the category icon only after answering (listening mode still hides it until the answer)
  - Passport share text and account credit line no longer include symbols
  - small UI fixes: curly-brace lint in account and photo quota
  - tests: updated the listening quiz test, added `test/emoji_policy_test.dart` so emoji cannot return to `lib/views` or `lib/widgets` unnoticed (82 tests total, all pass, analyzer clean, Android 16 smoke flow passes)
  - refreshed `store/screens/quiz.png` and `store/marketing/02_words.png` from the debug build; the new 02 screenshot is uploaded to the Play asset library (31 Dec) and still needs selecting in the phone screenshots list on the next listing edit.
- **Web app deployed**: rebuilt with `tool/verify.ps1` and pushed `Jadax/LinguaTomo-Web` commit `359955d` (deploy of source `dcbc6ce`).
- **Play submission**: release notes "<en-GB>Lessons, rewards, postcards, stories and the Passport now use simple consistent icons instead of emoji. Your progress and lessons are unchanged.</en-GB>" submitted with release 49 (1.20.3); quick checks were running at submission.
- **Cause and guard**: the listing was checked only from the owner side, not opened as a web visitor clicking Visit; the visual pass checked tests and copy but not glyph quality. Before calling a tester listing ready: open it logged out or in a fresh tab, click Visit on desktop and phone widths, and scan screenshots for emoji.

## Comms automation, pricing check and 31 Dec morning sweep

- **Automation updated**: "LinguaTomo comms check (10:00 and 18:00)" (id `aut_2c8319feb001h3uTpdXi0ejn0M`) now runs twice daily at 10:00 and 18:00 Africa/Johannesburg (cron `0 10,18 * * *`). The prompt lists every channel: five Reddit posts, Reddit bot/chat/ledger, IndieAppCircle feedback and listing comments, Anoncracy post/messages/inbox, Gmail label and inbox, GitHub issues, Play reviews and promo codes, and EOSEN. It requires voice rules, feedback logging, fixes with knock-on checks, repo commits and no public codes. Runbook updated (`marketing/comms-runbook.md`).
- **Play email notifications on**: enabled for astraiva.apps@gmail.com on Testing feedback and all App reviews (1 to 5 stars and updated reviews). They were all off before.
- **Morning sweep 31 Dec**:
  - Reddit posts (r/SideProject, r/IMadeThis, r/TestMyApp, r/betatests, r/alphaandbetausers): no new comments, questions or code asks. r/betatests has only the AutoModerator comment; r/IMadeThis has the previous tester thread and reply.
  - Reddit bot: 50 codes, 0 sent, 0 new requests. Task running every 10 minutes, last run 09:52.
  - IndieAppCircle: LinguaTomo feedback from Amy already approved and replied; no new feedback, comments or feature requests. Shared balance 92 credits, 10 pending.
  - Anoncracy: 0 comments, 0 messages; notifications are upvotes only.
  - Gmail: replied to Taeheon (EOSEN) thanking him; publishing was smooth and I'll share the kana trainer once it has its own page.
  - GitHub: 0 open issues. Play reviews: 0.
  - Promo codes: **Live** at 17:17 SAST on 31 Dec, 0/50 redeemed, window 31 Dec to 28 Feb 2027. Bot templates updated from "try again tomorrow, the batch opens on 31 Dec" to "wait a little and try again, the batch opens on 31 Dec", and `marketing/promo-codes/README.md` gives the 10:51 SAST activation time.
- **Release 49 (1.20.3) is live**: Play production shows Active latest release 49 (1.20.3), 178 countries/regions. Play also notified "App update published".
- **Pricing verified in Play Console**:
  - Subscription `linguatomo_plus`: base plans `monthly` and `yearly` are Active in 175 countries each; offer `free-trial` is Active in 175 countries, new customers only, never had this subscription, 7-day free trial phase, no end date.
  - One-time product `linguatomo_plus_lifetime`: purchase option `lifetime` is Active (Buy) in 174 countries/regions.
  - Local prices match the planned base prices before tax: France EUR 4.79/month (20% VAT), EUR 29.99/year, EUR 59.99 lifetime; US USD 4.29, 26.99, 54.99; UK GBP 3.99, 24.99, 49.99; South Africa ZAR 86.99, 539.99, 1,099.99. These equal EUR 3.99 / 24.99 / 49.99 before local tax, which Google Play shows tax-inclusive at checkout.
  - Product IDs in `lib/config/monetization_config.dart` match Play (`linguatomo_plus`, `monthly`, `yearly`, `free-trial`, `linguatomo_plus_lifetime`). The Plus page reads prices from the store and shows no hardcoded numbers.
- **Site pricing wording**: base prices before tax, Google Play shows the local price including applicable tax, in the table and FAQ; updated astraiva.app/apps/linguatomo.html (site commit `29e8527`) and `tool/build_site_pages.py`.
- **Comms log**: EOSEN reply and Amy IndieAppCircle reply added to `C:\Users\Tushant\Documents\Astraiva\comms-log.csv`.

## IndieAppCircle check, QuietCabinStudio feedback and 1.20.4 (31 December)

- **IndieAppCircle status**:
  - LinguaTomo: #112 of 466 (feed page 6, top 25%), 9 members saw it in 30 days, 3 page visits, 2 tests, 2 approved. First test from Amy (listing link/emoji feedback) and second from QuietCabinStudio (layout and feel feedback).
  - Shared account: 82 credits, 10 pending, 4 tests given (2 approved, 2 awaiting owner approval, 0 rejected). Tests given: Postfolio, Random Archive, MercyDeck and the IndieAppCircle onboarding test. Credits are healthy (enough for 16 tests at 5), so no urgent need to test more; testing one occasionally keeps the exchange fair.
  - QuietCabinStudio's LinguaTomo feedback: liked the feel; asked for the Continue learning button without scrolling, more space between "Tap the speaker to hear it" and "Got it", a tap animation on the speaker and optional cozy animations. It was approved and replied to on the shared account (the first reply was accidentally written for Silvae and corrected by the Silvae chat).
- **Fixes shipped in 1.20.4+50** (submitted to Play Production, full rollout, in review at 17:17 SAST; web deployed as `2ff1f17`; source commit `d5a1ec7`):
  - Continue learning card moved directly under the daily goal, above the Nest artwork, so the main action is on the first screen.
  - Press bounce added to the big speaker circle on word intro and quiz.
  - Fixed 24px gap after the first-lesson speaker tip before Got it.
  - New widget test `test/dashboard_primary_action_test.dart` keeps Continue learning on the first screen at 390x844. 83 tests pass, analyzer clean, `tool/verify.ps1` passed.
  - Release notes: "Continue learning now sits at the top of the Nest so you can start your next lesson without scrolling. The speaker button bounces when tapped, and the first-lesson tip has more breathing room."
- **More tester platforms found and used** (details in `marketing/tester-communities-2026-12-30.md`):
  - AppTesters.io: LinguaTomo listed under the same account: https://app.apptesters.io/apps/23-linguatomo, live and taking tests at #2 of 7 (feed page 1, top 29%), 5 credits per test, Web + Android, Education. SnapSquish stays #3.
  - BetaLoop: LinguaTomo launched on the same account: https://www.betaloop.app/products/c2bd97c8-81d0-496e-a61e-8474dc99a224, live, Web, Education, 5 testers wanted. Tagline, What to try and About verified on the public page.
  - Makers Wall: published https://makerswall.io/projects/dd8672b7-a6a5-4ca0-9016-92ebd496264a, on hold until we send one test report (about 20 min); first test pays 40 credits and opens LinguaTomo at the top for 3 days.
  - AppSwap: LinguaTomo request under review (Web), id 71: https://appswap.net/request/queued?id=71. 1 welcome credit used; email to astraiva.apps@gmail.com when approved.
  - TestMyBuild: account created (handle astraiva), LinguaTomo draft saved: https://testmybuild.app/apps/0138a52e-7117-4f06-8d47-4198c9ae0696. Listing needs 10 credits earned by testing apps; paid skip not used.
  - Also reviewed and catalogued: TestTheBuild, TesterBuddy, TestSwap.dev, tswap.app, OnOut, AndroidTester.io, the free launch/directory list from `jansytzeh/awesome-free-app-launch-places`, `ad-o-matic/indie-app-directory`, r/IndieAppSwap and r/IndieAppSynergy. Skipped review-swap sites (TesterSwap, OnTopRank, RankTopApp), iOS-only Raizy, and closed-test-only groups for this live app.

## 18:00 comms check (31 December)

- **Reddit**: all five posts unchanged, only the existing r/IMadeThis tester thread and the r/betatests AutoModerator comment. No new code asks. **Reddit code bot schedule fixed**: the Windows task had only two daily triggers (08:50 and 18:50), so it had not run since 09:52. Re-created "LinguaTomo Reddit Code Bot" as a 10 minute repeating task and confirmed a run at 18:01 wrote to the log. 50 codes left, 0 sent. The Silvae and SnapSquish code bot tasks still show the same twice-daily triggers and should be fixed in their own chats.
- **IndieAppCircle**: no pending tests; 82 credits, 10 pending. QuietCabinStudio LinguaTomo feedback already approved and replied to. Posted a follow-up reply now that 1.20.4 is live: Continue learning at the top of the Nest, speaker bounce and more room around the first-lesson tip.
- **Anoncracy**: 0 comments, notifications are upvotes only.
- **Gmail (App/LinguaTomo)**: only platform notifications (Makers Wall on hold, AppTesters live, AppSwap live). AppSwap support moved LinguaTomo to the company email account after the personal-email signup issue: dashboard now shows astraiva.apps@gmail.com (Rustic Gecko 2719), LinguaTomo in queue #3, Silvae in queue #2, balance 0. The GitHub-linked Shy Sparrow 7860 account is scheduled for deletion; no more AppSwap mail should go to the personal address.
- **GitHub**: 0 open issues. **Play reviews**: 0.
- **Play**: release 50 (1.20.4) is now live in Production, 178 countries. Promo codes are Live, 0/50 redeemed.
- **Other tester platforms**: AppTesters account now Shrimp level, 6 credits, 1 test given, 0 pending reviews, enforcing company profile name Astraiva; LinguaTomo live at #2 of 7, no feedback yet. BetaLoop, Makers Wall and TestMyBuild have no new replies; AppSwap merged as above.

## Outreach tracker and more community sources (31 December)

- Added `marketing/tester-outreach-tracker-2026-12-31.md` as the single tracker for every platform, thread, comment, feedback item, fix and code status.
- Checked the extra community and testing links:
  - Get12Testers (http://get12testers.com): closed-test credit exchange with 14-day cycles. Listing costs 60 credits, earned by testing 3 apps through their cycle. Closed-test only.
  - Tester Streak (https://tester-streak.vercel.app): closed-test swaps, streaks, 14-day calculator and guides. Closed-test only.
  - r/AndroidAppTesters: give-and-take 12-tester closed-test swaps. Rules require testing others, official store links only, no spam, quality feedback. Not a fit for a live app promo.
  - r/TestersCommunity: closed-test posts with flairs; rules require genuine feedback, screenshot proof and no self-promo. Not a fit for a live app promo.
  - r/AndroidClosedTesting: closed-test swaps and 12-tester requests. Skip for live LinguaTomo.
  - r/TestMyApp: already posted and checked; no new comments.
- None of the closed-test places got an account or post. They are watch only in the twice-daily check for a future closed feature beta. Updated `marketing/tester-communities-2026-12-30.md`, `marketing/comms-runbook.md` and the comms automation prompt (new item 10; next run 1 Jan 10:00 SAST).
- Community posting approach recorded: lead with context and the problem, not "looking for testers"; ask for one focused thing; keep the window short; let people opt in; fix and reply with what changed. Voice rules stay in force: casual, warm, short, no em dashes, no AI filler.
- Codes: 50 lifetime codes, 0 sent, 0 redeemed. Play promotion Live, window 31 Dec 2026 to 28 Feb 2027. Reddit code bot now runs every 10 minutes (fixed 31 Dec, last run 18:01).

## 1 January 2027: Makers Wall opened

- Tested Topmate / WINIST for Ram Chouhan on Makers Wall using the company Astraiva account and astraiva.apps@gmail.com. The app is at https://topmate.io/ram_chouhan11, free digital product "winist" accessed from Topmate; no phone number was entered.
- Covered WINIST web: onboarding name and language, daily reward, tasks add/edit/complete/delete, money expense/income/savings and a second cash account, one goal, settings default currency (INR to EUR) and language (Spanish and back). Not covered: udhaar tracking, Snip Sprint, trophies, theme colours, audio.
- Submitted a genuine report on 1 Jan (20 minutes spent): NIT BUG "1 goals in motion" should read "1 goal in motion"; MINOR UX deleting a task removes it immediately with no Undo or confirm. The report and score appear in the Makers Wall test history.
- Result: LinguaTomo is now **OPEN** on Makers Wall, #2 of 24 open, boosted first in the Open section until Mon 4 Jan 5:45 AM. 40 credits earned (2 report unlocks), 0/3 testers and 0 reports so far. The old on-hold email is resolved.
- Updated `marketing/tester-outreach-tracker-2026-12-31.md` and private `accounts.md`.

## 1 January 2027, 10:00 comms check

- **BetaLoop**: LinguaTomo now shows 1 of 5 testers (first tester joined since yesterday). 0 tests sent and no feedback yet. Dashboard and /reviews checked.
- **Makers Wall**: LinguaTomo open at #3 of 24, boosted in Open until 4 Jan 5:45 AM. 0/3 testers, 0 reports, 40 credits.
- **AppSwap**: company account Rustic Gecko 2719 has LinguaTomo queue #3 and Silvae queue #2, no reviewer feedback yet. Support replied on 31 Dec 19:08 offering to move/close; company Gmail confirmed on 1 Jan 09:03 that no move is needed and the personal-email account is already scheduled for deletion. No LinguaTomo action needed.
- **Reddit**: all five posts have no new comments (r/betatests only AutoModerator). Reddit bot is running every 10 minutes again: brief "No browser is connected" errors from 08:30 to 09:00 cleared by 09:10. 50 codes left, 0 sent, 0 code requests. Manual-review messages at 09:10 and 09:20 were about SnapSquish, ignored for LinguaTomo.
- **IndieAppCircle**: no pending tests; 82 credits, 10 pending. QuietCabinStudio follow-up already posted; no new comments or feedback.
- **Gmail App/LinguaTomo**: 14 conversations, no new LinguaTomo messages beyond the AppSwap support thread and platform notices. **Anoncracy**: 0 comments, upvotes only. **GitHub**: 0 issues. **Play**: 0 reviews, promo codes Live 0/50, release 50 (1.20.4) live.
- **Other platforms**: AppTesters still 6 credits, 1 test given, 0 pending reviews, no LinguaTomo feedback. TestMyBuild draft still 0 credits. Community watch (r/TestMyApp, r/AndroidAppTesters, r/TestersCommunity, r/AndroidClosedTesting): only closed-test swap posts, no helpful non-promo reply needed. Get12Testers and Tester Streak watch only.

## 1 January 2027, 18:00 comms check and 1.20.5

- **AppTesters feedback #45 (first LinguaTomo tester)**: Châu Công Phan (chaucong0) tested the web app and found four things: no retry for a missed word on a passed 4/5 results screen, Next word's bottom clipped at 1280x720, the daily goal showing 50/50 after a 40 XP first lesson, and grammar search for ように in N5 matching hidden text with no hint while N4 had 8 matches with no counts on the level tabs. Approved the feedback (5 credits paid to tester), replied with what changed and fixed all of it in 1.20.5+51:
  - Next word and See results now sit in a persistent bottom bar; passed results offer Retry 1 missed word or Retry N missed words; the results XP line now matches the XP actually awarded including streak bonuses; the daily goal uses real XP earned today from lessons, missions, postcards and challenges; grammar search shows per-level match counts and a Match snippet when the query only hits explanation or example text.
  - Fixed a 16px word intro overflow at 1280x720 uncovered by the new short-viewport widget test (ResponsiveContent now constrains width outside IntrinsicHeight and the first-lesson tip no longer forces a 280px inner width).
  - New tests: word lesson results retry and 1280x720 bottom bar, dashboard daily goal, grammar search counts and snippets, daily XP persistence and reset, grammar search corpus check. 88 tests pass, analyzer clean, `tool/verify.ps1` passed, release `e8a282c`.
  - Web deployed by the Pages workflow: commit `9c4d38b` (`version.json` 1.20.5 build 51). Play release 51 (1.20.5) uploaded and sent for review after quick checks. Release notes: "Lessons now let you retry missed words right from the results screen, and Next word stays in view on shorter screens. The daily goal shows the XP you actually earned today, and grammar search shows match counts by level plus the line that matched. Thanks for the feedback."
  - Uploaded the 46.3MB stripped app bundle (debug symbol metadata removed and re-signed with the upload key) to get under the 50MB browser upload limit. Play showed the expected warning that debug symbols were not uploaded. The normal 76.4MB app-release.aab is also in build outputs.
  - AppTesters listing is now paused because the account balance dropped from 6 to 1 credit, below the 5 credit tester reward. Tested PageLock Reader web for Tina Allen on AppTesters with 940 characters of specific feedback (first section, timer, 211-book count vs 100 in listing, repeated section numerals, comprehension answer visible); +5 credits pending owner approval within 48h. Approval restores 6 credits and should unpause LinguaTomo.
- **Makers Wall**: 2 of 3 testers joined. Ram Chouhan submitted a 1-finding report (MAJOR BUG "IT IS TOO DIFFICULT", too complex to use, no screen or browser given). Unlocked for 20 credits (balance 40 to 20), replied on the finding asking which screen and browser felt complex and pointing to Continue learning as the first step. Project returned to OPEN at #5 of 22 open, boosted first in Open until 4 Jan 5:45 AM. ABO Automobiles still testing with about 6d 19h left. Report awaits acceptance and auto-accepts in about 4d 21h.
- **Play**: release 50 (1.20.4) was live at the start of the check; release 51 (1.20.5) is now submitted and showing Changes in review. Reviews 0, promo codes Live 0/50, release 50 was the active production release before 51.
- **Reddit and bot**: 5 posts unchanged, only the existing r/IMadeThis AnoncracyHQ thread with the reply. Bot runs every 10 minutes, 50 codes left, 0 sent, 0 code requests, ledger empty.
- **IndieAppCircle**: no pending tests, 82 credits, 10 pending, no new comments, no new feedback beyond the existing QuietCabinStudio thread with reply.
- **Anoncracy**: post 0 comments; messages and inbox only old upvote notifications. **EOSEN**: listing live, 0 comments, 0 starts. **GitHub**: 0 open issues. **AppSwap**: company account still balance 0, LinguaTomo queue #3 and Silvae queue #2 waiting for reviewers, no reviewer feedback. **BetaLoop**: no feedback yet, 1 tester joined. **TestMyBuild**: draft still not submitted, 0 credits.
- **Gmail App/LinguaTomo**: 20 conversations. Two cold sales pitches arrived (Randall Swift, connect Tap) and were left unanswered. AppTesters pause email and Makers Wall report emails were handled on the platforms. No real user question is waiting.
- **Community watch**: r/TestMyApp, r/AndroidAppTesters, r/TestersCommunity and r/AndroidClosedTesting still only have closed-test swap posts, no helpful non-promo reply fits. Get12Testers and Tester Streak remain watch only.

## 1 January 2027, 18:45 follow-up check and Gmail cleanup

- Company Gmail (astraiva.apps@gmail.com) had 12 unread emails. Read and cleared all of them to zero unread. LinguaTomo related unread items were already handled earlier: AppTesters paused and new feedback notices, TestMyBuild draft reminder, Makers Wall report and tester claim notices, the Topmate report-read notice and Ram's digital product email. Cold pitches from Randall Swift (SaaSCity) and connect Tap were read and left unanswered. Auth0 newsletter read and cleared. Pulse and Uneed/SnapSquish messages were read and left for their own app chats; Uneed declined the free waiting line and paid launches were not bought.
- Updated the LinguaTomo twice-daily comms automation prompt and `marketing/comms-runbook.md` so future sweeps open every unread company Gmail message and leave handled mail marked read, ending at zero unread. Also added the AppTesters 5 credit floor note to the automation prompt.
- Fresh checks at 18:45: Reddit 5 posts unchanged (r/IMadeThis has the same 2 comments), bot 50 codes left, 0 sent, 0 requests. IndieAppCircle no pending tests, 82 credits. Anoncracy 0 comments and no messages. EOSEN 0 comments and 0 starts. Play release 51 (1.20.5) has passed quick checks and is in review; reviews 0; promo codes Live 0/50. AppTesters still 1 credit, PageLock Reader feedback awaiting approval with +5 credits pending. Makers Wall still OPEN #5 of 22, 2/3 testers, no reply yet from Ram and no report yet from ABO. AppSwap queue #3 and #2 waiting with 0 feedback. BetaLoop no feedback yet. TestMyBuild draft still 0 credits. GitHub 0 open issues. Pages workflow succeeded for 807c343.

## 1 January 2027: GitHub research, Japan Exam Path and release 1.20.6

- Reviewed the supplied resources as patterns only, with no third-party content copied: awesome-japanese-study-materials, Hanabira, Nihongo (30-day beginner), Japanese_Learner (Tsuji), learnbot-mcp Japanese learning doc, Kana Dojo, JLPT_N5, donkuri learn-japanese, awesome-japanese and GitHub topic japanese-practice. Strong patterns borrowed: one guided path with time-boxed checkpoints, teach first then quiz on the same material, one obvious next action, kana first, active speaking and writing beside JLPT prep, and honest exam limits. Licences checked; Kana Dojo AGPL code and unlicensed repos were not reused.
- Researched official exam and work pathways: JLPT N5 to N1 (no speaking or writing section; N5 pass 80/180 with 38/120 and 19/60 minima), JFT-Basic A2.2 used for Specified Skilled Worker, SSW age 18 plus job offer and skills test, many job ads asking N3 or higher. Sources and learning evidence are written in `docs/LEARNING_METHOD.md`.
- Evidence used: spaced retrieval, retrieval practice with feedback, explicit grammar plus use, graded input, output and shadowing, handwriting, healthy gamification without hearts, lives, public leagues for minors or streak guilt.
- Shipped 1.20.6+52:
  - Japan Exam Path with goal choice (JLPT N5, JLPT N4, JFT-Basic), 7 checkpoints derived from real activity, official exam links and honest work notes; dashboard card and Learning Hub link.
  - Speaking practice view (listen, repeat out loud, self-check) plus Daily Conversation self-check, with one 5 XP daily bonus. Kana quiz passes save locally, award 10 XP once and feed the path. Starter word check saves best score out of 10.
  - Passport now uses completed Can-Dos only for displayed study stage; placed-out missions unlock content but never count as evidence. Can-Do missions hide the translation until answered and add Hear the phrase. Comfort mode removes the Weekly Challenge Speed Round countdown.
  - Tests: 94 pass, analyzer clean, `tool/verify.ps1` passed. Source commit `b54d7b9` pushed. Website product page updated in commit `1b982fd` (softwareVersion 1.20.6, Exam Path and speaking cards, honest speech-recognition limit).
  - Play release 52 (1.20.6) uploaded as a 46.4MB stripped/re-signed bundle and submitted. Play warned that sending it would restart the review in progress for 51, so 52 restarts review and includes all 51 fixes. Quick checks were running with up to 14 minutes remaining. Web auto-deploy from `b54d7b9` triggered by the Pages workflow.

## 2 January 2027, 10:00 comms check and release 1.20.7

- **Play release 52 (1.20.6) is live** in Production on 2 Jan, 178 countries. Reviews 0, promo codes Live 0/50. Release 53 (1.20.7) was uploaded and submitted for review; quick checks had up to 14 minutes remaining.
- **Gmail:** company inbox had 0 unread at the check. No real person waiting. The 09:30 bot manual-review line was SnapSquish/Silvae two-pot talk, not LinguaTomo; ignored for this chat. Bot error at 09:20 was browser bridge no output; recovered by 09:30 and later runs are clean. 50 codes left, 0 sent, 0 code requests.
- **IndieAppCircle:** new pending LinguaTomo feedback from Shahid Nazeer (warm, simple, good colours; cat logo unclear to a non-Japanese user; web app laggy in LibreWolf privacy browser and sound clunky; asked to optimize web across browsers). Approved and paid 5 credits (balance 87 to 82, 5 pending) and replied on the feedback page. 82 credits is well above the 10 credit buffer.
- **AppTesters:** PageLock Reader feedback was approved (+5 credits), account Shrimp 6 credits, 2 tests given, 0 pending reviews. LinguaTomo is unpaused: Taking tests, Visible, #2 of 9, feed page 1 top 23%, 1 approved test. No new LinguaTomo feedback.
- **Makers Wall:** 3 of 3 testers now. Tech Bite AI 101 submitted a 2-finding report: MAJOR no sound pressing the speaker in the browser inside the Claude desktop app on Windows; MINOR design feels too childish for an adult, Continue learning not easy to find and progress unclear. Unlocked report for 20 credits (balance 20 to 0), replied to both findings and asked them to try Chrome or Edge. Project still OPEN with 3 testing; Ram's finding and Tech Bite's report await acceptance (auto-accept in about 4 days). ABO Automobiles still testing.
- **Reddit:** 5 posts unchanged (r/IMadeThis has the same AnoncracyHQ and jadax thread). **Anoncracy:** 0 comments, no messages. **EOSEN:** 0 comments, 0 starts. **GitHub:** 0 open issues. **AppSwap:** queue #3 LinguaTomo and #2 Silvae still waiting, 0 feedback. **BetaLoop:** no feedback yet. **TestMyBuild:** draft still 0 credits. Community watch subs show only closed-test swaps, no helpful non-promo reply needed.
- **Fixes shipped in 1.20.7+53:**
  - SpeechService now configures the Japanese voice once, caches it, and uses a fast tap path if no voice was found yet; word intro shows a fallback note pointing to romaji and Chrome or Edge when the browser has no Japanese voice.
  - Nest ambience wrapped in RepaintBoundary and uses fewer particles on web.
  - App bar subtitle now reads Learn with Leo the cat so the cat logo is explained; Comfort mode description mentions lighter animations.
  - 94 tests pass, analyzer clean, `tool/verify.ps1` passed. Source commit `604d56a`; website softwareVersion 1.20.7 commit `7a81c79`. App bundle 46.4MB stripped/re-signed and submitted as Play release 53.

## Still pending

- Makers Wall: LinguaTomo is OPEN with 3/3 testers and 0 credits, boosted until 4 Jan 5:45 AM. Check My tests, Inbox and Reports for Ram's reply, Tech Bite AI 101 reply after trying Chrome or Edge, ABO Automobiles' report (needs 10 credit top-up or another test to unlock), and the Topmate maker's rating/reply. TestMyBuild: earn 10 credits by testing and finish the LinguaTomo draft. AppSwap LinguaTomo is live in the company account queue #3 and Silvae #2; check for reviewer feedback in the AppSwap dashboard/chats.
- AppTesters: 6 credits, LinguaTomo unpaused and live in the feed; keep balance at 5 or more and check for new feedback.
- Try TestTheBuild, TesterBuddy, TestSwap.dev and tswap.app next; work through the free launch directories and submit to `ad-o-matic/indie-app-directory`.
- Reply to comments on both Reddit posts and the Anoncracy thread; check they stay live.
- Releases 1.20.3, 1.20.4 and 1.20.6 (release 52) are live in Production. Release 53 (1.20.7) is in review. Add GitHub releases for 1.20.4 to 1.20.7 and swap the 02_words phone screenshot in Play Console (new asset dated 31 Dec is in the asset library).
- Check the Play full description change status.
- Check `tool/reddit_bot.py --status` and `marketing/reddit-bot/bot.log` daily for follow-ups and failed sends. Reply by hand to tester follow-ups and log anything they report in `C:\Users\Tushant\Documents\Astraiva\feedback-log.md`.
- Up to 50 testers can be offered lifetime codes; codes work from 31 December 2026 to 28 February 2027. Hand-outs are tracked automatically in `marketing/reddit-bot/ledger.csv` (private).
- Re-auth YouTube and upload `marketing/demo/kana_ki_16s.mp4` plus a demo Short; add links to Play, Product Hunt and the site.
- Submit 4 to 6 more free directories and log them here.
- Schedule the Product Hunt launch when the demo Short is live and a warm audience is ready.
- Start the kana trainer and guide distribution: answer 5 real beginner questions on Reddit or Quora with disclosed, genuinely useful answers; build the kanji reading quiz next.
- Claim AppAgg and AppBrain once the Play listing is indexed.
- Re-run the ASO keyword check in 2 to 4 weeks or set up AsoBeast; check that the new full description goes live; test short description and screenshots once Play experiments open.
- Make the next Kana Short clips with `tool/make_kana_short.py` and set up Postiz or Post Bridge when posting 3 clips a week.
- Check Play Console Android vitals weekly now that release 48 is live.
- After the Play full description goes live, check the public Play page reflects it.
- Add 1 to 3 on-device smoke flows with Maestro or Patrol for onboarding to lesson, Memory Garden and writing studio. Run on the API 36 emulator and CI.
- Optionally try arbigent or mobile-agent-testers for one pre-release exploratory bug hunt when API keys are available.
