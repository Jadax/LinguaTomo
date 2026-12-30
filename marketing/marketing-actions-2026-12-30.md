# Marketing and release actions log for LinguaTomo, 30 December 2026

Repo: pushed to `main` at https://github.com/Jadax/LinguaTomo in commit `0ac8c70` (app fixes, tests, docs, store and marketing assets; promo code CSVs excluded because the repo is public).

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

## Still pending

- Monitor the Play Console quick checks for release 47 and confirm the listing changes go live after review. If review rejects anything, fix and resubmit.
- Reply to comments on both Reddit posts; check they stay live after a few hours.
- Re-auth YouTube and upload the 20 second demo Short; add it to Play, Product Hunt and the site.
- Submit 4 to 6 more free directories and log them here.
- Schedule the Product Hunt launch when the demo Short is live and a warm audience is ready.
- Start the kana trainer and guide distribution: answer 5 real beginner questions on Reddit or Quora with disclosed, genuinely useful answers; build the kanji reading quiz next.
- Hand out the first promo codes to micro creators, teachers and giveaway winners inside the 31 December 2026 to 28 February 2027 window; log each one privately.
- Claim AppAgg and AppBrain once the Play listing is indexed.
- Restore the emulator display with `adb shell wm size reset` after QA.
