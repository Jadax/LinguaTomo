# Feature roadmap

Stability and pedagogical correctness outrank feature count. A feature is not
complete until its content rights, accessibility, persistence and tests are
defined.

## Current version: 1.20.7 (build 53)

## 1.20.7: lighter web animations and faster speech setup (completed)

- Cached the Japanese TTS voice setup after first success instead of calling
  getVoices and setLanguage before every utterance, which made repeated speech
  slow and clunky on slower browsers. Warm-up still polls for late voices; a
  tap uses the fast path when no voice was found yet.
- Added a visible note in the word intro when no browser voice is available,
  pointing to romaji and Chrome or Edge instead of leaving silence unexplained.
- Nest ambience now uses RepaintBoundary and fewer particles on web for smoother
  CanvasKit rendering on privacy browsers and low-power laptops.
- App bar subtitle now reads Learn with Leo the cat so the cat logo has clear
  meaning. Comfort mode copy mentions lighter animations.
- Reported by Shahid Nazeer (IndieAppCircle) and Tech Bite AI 101 (Makers Wall).

## 1.20.6: guided Japan Exam Path, speaking and evidence fixes (completed)

- Added the 7-checkpoint Japan Exam Path from zero with goal choices for JLPT
  N5, JLPT N4 and JFT-Basic, official exam links and honest work-in-Japan
  notes. The dashboard shows the next checkpoint and the Learning Hub links to
  the full path.
- Added listen-and-repeat speaking practice with a self-check and one small
  daily XP bonus, available from the Exam Path and the Daily Conversation card.
- Kana quiz passes now save locally and count towards the Exam Path; a first
  8/10 pass awards 10 XP. The Starter word check saves the best score out of 10.
- Passport now uses only completed Can-Dos as evidence. Placed-out missions
  still unlock matching content but no longer lift the displayed study stage.
- Can-Do missions hide the translation until the learner answers and add a
  Hear the phrase button, so the meaning check no longer gives itself away.
- Comfort mode removes the Speed Round countdown in the Weekly Challenge.
- Added the research summary in `docs/LEARNING_METHOD.md` and tests for the
  exam path, speaking practice, kana callback, Can-Do answer hiding and Comfort
  mode timer.

## 1.20.5: lesson retry, real daily goal and grammar search clarity (completed)

- Added a persistent bottom action bar for Next word and See results so the
  button is never clipped on short desktop or landscape viewports.
- Added Retry missed word(s) to passed results with missed answers, and aligned
  the results XP breakdown with the XP actually awarded, including streak
  bonuses.
- Daily goal now tracks real XP earned today across lessons, missions,
  postcards and weekly challenges, resetting on a new local day.
- Grammar search level tabs show per-level match counts when filtering, and
  matched rows show a snippet when the query only matched hidden text.
- Added widget and unit tests for lesson retry and 1280x720 layout, the daily
  goal, and grammar search counts and snippets (88 tests total).
- Reported by Châu Công Phan (chaucong0) via AppTesters.io feedback #45.

## 1.20.4: first-screen Continue and audio feedback (completed)

- Moved Continue learning directly under the daily goal so the main action is
  visible without scrolling past the Nest artwork (tester feedback from
  QuietCabinStudio on IndieAppCircle).
- Added a press bounce to the big speaker circle on the word intro and quiz.
- Added breathing room between the first-lesson tip and the Got it button.
- Added a 390x844 widget test that keeps Continue learning on the first screen.

## 1.20.3: consistent icon language (completed)

- Removed emoji glyphs from every app screen, card, reward, postcard, story,
  category, conversation and Passport share text. Material icons now carry the
  same meanings with one consistent look.
- Word lesson intro and quiz use category icons and a speaker icon. Listening
  quizzes hide the category icon until the learner answers, so the audio is
  still the only clue.
- Added `test/emoji_policy_test.dart` so emoji cannot return to `lib/views` or
  `lib/widgets` unnoticed.
- Refreshed the word quiz Play screenshot (`store/marketing/02_words.png`) to
  match the new screens.

## 1.20.2: grammar corpus corrections (completed)

- **Duplicate N3 ～ように lessons.** The imported Hanabira corpus had three
  entries with the same title (lines 3111, 3139 and 3167 of `grammar_N3.json`).
  They are now three clearly labelled lessons: so that / in order to, like / as,
  and in a way that. Each has its own explanation, accurate formation table and
  non-repeating examples.
- **Nonstandard な-adjective and noun endings.** The middle ～ように entry listed
  `な-Adjective + だように` and the other two listed `な-Adjective + に`; all
  three were wrong. A full audit of the 828-entry corpus found the same class
  of error in おかげで, かわりに, かなあ, かもしれない, らしい, わけではない,
  わりには, とおり, からには, に決まっている, にすぎない, といったらない and
  related entries. Formation tables and the matching example sentences are
  corrected.
- **Duplicate example sentences.** Repeated examples within and across levels
  were replaced with fresh ones (now 828 unique example sentences).
