# LinguaTomo SEO and keyword plan

**Date:** 30 December 2026

## 1. What the keywords tell us

Japanese learning search splits into four intents:

1. **Getting started:** "learn japanese for free", "learn japanese app", "learn hiragana", "how to learn japanese from scratch". High volume, high competition, dominated by listicles and big apps.
2. **Specific study needs:** "hiragana practice", "katakana quiz", "kanji writing practice", "jlpt n5 vocabulary list", "jlpt n5 grammar". Medium volume, software and article results mix, winnable with focused pages and a free tool.
3. **Honest alternatives:** "duolingo alternative no ads", "japanese learning app without ads", "free japanese learning app offline", "japanese learning app no subscription". Smaller volume, very high intent, and LinguaTomo fits them exactly.
4. **Practice tools:** "hiragana trainer", "kana quiz", "japanese word quiz", "jlpt n5 practice test". People want to use something right now in the browser; a free no-signup tool page can win these and pass link equity to the app.

## 2. Keyword map

### Cluster A: free and ad-free Japanese learning (priority 1)

- learn japanese for free
- free japanese learning app no ads
- japanese learning app offline
- duolingo alternative for japanese
- japanese learning app without subscription

Landing page: product page plus home page FAQ. Message: core course free forever, offline, no ads, no tracking. Optional Plus explained honestly.

### Cluster B: kana and kanji writing practice (priority 1)

- hiragana practice
- katakana quiz
- kana writing practice
- learn hiragana
- kanji writing practice app
- japanese handwriting practice

Pages: free browser kana trainer tool (see section 3), guide "How to learn hiragana in a week", product page sections on writing studio and Snap & Grade.

### Cluster C: JLPT N5 vocabulary and grammar (priority 1 for India and global students)

- jlpt n5 vocabulary list
- jlpt n5 words with meaning
- jlpt n5 grammar
- jlpt n5 study plan
- japanese n5 kanji list

Pages: guide "JLPT N5 vocabulary list with example sentences" (a substantial static page generated from the app's N5 word bank, 150 to 300 words), guide "JLPT N5 grammar points explained", product page grammar section. Update yearly.

### Cluster D: listening and reading practice (priority 2)

- japanese listening practice for beginners
- japanese reading practice app
- japanese text reader with lookup
- hiragana reading practice

Pages: guide "How to practise reading real Japanese text" featuring the immersive reader; mention text-to-speech and its limits (device voice, not native recordings).

### Cluster E: honest comparisons (priority 2)

- best free japanese learning apps 2026
- anki vs japanese learning app
- bunpo vs lingodeer vs linguatomo (comparison page, honest)
- japanese learning app with no ads

Page: "A fair comparison: what free Japanese apps get right and wrong" on astraiva.app. Do not disparage competitors; state facts and link Play links for them. This can rank for "alternative" searches.

## 3. Free browser tools to publish on astraiva.app

Tools bring repeat visits, backlinks and a reason to link to the app, and need no upload or account.

1. **Kana Trainer** (`tools/hiragana-katakana-trainer.html`) - hiragana and katakana charts with romaji toggle, "quiz me" mode with instant feedback, optional romaji input, progress in localStorage, and a "hear it" button using the browser's Japanese speech voice where available. Links to Play and the web app. Built today.
2. **JLPT N5 Word Quiz** (`tools/jlpt-n5-vocabulary-quiz.html`) - 20 random N5 words with multiple choice meanings, from the app's data. Later.
3. **JLPT N5 Grammar Checklist** (`tools/jlpt-n5-grammar-checklist.html`) - printable checklist by topic. Later.
4. **Kanji writing sheet generator** (grid PDF, one kanji per row) - later, if time allows.

## 4. Website pages to publish

Already live on astraiva.app:

- `apps/linguatomo.html` (product page, being expanded today)
- `privacy/linguatomo.html` (privacy policy)

Publish today:

- `tools/hiragana-katakana-trainer.html` (free kana trainer)
- `guides/learn-hiragana-fast.html` (how to learn hiragana in a week, with the kana family method and tracing steps)
- `guides/learn-japanese-offline.html` (why offline learning helps, what works offline in LinguaTomo)
- `guides/jlpt-n5-vocabulary-list.html` (substantial N5 vocabulary list page)

Later:

- `guides/jlpt-n5-grammar.html`
- `guides/free-japanese-learning-apps.html` (honest comparison)
- `guides/japanese-handwriting-practice.html`

### Technical SEO checklist for every new page

- Unique title and meta description, canonical, Open Graph and Twitter cards.
- JSON-LD: Article + BreadcrumbList + FAQPage (and WebApplication for tools). FAQ visible text must equal JSON-LD text.
- One clear H1, semantic H2s, descriptive alt text, width/height on images.
- Internal links: product page, privacy policy, related guide, the free tool.
- Add to `sitemap.xml`, update `lastmod`.
- Indexable without JavaScript for the essential content (the tool needs JS by nature, but the intro and FAQ should be HTML).
- Mobile-first layout, no horizontal scroll, readable at 360 px.
- Validate JSON-LD with the tool script before pushing.

## 5. Play Store copy changes (via Play Console)

Short description (currently "Learn Japanese with Leo the cat") is charming but carries no search keywords. Test:

- "Learn Japanese with Leo: kana, kanji, JLPT words, no ads" (54 characters)

Keep title "LinguaTomo" (brand). Full description already covers keywords for Japanese, hiragana, katakana, kanji, JLPT, grammar, spaced repetition, offline and handwriting; keep the claim that the core is free, with Plus optional.

## 6. YouTube titles, descriptions and tags

Demo (vertical, 20 to 30 seconds):

- Title: "Learn Japanese offline with Leo the cat #Shorts"
- Description: 1,500+ words, kana and kanji writing, grammar N5 to N1, no ads. Free on Android and web. Play link and site link. Mention Plus honestly (unlimited photo checks and sync), made by Astraiva.

Tutorial (vertical, 40 to 60 seconds):

- Title: "Hiragana writing practice in 60 seconds (free app)"

Kana trainer short: "Test yourself on hiragana (free browser quiz)".

Tags: learn japanese, japanese learning app, hiragana practice, katakana, kanji, jlpt n5, japanese for beginners, offline learning app.

## 7. Follow-up keyword research

- Google Search Console: after 2 weeks, review queries with impressions; write pages for the top 5.
- Google Trends (compare "learn japanese", "hiragana practice", "jlpt n5 vocabulary" across India, US, UK, South Africa).
- Reddit search sorted by new for "learn hiragana", "jlpt n5 vocab", "japanese app without ads" -> those questions become FAQ entries.
