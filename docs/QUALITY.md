# Quality and known limitations

GitHub Actions builds Web and Android on Linux and performs an unsigned iOS
release build on macOS. Windows developers can therefore keep iPhone support in
parity even though Apple signing and device distribution require Xcode on macOS.

## Required verification

| Check | Purpose |
|---|---|
| Dependency resolution | Reproducible package graph |
| Direct dependency audit | Detect safe production-package upgrades |
| Static analysis | Type, lint and API mistakes |
| Unit and widget tests | Progression, content integrity and critical navigation |
| Web release build | Browser compiler and bundled-asset validation |
| Android release build | Gradle, Kotlin, manifest and mobile plugin validation |
| Responsive visual QA | Overflow, clipping and navigation regressions |
| Secret scan | Prevent credentials or signing material entering Git |

## Current automated tests

- Widget test: LinguaTomo opens loading screen, user picks level, enters app (7 variants).
- Grammar repository loads exactly 828 records with expected N-level counts.
- Every bundled grammar point contains at least one example.
- Both basic syllabaries contain 46 distinct characters with no fabricated pitch data.
- Missions preserve stage order, valid prerequisites and usable answer keys.
- Postcards contain complete Japanese study sets without broken characters.
- Achievement catalogue has unique IDs, progression, real rewards and trophies.
- Cultural calendar covers every month with vocabulary and a reward.
- Word bank contains ≥600 words with ≥80 per tier, ≥30 per category.
- Every vocabulary item appears exactly once in its tier lesson path.
- Learner progress and placement boundaries persist through provider restarts.
- Word growth, lesson history and FSRS ratings persist through provider restarts.
- Expired weekly challenges roll over without losing the learner's best score.
- Word progress survives a complete round trip through a cloud snapshot.
- Merging an unchanged snapshot reports no change, so sync cannot self-trigger.
- A schema-1 snapshot never erases word progress written by a newer build.
- A returning learner is never shown the level picker again after onboarding.
- Failing a lesson below the pass gate retries without crashing (see below).
- Deleting cloud data before sign-in fails safely rather than crashing.
- Every postcard-unlock threshold stays within the actual postcard bank size.
- Plus membership purchase grants access, persists across restarts, upgrades to
  lifetime and revokes when the store reports no active ownership.
- Free photo-check quota allows 3 checks per day, caps after exhaustion and
  resets at the next local day.
- Plus paywall renders store prices/trial copy and switches to member state
  after purchase; unsupported desktop/web shows a clear billing notice.

## Release verification

Version 1.20.7, build 53 (2 January 2027) responds to web performance, sound
and clarity feedback:

- SpeechService caches Japanese voice setup and uses a fast tap path if the
  browser has no voices yet; the word intro shows a clear fallback note when no
  Japanese voice is available.
- Nest ambience is wrapped in RepaintBoundary and uses lighter particle counts
  on web.
- App bar subtitle says Learn with Leo the cat so the logo is explained.
- Comfort mode description mentions lighter animations.
- 94 automated tests pass, analyzer clean, `tool/verify.ps1` passed.

Version 1.20.6, build 52 (1 January 2027) adds the guided Japan Exam Path,
speaking practice and research-based beginner updates:

- 7-checkpoint Exam Path with stored goal, kana quiz passes, speaking practice
  count, writing characters count and best Starter word check score.
- Dashboard Exam Path card, Learning Hub link and full path view with goal
  guide, official source links and simple weekly rhythm.
- Conversation practice view for listen, repeat out loud, self-check; Daily
  Conversation can also record speaking practice with one 5 XP daily bonus.
- Passport uses completed Can-Dos only for displayed study stage; placed-out
  missions do not count as evidence.
- Can-Do mission translation hidden until checked, plus Hear the phrase audio.
- Comfort mode turns off the Speed Round countdown.
- Added `docs/LEARNING_METHOD.md` with exam and learning-science sources.
- 94 automated tests pass, analyzer clean, `tool/verify.ps1` passed.

Version 1.20.5, build 51 (1 January 2027) fixes the word lesson, daily goal
and grammar search issues reported by the AppTesters.io web tester:

