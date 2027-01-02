# LinguaTomo

> Learn Japanese with Leo. Warm, free at heart, and built to work.

LinguaTomo is a local-first Japanese learning application for Web, Android and
iOS. It combines structured Can-Do progression, grammar explanations,
handwriting practice, spaced repetition and gentle cultural exploration in one
calm, modern interface.

Created by **Tushant Sharma**. An **Astraiva** product.

## Try LinguaTomo

- **Google Play:** https://play.google.com/store/apps/details?id=com.astraiva.linguatomo
- **Web app:** https://jadax.github.io/LinguaTomo-Web/
- **Product page:** https://astraiva.app/apps/linguatomo.html
- **Free kana trainer:** https://astraiva.app/tools/hiragana-katakana-trainer.html
- **Privacy policy:** https://astraiva.app/privacy/linguatomo.html

The core course is free forever, with no ads and no tracking SDKs. Optional
LinguaTomo Plus adds unlimited Snap & Grade photo checks, cloud backup and
sync, and a supporter badge.

<p>
  <img src="store/marketing/01_home.png" width="240" alt="LinguaTomo home screen with Leo the cat">
  <img src="store/marketing/02_words.png" width="240" alt="LinguaTomo word lesson">
  <img src="store/marketing/03_writing.png" width="240" alt="LinguaTomo writing studio">
</p>

Found a grammar typo or a bug? Open an issue at
https://github.com/Jadax/LinguaTomo/issues and tell us the lesson title or what
happened. Testers are welcome to ask for a free Plus code from the links on the
product page. New testers can follow the 10 minute checklist in
[docs/TESTER-GUIDE.md](docs/TESTER-GUIDE.md).

For contributors, the on-device smoke test covers onboarding, the first word
lesson, Memory Garden, writing studio and Passport:

```powershell
adb shell pm clear com.astraiva.linguatomo
flutter test integration_test/smoke_test.dart -d emulator-5554
```

The same flow runs in GitHub Actions on API 36 through
`.github/workflows/android-smoke.yml` (manual run or on pull requests).

## Product principles

- Core learning free forever, without advertising or tracking
- Optional LinguaTomo Plus membership for thoughtful extras (never blocks the course)
- Useful Japanese before novelty sentences
- Clear explanations before assessment
- Encouragement without punishment or expiring progress
- Beginner-friendly without becoming beginner-only
- Accessible layouts for children, adults and older learners
- Traceable learning sources and honest proficiency claims
- Offline-first learning with optional cloud synchronisation

Leo, a Norwegian Forest Cat, is the companion throughout the experience.

## Current release

**Version 1.20.7, build 53**

| Area | Available now |
|---|---|
| Exam path | 7-checkpoint Japan Exam Path from zero: hiragana, katakana, first 20 words, 5 grammar ideas, speaking, writing and a 10-word check. Goal options for JLPT N5, JLPT N4 and JFT-Basic with honest exam and work notes |
| Speaking | Listen-and-repeat conversation practice with self-check and a small daily XP bonus; JLPT speaking limits are explained in the app |
| Vocabulary | 1,575 words across Starter to Expert, 8 themed categories per tier, 10+ CEFR/JLPT data files |
| Progression | 5 difficulty tiers, XP levels with titles (Explorer → Grand Master), streaks, evidence-only Passport stage |
| Word growth | 4-stage growth system: Seed → Sprout → Bud → Bloom (tracked per word) |
| Leo mood | Personality system: excited, proud, sleepy, curious, encouraging, playful, cozy |
| Seasonal | Monthly season progress with active festival chips and badge target |
| Weekly challenge | Playable rotating weekly quizzes with streak tracking and best scores |
| Quiz | Listen-first mode with audio auto-play, 3/5 gate, wrong-word retry |
| Dashboard | Continue Learning card, Daily Conversation with audio, level picker |
| Learning hub | CEFR/JLPT guide, achievement tracker (85 achievements), grammar explorer |
| Characters | Hiragana, katakana and introductory kanji studio with KanjiVG diagrams |
| Writing | Kana and introductory kanji targets, touch canvas, zoom and graduated trace-to-memory practice |
| Culture | Living Postcards, seasonal story side quests, Japanese festival calendar |
| Nest | CustomPainter scene with Leo, trophy shelf, nest item placement |
| Motivation | Achievement banner, streaks, postcard collection |
| Accessibility | Visual Explorer, Standard and Comfort experiences |
| Cloud | Optional Supabase PKCE account and progress synchronisation (included with Plus) |
| Plus | Optional Google Play membership: yearly (7-day free trial) / monthly / lifetime — unlimited Snap & Grade photo checks (free: 3/day), cloud backup & sync, Passport supporter badge |

The application does not yet contain native-speaker recordings, complete
systematic kanji coverage, graded readers, speech recognition or full mock
examinations. Achievement sound effects need `.mp3` assets. These are tracked
in [the roadmap](docs/ROADMAP.md). The learning method and exam pathway
research behind the beginner route is summarised in
[Learning method](docs/LEARNING_METHOD.md).

## Monetisation and sustainability

LinguaTomo earns income without selling out: **no ads, no tracking SDKs, no
data selling, no locked core lessons**. The optional **LinguaTomo Plus**
membership (Google Play Billing 9 via `in_app_purchase`) funds development
through yearly/monthly subscriptions and a one-time lifetime purchase. See
[Monetisation](docs/MONETIZATION.md) for the research, guardrails, product IDs
and Play Console setup.

## Learning model

LinguaTomo keeps three kinds of progress separate:

1. **Functional Can-Dos** describe what the learner can accomplish in a real
   situation.