- **Regression guards.** `test/grammar_repository_test.dart` now fails if a
  level has duplicate lesson titles, if any example sentence repeats, or if any
  of the known bad endings return. Local corrections are recorded in
  `THIRD_PARTY_CONTENT.md` under the same CC BY-SA 3.0 terms.

## 1.20.1: hardening and Memory Garden fix (completed)

- **Memory Garden opened to a layout error.** `ReviewView` used `Expanded`
  inside `ResponsiveContent` without `fillHeight: true`, throwing
  "RenderFlex children have non-zero flex but incoming height constraints are
  unbounded" for every learner who opened the Memory Garden. Fixed and pinned
  by `test/hardening_test.dart`.
- **Lesson retries dropped first-pass progress.** Passing a retry replaced the
  lesson word list with the missed subset, so words answered correctly before
  the retry were never marked learned, counted in the score or credited for
  XP. Totals now cover the whole lesson across attempts.
- **Dashboard Continue ignored kanji reviews.** The card counted due kanji
  reviews but the button checked only words and grammar, sending a
  kanji-only review day to a new word lesson instead of the Memory Garden.
- **ReviewView kanji lookup hardened** against a stored symbol missing from
  the bundled library.
- **Sign-out / delete cloud data** now clears the queued snapshot and last-sync
  timestamp so a later account cannot inherit or upload it.
- **Plus paywall** links Privacy Policy and Terms of Use and spells out the
  free-course promise alongside renewal terms.

## 1.20: sustainable income without selling out (completed)

- **LinguaTomo Plus membership** via Google Play Billing 9
  (`in_app_purchase`): yearly with 7-day free trial, monthly, and one-time
  lifetime unlock. See [MONETIZATION.md](MONETIZATION.md).
- **Free plan**: 3 Snap & Grade photo checks per day; all core learning
  unlimited and free; cloud backup/sync included with Plus.
- **Guardrails**: no ads, no analytics/tracking SDKs, no data selling, no dark
  patterns, no locked core lessons, honest store listing wording.
- **Ethics + ROI**: soft freemium matches education benchmarks (trials raise
  education LTV ~50%; annual is the primary revenue driver; lifetime captures
  subscription-averse learners).

## 1.19: delight and guided onboarding

1. **Original feedback sounds** (v1.19)
   - Synthesised, licensing-safe WAV chimes for correct, wrong, tap, open,
     achievement and lesson-complete (see `tool/generate_sfx.py`)
   - Wired into the lesson loop, achievement banner and completion
   - Persistent, privacy-friendly mute toggle on the Account page
   - This fixes the previously silent feedback gap (`assets/sounds/` was empty)
2. **Duolingo-style guided Continue** (v1.19)
   - Dashboard primary card now shows a progress ring and one obvious next
     action: due reviews (SRS-first) or the next lesson — no forced choice
   - Secondary "pick a theme" remains for power users
3. **Listen-first introduce** (v1.19)
   - Each new word auto-plays its pronunciation when introduced, so young and
     pre-reading learners hear it without hunting for the speaker
4. **Android release verification** (v1.19)
   - Confirmed debug + release APK and release AAB build cleanly with R8,
     tree-shaken icons, ML Kit OCR and TTS — Play-Store ready


## Product teaching model

LinguaTomo is the in-app instructor from beginner through advanced study. There
will be no instructor marketplace, booked tutoring or implied access to native
speakers. The course should stand alone for committed self-study and also fit
alongside lessons delivered by a learner's own external teacher.

---

## P0: launch-critical depth

### Completed

1. **Complete kana course**
   - 46 basic hiragana and 46 basic katakana with recognition and recall tasks
   - Writing canvas with stroke-order guidance
   - Undo for accidental answers
2. **Vocabulary foundation**
   - ~1,780 words across 10+ CEFR-aligned data files
   - Starter through Expert tiers with frequency-based ordering
   - FSRS spaced repetition with context sentences
   - Per-category theme lessons, one per `WordCategory`, filtered by tier
   - Listen-first quiz mode with audio auto-play
   - Quiz gate: 3/5 to pass; wrong words auto-retry; always pass on retry
3. **Dashboard and progression**
   - Cozy pixel-art loading scene with Leo the cat
   - Continue Learning card opens bottom-sheet theme picker
   - Daily Conversation card with audio playback (tappable dialog)
   - Level picker (tier radio list)
   - CEFR/JLPT guide accessible from learning hub
   - XP levels with titles (Explorer → Grand Master)
   - Streak tracking and stat pills
4. **Nest and rewards**
   - CustomPainter Nest scene with Leo sprite poses
   - Trophy shelf and achievement banner on lesson completion
   - Achievement tracker with 85 achievements, progress bars, secret hiding
   - Nest item placement and collection
5. **Platform**
   - Responsive: portrait-first mobile, centred 600 px on wide screens
   - British English throughout
   - Web build via GitHub Pages (`Jadax/LinguaTomo-Web`)
   - Hive local persistence; optional Supabase cloud sync
   - Version visible in-app and in commit messages