- Next word and See results now sit in a persistent bottom bar so short desktop
  viewports never clip the main action (`test/word_lesson_results_retry_test.dart`
  at 1280x720).
- A passed lesson with missed words offers Retry missed word(s) beside Continue,
  and the results XP line matches the XP actually awarded, including streak
  bonuses.
- The daily goal counts real XP earned today from lessons, missions, postcards
  and challenges instead of estimating 50 XP per lesson from all-time history.
- Grammar search level tabs show match counts and rows show a Match snippet
  when the query matched hidden explanation or example text.
- Fixed a short-viewport overflow in the word intro caused by intrinsic height
  measuring wrapped text at an unconstrained width.

Local analysis is clean and all 88 automated tests pass.

Version 1.20.4, build 50 (31 December 2026) moves the Continue learning card to
the top of the Nest so it is visible on the first screen without scrolling,
adds breathing room between the first-lesson tip and Got it, and gives the big
speaker circle a short press bounce. A widget test pins the first-screen
Continue button (`test/dashboard_primary_action_test.dart`). Local analysis is
clean and all 83 automated tests pass.

Version 1.20.3, build 49 (31 December 2026) removed emoji glyphs from the
presentation layer in favour of Material icons and added an automated guard
(`test/emoji_policy_test.dart`). Local analysis was clean, all 82 automated
tests passed, and the Android 16 (API 36) integration smoke test passed.

Version 1.20.2, build 48 passed local analysis and all 81 automated tests. The
grammar corpus audit and regression guards added in that release:

- No duplicate lesson titles inside any JLPT level (the N3 ～ように triple is now
  labelled so that / in order to, like / as, and in a way that).
- All 828 example sentences are unique across the five levels.
- No formation table or example uses the nonstandard endings that were in the
  imported corpus (`な-Adjective + だように`, `な-Adjective + に` before ように,
  `だおかげで`, `だかわりに`, `だかなあ`, `だかもしれない`, `だらしい`,
  `だわけではない`, `だわりには`, `だに決まっている`, `だとおり`, `だからには`,
  `だ ばかり`, `だにしても`, `だといったらない`).
- Local corrections are recorded in `THIRD_PARTY_CONTENT.md` (CC BY-SA 3.0).

Version 1.20.1, build 47 passed local analysis, all 77 automated tests, a Web
release build, an Android APK release build and an Android App Bundle release
build. Hardening fixes (see `test/hardening_test.dart`):

- **Memory Garden layout crash** — `ReviewView` used `Expanded` inside
  `ResponsiveContent` without `fillHeight: true`, so opening the Memory Garden
  threw `RenderFlex children have non-zero flex but incoming height
  constraints are unbounded`. Fixed; `hardening_test.dart` opens the Memory
  Garden from the dashboard and asserts the kanji review card renders.
- **Retry dropped first-pass words** — passing a retry after failing below the
  pass gate replaced the lesson's word list with the missed subset; words
  answered correctly before the retry were not marked learned, not counted in
  the score, and earned no XP. The lesson now remembers every original word
  and the words mastered in earlier attempts, shows whole-lesson totals on
  the results screen, and credits all of them in `completeLesson`.
- **Continue button skipped kanji reviews** — the dashboard card counted
  `kanjiGardenProvider.dueCount` but `_continue` checked only words and
  grammar, so a kanji-only review day opened a new word lesson instead of the
  Memory Garden. Now uses the same three sources.
- **Stale kanji symbol resilience** — `ReviewView` ignores stored kanji
  symbols that are no longer in the bundled library instead of throwing from
  `firstWhere`.
- **Cloud state cleanup** — `SyncNotifier.forgetCloudState()` clears the
  queued snapshot and last-sync timestamp on sign-out and after deleting cloud
  data, so a later account on the device cannot inherit or upload it.
- **Plus paywall disclosure** — Privacy Policy and Terms of Use links added to
  the paywall alongside the renewal/trial/lifetime fine print.