2. **Knowledge coverage** organises grammar and exam preparation using JLPT
   reference levels.
3. **Skill evidence** tracks listening, speaking, reading, writing,
   interaction and culture independently.

JLPT, CEFR and ILR measure different things. Labels shown in the application
are learning references, not official score conversions or certificates.

See [Curriculum and pedagogy](docs/CURRICULUM.md) for the progression model and
quality gates.

## Technology

| Layer | Choice |
|---|---|
| Client | Flutter 3.44.7 and Dart 3.12.2 |
| State | Riverpod NotifierProvider architecture |
| Local data | Hive, using IndexedDB on Web and app storage on mobile |
| Review scheduling | FSRS with 90% desired retention |
| OCR | Google ML Kit Japanese text recognition on Android and iOS |
| Speech | Device Japanese text-to-speech, with a warm voice preference |
| Optional backend | Supabase Auth, PostgreSQL, Storage and Realtime |
| Billing | Google Play Billing Library 9 via `in_app_purchase` (no ads/tracking SDKs) |

Direct production dependencies are audited during every release. Patch updates
are applied after analysis, tests and target builds confirm compatibility.

## Repository map

```text
assets/
  branding/                 Leo application artwork
  content/grammar/          Attributed N5 to N1 grammar corpus
docs/                       Small, task-focused project documentation
lib/
  config/                   Public build-time configuration
  data/                     Immutable curriculum and content repositories
  models/                   Domain models only
  providers/                Riverpod state and persistence boundaries
  services/                 OCR, speech and optional cloud integrations
  theme/                    Design system and responsive helpers
  views/                    Screens and feature flows
  widgets/                  Reusable presentation components
supabase/linguatomo.sql      The only canonical Supabase SQL file
test/                       Widget and content-integrity tests
tool/verify.ps1             Repeatable local quality gate
```

For a deeper dependency map, read [Architecture](docs/ARCHITECTURE.md).

## Quick start

Prerequisites:

- Flutter stable 3.44.7 or newer compatible stable release
- Dart 3.12.2 or newer within the Flutter SDK
- Chrome or Edge for Web development
- Android Studio and Android SDK for Android builds
- macOS with Xcode and CocoaPods for iOS builds

```sh
flutter pub get
flutter run -d chrome
```

Android:

```sh
flutter run -d android
```

Run the complete local quality gate on Windows:

```powershell
./tool/verify.ps1
```

Use `./tool/verify.ps1 -SkipAndroid` when Android tooling is unavailable.

## Optional Supabase configuration

Core learning works without an account or network connection. Cloud features
require the public project URL and a public publishable key:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=PUBLIC_PUBLISHABLE_KEY
```

Apply or reapply [supabase/linguatomo.sql](supabase/linguatomo.sql) in the
Supabase SQL editor. The canonical file is repeatable for fresh and existing
LinguaTomo projects. Do not create additional SQL migration files. Update this
one file and its schema-version comment with every release.

Never compile, commit or expose a Supabase `service_role` key. If one is
disclosed, rotate it immediately.

## Production builds

```sh
flutter build web --release
flutter build apk --release
```

An unsigned local Android release falls back to the debug key so developers can
verify the artefact. Play Store distribution requires `android/key.properties`
and a private keystore outside Git. See [Development and release](docs/DEVELOPMENT.md).

iOS builds and signing must be completed on macOS:

```sh
flutter build ios --release
```

## Stability policy

Every release must pass:

1. `flutter pub get`
2. `flutter pub outdated --no-dev-dependencies`
3. `flutter analyze`
4. `flutter test`
5. `flutter build web --release`
6. `flutter build apk --release`, when Android tooling is available
7. secret scan and clean Git worktree check
8. responsive visual QA for mobile and desktop when UI changes

Build warnings and platform limitations are recorded in
[Quality and known limitations](docs/QUALITY.md). “No known test failure” must
never be described as proof that software has no possible defects.

## Documentation router

Read only the document needed for the task:

| Task | Document |
|---|---|
| Understand modules and data flow | [Architecture](docs/ARCHITECTURE.md) |
| Change lessons, stages or assessments | [Curriculum](docs/CURRICULUM.md) |
| Import or attribute learning material | [Content and sources](docs/CONTENT.md) |
| Build, configure or release | [Development](docs/DEVELOPMENT.md) |
| Host the website and connect a domain | [Deployment](docs/DEPLOYMENT.md) |
| Diagnose failures and warnings | [Quality](docs/QUALITY.md) |
| Select the next feature | [Roadmap](docs/ROADMAP.md) |
| Monetisation, pricing and Plus | [Monetisation](docs/MONETIZATION.md) |
| Work with an LLM agent | [AGENTS.md](AGENTS.md) |

This segmentation is intentional. Large content JSON files should not be loaded
when fixing unrelated UI, state or build issues.

## Content and licences

The bundled Hanabira grammar corpus is CC BY-SA 3.0 and remains attributed in
the application. Exact source revisions and exclusions are recorded in
[THIRD_PARTY_CONTENT.md](THIRD_PARTY_CONTENT.md).

The LinguaTomo repository does not currently declare a general project licence.
Do not assume that public visibility grants reuse rights. Third-party content
continues to use its own stated licence.

## Contributing safely

- Keep user-facing English in British English.
- Keep Leo’s feedback warm, brief and non-punitive.
- Do not add timers to Comfort mode.
- Do not call community JLPT lists official.
- Do not copy external content until its licence and provenance are documented.
- Keep the client free of server secrets.
- Preserve local learning when optional services fail.
- Add or update tests with behavioural changes.

See [docs/README.md](docs/README.md) for the complete documentation index.
