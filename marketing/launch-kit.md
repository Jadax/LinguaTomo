# LinguaTomo Launch Kit (zero budget)

No paid promotion, no upvote services, no review incentives. Disclose that you are the developer. No em dashes in copy.

## 1. Messaging cheat sheet

- **One line:** A warm, offline-first Japanese learning app with a free core course, no ads and no tracking, led by Leo the cat.
- **Free promise:** the full core course (1,575 words, kana, 241 kanji, 828 grammar points, writing studio, FSRS, lessons, challenges, Nest) is free forever.
- **Optional Plus:** yearly EUR 24.99 with 7-day free trial, monthly EUR 3.99, or lifetime EUR 49.99. Adds unlimited Snap & Grade photo checks (3 a day free), cloud backup & sync, and a supporter badge.
- **Try without installing:** https://jadax.github.io/LinguaTomo-Web/
- **Install:** https://play.google.com/store/apps/details?id=com.astraiva.linguatomo
- **Site:** https://astraiva.app/apps/linguatomo.html
- **Privacy:** https://astraiva.app/privacy/linguatomo.html
- **Honest limits:** device text-to-speech, no native-speaker recordings yet; no speech recognition; curated kanji cores; iOS in progress.
- **Tester codes:** 50 free lifetime Plus codes are set aside for real testers. Offer them in plain words: "I have some free lifetime Plus codes for people who want to test it and share honest feedback. Comment or send me a DM. No review or post needed." Send one per person by DM, never in public. Codes can be redeemed from 31 December 2026 to 28 February 2027. Automate hand-outs with `tool/reddit_bot.py` (see `marketing/promo-codes/README.md`).
- **Voice:** human first. No em dashes, no AI filler words, no "unlock", "elevate", "seamless", "game-changer". Write like you are telling one friend. Full word list and rules in `copy-pack-2026-12-30.md` sections 12 and 13.

## 2. Product Hunt

- Product name suggestion: LinguaTomo
- Tagline: "Learn Japanese with Leo. Free, offline, no ads."
- Topics: Education, Android, Language Learning, Productivity
- Gallery: Nest dashboard, word lesson, writing canvas, Snap & Grade, Plus page.
- First comment: founder story (short version of the r/SideProject post), links to Play and web, credit the optional Plus honestly.
- Reality check: a cold Product Hunt account launching a consumer app usually gets little traffic. Keep the page as a permanent backlink and launch only when a small audience is ready; do not buy promoted placement.

## 3. Reddit

- **r/SideProject:** full founder post in `copy-pack-2026-12-30.md` section 4.1.
- **r/IMadeThis:** short post (4.2).
- **r/indiehackers:** numbers and lessons (4.3).
- **r/Android Saturday APPreciation thread:** post only inside the live thread (4.4).
- **r/droidappshowcase:** Play link only, once 7 days have passed since any previous post (4.5).
- **r/LearnJapanese, r/LanguageLearning, r/JLPT, r/japanese:** do not post links as standalone posts. Help in daily threads and answer questions. Mention the app only when it genuinely answers the question, and say you made it.
- **Replying to code requests:** when someone comments or DMs asking for a code, send the code by private message, then reply publicly that a message went out. Say it is for testing and no review is needed. Keep it warm and short. The scheduled task "LinguaTomo Reddit Code Bot" runs `python tool/reddit_bot.py --send` every 10 minutes, sends the code by Reddit chat and logs it. Reply by hand to follow-ups in `bot.log`.

## 4. X thread

Use the 3-post thread in the copy pack. Attach the 20-second demo or a single writing-canvas screenshot.

## 5. LinkedIn

Use the LinkedIn post in the copy pack. Voice: calm, specific, no hype. Add a screenshot of the Nest.

## 6. Instagram Reel / YouTube Shorts / TikTok scripts

### Clip 1: 20-second app demo (vertical 1080x1920)

| Time | Visual | Caption |
|---|---|---|
| 0-3s | Leo walks in the Nest fireside scene | "Meet Leo. He is a Norwegian Forest Cat." |
| 3-8s | Word lesson: 行ってきます with speaker | "1,500+ words with context and audio." |
| 8-13s | Writing canvas tracing は | "Trace, copy, then write kana from memory." |
| 13-17s | Snap & Grade result on paper ほ | "Write on paper. Snap a photo. Get a check." |
| 17-20s | App icon, Play + web | "Free core. No ads. LinguaTomo." |

### Clip 2: 45-second tutorial

Open level picker, pick Starter, Learn tab, start a word lesson, answer two questions, finish, go to Write tab, pick あ and trace. Captions explain each step.

### Clip 3: Kana in 15 seconds (series template)

"This is き (ki). Three strokes." Draw. "In 木 (ki), tree." "Practise kana free in the browser." CTA: web link.

## 7. Creator and community outreach

Use section 9 of the copy pack. Personalise the first line and reference one real video or post. Offer a free lifetime code for the creator only. Never require a review.

## 8. Quora / forum answer template

1. Answer the actual question clearly in 2 to 4 sentences (e.g. how to practise hiragana recall, a weekly N5 routine).
2. Give a concrete method the reader can do today.
3. Mention the tool or app once, with disclosure and link.
4. Never paste the same answer on multiple questions.

## 9. Directory submissions

Use the copy pack 80-word and 220-word blurbs. Links: Play, site, web app. Add badges one at a time to the product page.

**Anoncracy (https://anoncracy.com):** small, friendly Reddit alternative with elected moderators. The tester u/AnoncracyHQ helps run it, so treat it as a real community, not a link dump. Account u/jadax is a member of a/indiedev. First post (30 Dec): "Three ように lessons in LinguaTomo, which one would you review first?" It asks a real question about the grammar fix and offers a tester code by reply or DM. Check replies and answer as a person. Do not post the same text in several communities; a/indiedev is the right home for maker updates.

## 10. ASO cheat sheet

- **Title:** LinguaTomo (brand).
- **Short description tests:** "Learn Japanese with Leo: kana, kanji, JLPT words, no ads" (54), "Offline Japanese lessons, kana and JLPT vocabulary" (49).
- **Full description:** keep the free-core and honest Plus framing; mention Japanese, hiragana, katakana, kanji, JLPT N5 to N1, grammar, spaced repetition, offline, handwriting.
- **Screenshots:** captions leading with the learner benefit ("Learn 1,575 words. Free core.", "Write hiragana and kanji.", "Snap a photo, get a check.", "Your progress, offline.").
- **Video:** add the demo Short to the listing video field when live.
- **Reviews:** reply to every review within 24 hours, calmly. Never ask for a rating inside the app.

## 11. Measurement (no paid tools)

- Play Console: installs by country, store listing visitors, trial starts, active installs, cancellations.
- Google Search Console for astraiva.app: queries and impressions for guides and tools.
- GA4 (consent gated) on astraiva.app: `play_store_click` events on Play links.
- Write a 5-line review every Monday.
