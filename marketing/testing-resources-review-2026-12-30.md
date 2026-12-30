# Tester and testing resources review

**Date:** 30 December 2026
**Scope:** LinguaTomo QA, tester recruitment and automation. Checked 13 supplied links plus related topic pages.

## Short verdict

LinguaTomo already has a solid base: 81 Flutter tests, `flutter analyze` clean, release QA on Android 16 (API 36) emulator, release smoke checks and tester codes. The new links do not replace that. They point to three useful things:

1. A tester checklist and easier reporting path for real people. Added `docs/TESTER-GUIDE.md`.
2. Deterministic on-device UI tests with **Maestro** or **Patrol** when we want to guard the full onboarding to lesson flow in CI. Recommended next.
3. AI exploratory testers (**arbigent**, **mobile-agent-testers**) for a one-off bug hunt before a big release. Useful, not a release gate and needs API keys/cost.

The closed-test reciprocity groups (XDA, Fossify thread) are mainly for apps trying to meet Google Play's 12 or 20 tester closed-test requirement. LinguaTomo is already live in production, so they are a fallback for future closed feature tests, not a channel to promote a live app.

## Link by link

| Link | What it is | Fit for LinguaTomo | Use or skip |
|---|---|---|---|
| https://github.com/topics/app-testing | Topic: tapflow (self-hosted manual QA), optics-framework, cerberus-core, finalrun-agent, mobile-sim-streamer, AppSweep action. | Low to medium. Mostly heavy test platforms or device streaming. AppSweep could scan Android builds for security issues later. | Skip for now. Note AppSweep for a future Android security check. |
| https://github.com/orgs/community/discussions/212996 | GitHub Community question on best automated QA tools for mobile and Flutter. Answer recommends **Maestro** (YAML UI flows, works with Flutter, CI + MCP), **Patrol** (Flutter integration tests with native dialogs), XCUITest, Appium, noqa, testRigor. Good advice on a hybrid: deterministic tests for release gates, AI for exploratory runs. | High for planning. Maestro and Patrol fit LinguaTomo directly. | Use. Recommend Maestro or Patrol for our first end-to-end flows. Avoid paid noqa/testRigor for now. |
| https://github.com/topics/mobile-app-testing | Topic: cerberus-core, finalrun-agent, noqa, Appium sample frameworks, LambdaTest samples. | Low. Heavy platforms and old Appium samples. | Skip. |
| https://github.com/topics/assessment-platform | Topic: online exam and assessment web apps (online assessment system, LMS, quiz engines). | None. This is product category, not app testing. | Skip. |
| https://github.com/topics/android-app-test-automation | Topic with only 2 tiny repos (bug repro CNN, student Appium project). | None. | Skip. |
| https://github.com/topics/android-unit-testing | Topic: small Android unit test samples, mock camera, GitHub Action samples. | Low. LinguaTomo logic tests are Flutter/Dart, already 81 tests. | Skip. Use only if we add native Kotlin modules. |
| https://github.com/android/testing-samples | Official Android testing samples: Espresso, UiAutomator, JUnit rules, screenshot sample, etc. | Low for Flutter UI. Useful reference if we add native Android instrumentation tests for Play Billing, permissions or notifications. | Bookmark for native Android shell tests. |
| https://github.com/pierridotite/mobile-agent-testers | Open-source AI testers: Claude Code agents on 20 iOS/Android emulators in GitHub Actions, each with a persona; reports broken flows, translation, layout and accessibility issues. | Medium. Good for exploratory bug hunting on real device sizes and accessibility. Needs Claude token and GitHub Actions setup; not deterministic. | Evaluate for a one-off pre-release exploratory run, not a release gate. |
| https://xdaforums.com/t/community-platform-where-android-devs-list-their-closed-tests-and-test-each-others-apps-reciprocity-is-built-into-the-app-itself.4796874/ | XDA thread for "12 Testers GT", a reciprocity app for Google Play closed tests (join Google Group, opt in, install; add your closed test back). | Low now. LinguaTomo is already live and does not need 12 testers for production. Could be a fallback for future closed feature tests. | Don't post the live app there. Keep as fallback if a closed beta is ever needed. |
| https://github.com/android/android-test | AndroidX Test libraries and Bazel instrumentation test support (Espresso, runner, rules, orchestrator). | Low for Flutter. Reference for native Android tests. | Skip. |
| https://github.com/takahirom/arbigent | AI agent testing framework for Android, iOS and web with scenario breakdown, UI and code interface. | Medium. Could run exploratory scenarios like onboarding, lesson, writing and Snap & Grade on the emulator or web. Needs API key setup. | Evaluate alongside Maestro/Patrol. Don't use as the only QA gate. |
| https://github.com/orgs/FossifyOrg/discussions/57 | Fossify community tester thread from the Play 20-tester closed test rule. Shows testers volunteer for early access; testers get Pro/thank-you access with no review ask. | Low as a channel, useful as a sanity check: real testers help for access and early builds, not for promo spam. Old thread, mostly 2023 to 2025. | Do not post there. Our lifetime codes plus direct tester replies follow the same honest model. |
| https://github.com/topics/testers-wanted | Topic with 7 tiny repos, mostly individual closed beta asks. | None. Not a real discovery channel. | Skip. |