Version 1.20.0, build 46 passed local analysis, all 73 automated tests, a Web
release build, an Android APK release build and an Android App Bundle release
build. It introduces optional **LinguaTomo Plus** monetisation using Google
Play Billing Library 9 (`in_app_purchase` 3.3.2 /
`in_app_purchase_android` 0.5.5, satisfying the August 2026 Billing Library 8+
requirement):

- **No selling out**: no ads, no analytics/tracking SDKs, no data selling, no
  dark patterns. The full core course stays free; Plus adds unlimited Snap &
  Grade photo checks (free: 3/day), cloud backup & sync, and a Passport
  supporter badge. See [Monetisation](docs/MONETIZATION.md).
- Products declared in `lib/config/monetization_config.dart`:
  subscription `linguatomo_plus` (base plans `monthly`, `yearly`, yearly offer
  `free-trial`) and one-time `linguatomo_plus_lifetime`.
- Entitlement is cached in Hive for offline use and reconciled against
  `queryPastPurchases` on launch; store prices, local currency and trial
  wording come from Google Play, never hardcoded UI prices.
- Web/desktop keeps all learning free and shows a clear note that billing is
  handled in the Android/iOS apps.

Version 1.19.2, build 45 passed local analysis, all 67 automated tests, a Web
release build, an Android APK release build and an Android App Bundle release
build. It fixes the Play Store rejection of 21 August 2026 ("Misleading Claims
policy: app store listing mismatch"):

- **The Android launcher icon was still Flutter's default blue logo**, while
  the Play Store listing, web manifest and in-app branding all show Leo. The
  rejection cited the app icon and launcher icon specifically. All Android
  mipmap densities plus an adaptive-icon foreground, every iOS AppIcon size
  and the web/PWA icons are now generated from the single Leo master
  `assets/branding/leo-face-icon-512.png` via `tool/generate_icons.py`, so the
  installed launcher icon matches the store listing. The store listing text
  was also tightened to match the app exactly: vocabulary count (1,575 words,
  not "1,800+"), device Japanese text-to-speech rather than "native audio
  playback", and photo grading qualified as Android/iOS OCR.
- **Returning learners were stranded on the loading splash.** When the splash
  finished, `LeoLoadingScreen.didUpdateWidget` called `onFinished` synchronously
  during the build phase; the parent's `setState` to leave the splash threw
  "setState() or markNeedsBuild() called during build" and the app stayed on
  "Welcome back! Leo is fetching your lessons…" forever. The transition now
  runs in a post-frame callback and `test/returning_learner_test.dart`
  reproduces the parent `setState` so a regression fails immediately.
- **Release-build OCR was silently broken by R8.** Firebase's bundled consumer
  rule keeps ML Kit `ComponentRegistrar` classes but not their no-arg
  constructors, which R8 full mode stripped (`NoSuchMethodException:
  TextRegistrar.<init>` in logcat), leaving TextRecognition uninitialised in
  release builds while debug worked. `proguard-rules.pro` now keeps those
  constructors (`-keep class * implements
  com.google.firebase.components.ComponentRegistrar { <init>(); }`).
- **Invisible text on Android.** `AppTheme.lightFor` overrode six text-theme
  slots with colour-less `TextStyle`s *after* calling `.apply(bodyColor: ...)`,
  so on Android/Skia those styles fell back to the engine's white default and
  vanished on the cream background (Web's CanvasKit happened to fall back to
  black, hiding the bug there). The overrides now happen before the colour is
  applied and `test/theme_test.dart` asserts every slot resolves to charcoal.
- **Stale word totals in the learning hub and journey view.** Both screens
  still divided progress by hardcoded 400/500 totals from an older word bank;
  they now derive the denominator from `wordBank.length` and clamp the
  progress bar. The README/architecture vocabulary figure was corrected from
  "~1,780" to the actual 1,575.
- **Android release builds on cross-drive Windows setups.** Kotlin's
  relocatable incremental cache fails when the pub cache (C:) and project (D:)
  are on different drives. `android/gradle.properties` now sets
  `kotlin.incremental=false` so release APK/AAB builds succeed reliably there.

Version 1.19.1, build 44 passed local analysis, all 33 automated tests, a Web
release build, an Android APK release build and an Android App Bundle release
build (the format Play actually requires — see [Deployment](docs/DEPLOYMENT.md)
for the full submission checklist). Store publication additionally requires
the private Android upload key.

This release closes a pre-launch Play Store readiness pass and alpha
playtest, and fixes two defects that would have shown up on a learner's very
first real session:

- **Every lesson retry was crashing.** `_words` in `WordLessonView` was
  declared `late final`, and `_retryFailed` reassigned it when a learner
  scored below the pass gate — a `late final` field throws
  `LateInitializationError` on a second assignment. This fires on any lesson
  a learner doesn't pass outright on the first try, which is routine, not an
  edge case. Fixed by dropping `final`; `test/word_lesson_retry_test.dart`
  drives a full fail-then-retry cycle end to end so a regression trips
  immediately. The pass gate was also hardcoded to "3 correct", which is
  impossible to reach on the review deck's occasional 1- or 2-word lessons;
  it now scales to `min(3, wordCount)`, and `_retryFailed` no longer clears
  `_words` to empty when every wrong answer has already been corrected.
- **A returning learner was asked to pick a level on every single launch.**
  The loading screen always showed its tier picker and would not proceed
  without a tap, regardless of whether onboarding had already finished.
  `LeoLoadingScreen` now takes a `needsLevelChoice` flag driven by
  `learnerProfileProvider.onboardingComplete`; a returning learner sees the
  splash and lands on their dashboard with no picker at all.
  `test/returning_learner_test.dart` covers both paths.
- **`Spacer`/`Expanded` inside `ResponsiveContent` throws in Flutter**, since
  `ResponsiveContent` wraps content in `SingleChildScrollView`, which gives
  an unbounded main axis — invalid input to a flex layout. This affected the
  entire lesson flow (`_buildIntro`, `_buildIntroduce`, `_buildQuiz`,
  `_buildReverseQuiz`, `_buildResults`) plus the Can-Do practice, weekly
  challenge and immersive reader screens: 8 call sites across 4 files.
  `ResponsiveContent` gained an opt-in `fillHeight` parameter
  (`LayoutBuilder` + `ConstrainedBox(minHeight)` + `IntrinsicHeight`) that
  reintroduces a bounded axis without losing the ability to scroll past it
  on short viewports; the 8 affected call sites now pass it. Every other
  `ResponsiveContent` usage is untouched, so this carries no regression risk
  for the ~25 screens that don't use flex spacers.
- **Living Postcards crashed for any learner who reached 50 words.**
  `WordProgress.availablePostcardCount` scales up to 30 as `wordsLearned`
  grows, but the postcard bank in `curriculum_data.dart` only has 12 entries
  — the schedule was written for a larger planned collection than exists
  today. `PostcardsView` indexes `postcards[i]` for `i` up to that count with
  no bound check, so `RangeError` on open, not on some obscure edge case but
  on the natural path of a moderately engaged learner. `availablePostcardCount`
  now clamps to `postcards.length`; `curriculum_integrity_test.dart` checks
  every unlock threshold against the actual bank size.
- **Text-to-speech could throw unhandled.** `SpeechService.speakJapanese`
  called `stop()`/`awaitSpeakCompletion()`/`speak()` with no guard; a device
  with no TTS engine, a mid-load browser, or parental TTS restrictions on a
  child's device would raise an uncaught exception on every word instead of
  failing quietly the way the file's own voice-configuration helper already
  did. Now wrapped consistently — a silent word never blocks a lesson that
  already shows it on screen.

Play Store readiness, beyond the fixes above:

- Added an in-app account-deletion path (**Account & Sync → Delete my cloud
  data**) and a hosted privacy policy, maintained in the Astraiva website
  repo and published at `https://astraiva.app/privacy/linguatomo.html`, both
  required for a listing that offers account creation. A new `profiles` delete RLS policy
  in `supabase/linguatomo.sql` lets a learner remove their own row; full
  identity (email) deletion still requires emailing support, disclosed in
  both places, since that needs the service-role key the client must never
  hold.
- Confirmed the app's Play-relevant footprint is already minimal: no ads, no
  analytics/tracking SDKs, no live user-generated-content surface (the
  community/friendship tables in the SQL schema have no client UI), and only
  two declared permissions. `compileSdk`/`targetSdk` 36 and AGP 9.0.1 already
  satisfy the current target-API and 16 KB native-page-size requirements.
- See [Deployment](docs/DEPLOYMENT.md) for the full submission checklist,
  including why this app should declare a general/all-ages content rating
  without enrolling in the Designed for Families program.

This release makes the learner path more direct and coherent:

- The loading-screen level picker now uses the same provider-backed onboarding
  path as the welcome journey, so choosing a level enters the dashboard rather
  than returning a learner to a second picker.
- A level selected while the loading artwork is still preparing is queued and
  enters the dashboard as soon as preparation completes.

- The weekly challenge card opens a playable challenge rather than a static
  summary, and a completed challenge retains its best score.
- Vocabulary alternatives now come first from the word's lesson theme and
  difficulty tier; the review route practises words the learner has actually
  encountered. The word garden explains its four visible growth stages, while
  Can-Do phrase and grammar review is labelled separately.
- Handwriting accepts touch pointer input, offers zoom controls, and repeats
  each character with a full guide, a faint guide and then no guide to build
  motor memory. Level selection now continues immediately.
- Japanese web speech pre-warms the available voice and avoids Web completion
  handling that can stall Chrome. This requires manual Chrome/Edge audio
  verification before claiming browser-wide audio support; Internet Explorer
  is not a supported browser.

The preceding release closed an audit of security, efficiency and duplication:

- The cloud snapshot now carries word progress, per-word growth counts, lesson
  history and word activity dates. Schema 1 omitted all of these, so a learner
  who reinstalled lost their vocabulary history despite being signed in.
- Progress state classes gained value equality. Without it every cloud merge
  looked like fresh local work and re-armed the sync debounce, so a signed-in
  device downloaded and uploaded its snapshot every few seconds indefinitely.
- The Supabase snapshot column is capped at 256 KB and a profile trigger keeps
  leaderboard XP monotonic and rate-limited, since the publishable key is
  public and the client can otherwise assert any figure.
- Word bank tier and category lookups are bucketed once at load instead of
  rescanning ~1,800 words inside build methods.
- Bundled artwork moved to sized WebP: web assets fell from 25 MB to 4.1 MB.
- Five unreferenced source files (846 lines) and two orphaned images were
  removed, and the duplicated Hive accessor, date key and streak calculation
  were consolidated.

Android release builds now run R8. **This has been verified to build and to
produce a mapping file, but not yet verified on a device.** Before publishing,
install the release APK and exercise ML Kit OCR, text-to-speech, the image
picker and Supabase sign-in, since those paths depend on reflection that
shrinking can affect. Retain `build/app/outputs/mapping/release/mapping.txt`
for every published build or crash reports will be unreadable.

The next stability work should cover sync conflict recovery on genuinely
divergent devices, magic-link delivery on both supported targets, and OCR
service fallbacks.

## Known platform limitations

- `flutter_tts` currently produces Flutter’s WebAssembly dry-run warning. The
  standard JavaScript Web release builds and runs.
- Some mobile plugins still apply the Kotlin Gradle Plugin and emit Flutter’s
  future Built-in Kotlin migration warning.
- A production Android store artefact requires Astraiva’s private signing key.
- iOS release compilation is verified by the macOS GitHub Actions runner; signing and device distribution still require Apple credentials.
- Device text-to-speech quality depends on installed voices and is not a
  substitute for licensed native-speaker recordings.
- Web handwriting photo OCR is not provided by the mobile ML Kit adapter.

## Failure triage

1. Reproduce with the smallest relevant test or command.
2. Read only the owning module and its provider or service boundary.
3. Confirm whether the failure is local, platform-specific or optional-cloud.
4. Fix the cause without changing unrelated learner data.
5. Add a regression test where practical.
6. Run analysis and the affected target build before the complete quality gate.

For asset failures, run the grammar repository test before opening JSON files.
For state failures, inspect the Hive key and notifier before changing views.
For cloud failures, confirm core offline learning still starts and functions.