### Completed in 1.16-1.17

1. **Leo personality mood system**
   - Leo reacts to learning behaviour: excited (3+ day streak), proud (milestones),
     sleepy (2+ day gap), curious (due reviews), encouraging (low scores),
     playful (random), cozy (default)
   - Mood greeting card on dashboard with pose and message

2. **Word growth progression**
   - Words grow through 4 stages: Seed (0 correct) → Sprout (1-2) → Bud (3-4) → Bloom (5+)
   - Word Garden summary card shows counts per growth stage
   - Growth tracked per word via `wordCorrectCounts` in Hive

3. **Seasonal learning cycles**
   - Monthly seasonal progress card (Winter/Spring/Summer/Autumn)
   - 20 active days target per month for season badge
   - Active festival chips from `festival_calendar_data.dart`

4. **Weekly challenge rhythm**
   - Rotating weekly challenges: Vocabulary Sprint, Speed Round, Memory Test, Culture Quiz
   - 7-day cycle with days remaining countdown
   - Streak tracking (consecutive weeks with 70%+ score)
   - Best score persistence

5. **Stability fixes**
   - Hive initialization error handling (memory-only fallback on failure)
   - SpeechService singleton (prevents multiple TTS native bindings)

6. **Context-first learning (v1.16)**
   - 160 example sentences for starter and elementary words
   - Words taught in context before drilling: sentence → word → meaning
   - Context sentence shown during introduce and quiz phases
   - XP streak bonus (consecutive-day word learning)
   - Perfect lesson bonus (+15 XP)

7. **Immersive reader (v1.16)**
   - Paste or type Japanese text for interactive reading
   - 6 sample texts at starter through intermediate levels
   - Tap Japanese segments to look up words from the word bank
   - Shows word tier, category, growth stage, and example sentence
   - Known/new word indicators and read-aloud support

### Remaining

1. **Systematic kanji foundation**
   - Licensed KANJIDIC/JMdict data
   - Components, stroke count, vocabulary families, mnemonics
   - N5 to N1 filters
2. **Native audio pipeline**
   - Contributor consent, licence and speaker metadata
   - Normal and slow playback from recordings
   - Device TTS retained as offline fallback
   - Achievement sound effects (needs `.mp3` assets)

## P1: comprehension and output

### Completed (partial)

- Graded vocabulary lessons by category and tier
- Listen-first quiz with romaji support
- Postcard collection unlocked at 10 words

### Remaining

1. Graded readers from N5 to N1 with furigana toggle and dictionary lookup.
   (Partially addressed: immersive reader with word-bank lookup is live.)
2. Listening stories with timed text highlighting.
3. Shadowing, recording and forgiving speech-recognition feedback.
4. FSI-style situation packs with branching dialogues.
5. Progress analytics for words, grammar, kanji, reviews and handwriting.
6. Full checkpoint assessments and original mock examinations.

## P2: retention and delight

### Completed (partial)

- Leo sprite with basic poses (idle, happy, sleeping)
- Nest scene with cottage, pond, fence, flowers, trees
- Achievement system with reward types
- Postcard collection
- Festival calendar with seasonal content
- Haptic feedback on achievement unlock

### Remaining

1. ~~Expand Leo with restrained animation states: greet, listen, think, cheer,~~
   ~~reassure, nap and celebrate.~~ (Partially addressed via mood system)
2. Add optional gentle sound design, haptics and reduced-motion equivalents.
3. Expand the Nest with category collections and meaningful mastery rewards.
4. Before-and-after handwriting cards and private shareable progress cards.
5. A non-expiring calendar archive for postcards and seasonal stories.

## P3: optional community

1. Friend challenges and ghost-mode personal bests.
2. Moderated peer questions and clearly labelled community suggestions.
3. Guardian-controlled child accounts.
4. Opt-in leaderboards with complete stress-free disablement.

Direct messaging is out of scope until safeguarding, moderation and reporting
are independently designed and reviewed.

## Beyond v2: durable mastery

1. Complete original N5 to N1 lesson, reader, listening and mock-exam banks.
2. Professional domains including workplace interaction, public services,
   academic reading, formal presentation and mediation.
3. Dialect and register awareness using licensed recordings and original
   explanations.
4. Downloadable offline course packs with versioned content migrations.
5. A deep Nest collection, postcard archive, memory garden and seasonal story
   catalogue tied to demonstrated learning rather than compulsive spending.
6. Longitudinal progress views showing current position, next checkpoint,
   remaining scope and confidence decay.

## Definition of done

A roadmap item requires:

- a clear learner outcome and acceptance criteria;
- verified content ownership and attribution;
- offline behaviour or an explicit online requirement;
- accessible mobile and desktop interaction;
- persistence and migration handling;
- analytics events that avoid sensitive content;
- automated tests and target builds;
- documentation updated to match reality.