## What we added today

- `docs/TESTER-GUIDE.md`: a short, easy tester checklist for Android, web and grammar review, plus exact steps to report a bug or grammar fix.
- README now links to the tester guide and the existing GitHub issue templates (`bug_report.md`, `grammar_fix.md`).
- Kept the 81 Flutter tests, `flutter analyze`, `flutter test`, and manual emulator QA as the release gate.

## On-device smoke flow (done 30 Dec 2026)

Implemented with Flutter's built-in `integration_test` instead of adding Maestro or Patrol yet. `integration_test/smoke_test.dart` runs the real app on the API 36 emulator: fresh onboarding, first word lesson through all 5 words and results, Memory Garden, Writing studio and Passport. Passed locally, and `.github/workflows/android-smoke.yml` runs it in GitHub Actions on API 36. Maestro and Patrol notes below stay as options if we want native dialogs or CI without Flutter's test runner.

**Option A: Maestro (fastest to read and run)**

- Open source, YAML flows, works on Flutter apps without adding an SDK.
- Flow idea: launch app -> pick Starter (fresh install) -> open Learn -> start word lesson -> pick 2 answers -> finish or retry -> open Memory Garden -> open Write -> start tracing a kana -> open Plus page. Capture screenshots at each step.
- Run on the API 36 emulator locally and in GitHub Actions for release builds.

**Option B: Patrol (Flutter native)**

- Dart tests built on Flutter integration tests. Can tap native permission dialogs, notifications and system settings when we test Snap & Grade camera flow and Play Billing.
- Better than Maestro when the test needs to touch native Android screens. Slightly more setup.

Use one, not both, at first. Keep the 81 widget/unit tests as the fast gate and add 1 to 3 real device flows on top.

## AI exploratory testing (optional, later)

- **arbigent**: write scenarios in natural language against the Android emulator or web build. Good prompts: "As a total beginner, complete the first lesson and tell me anything confusing", "Find layout issues on a small phone", "Try Snap & Grade with a paper kana photo".
- **mobile-agent-testers**: runs multiple persona agents on GitHub Actions with different emulator sizes. Good for catching small-screen overflow and accessibility labels.
- Rule: AI runs report into the feedback log for a human to check. They never gate a release and never write public replies.
- Cost: requires Claude/LLM API keys and CI minutes. Treat as pre-release spot checks.

## Tester recruitment notes

- The XDA, Fossify and `testers-wanted` resources are mostly for closed-test exchange. They are not where learners look for a Japanese app, and reciprocity testers may install once and never use it.
- Better path for LinguaTomo: lifetime tester codes sent one per person on Reddit, Anoncracy, EOSEN and to micro creators and teachers. Real learners give useful feedback, as the N3 ように report showed.
- If a future feature needs closed testing, revisit "12 Testers GT" or a GitHub `testers-wanted` post with a proper closed track, not the live Play listing.

## Sources checked

- GitHub topics: app-testing, mobile-app-testing, assessment-platform, android-app-test-automation, android-unit-testing, testers-wanted (top repositories via GitHub search API, 30 Dec 2026).
- GitHub Community discussion 212996 (Nov 2026).
- FossifyOrg discussion 57 (Dec 2023 to Aug 2026 updates).
- XDA Forums thread 4796874 (read 30 Dec 2026; curl returned 403, read in browser).
- READMEs and repo metadata for android/testing-samples, android/android-test, pierridotite/mobile-agent-testers, takahirom/arbigent.
