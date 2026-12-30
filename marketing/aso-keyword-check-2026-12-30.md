# LinguaTomo ASO keyword check and Play listing update

**Date:** 30 December 2026
**Tool:** `google-play-scraper` (Node) against the US Google Play storefront, checked 46 keywords plus 16 long-tail terms.
**App:** LinguaTomo 1.20.2 (`com.astraiva.linguatomo`, 1 install, 0 ratings at check time).

## Bottom line

- LinguaTomo ranks **#1 for its own name** ("LinguaTomo") and **not in the top 25 for any head keyword** yet. That is normal for a brand new app with one install and no ratings.
- The head terms are crowded by apps with 50k to 5M+ installs and thousands of ratings. Do not try to win "learn japanese" or "kanji" on day one.
- The best early targets are longer phrases where the top results include small apps with fewer installs and ratings: **japanese handwriting practice app**, **learn japanese offline**, **japanese writing**, **jlpt n5**, plus the brand name.
- Updated the Play **full description** to match what the app actually has (1,575 words, 46 kana, 241 kanji, 828 grammar points, Android-only photo checks) and to include the main search phrases naturally. Submitted for review on 30 Dec 2026.

## What the top results look like

### Head terms (checked 30 Dec, US storefront)

| Keyword | LinguaTomo rank | Top 3 apps | Top apps' weight |
|---|---|---|---|
| learn japanese | not top 25 | Wagotabi, renshuu, HeyJapan | 50k to 5M installs, 5k to 269k ratings |
| learn japanese free | not top 25 | renshuu, HeyJapan, iago | 100k to 5M installs |
| japanese learning app | not top 25 | renshuu, HeyJapan, Todaii | 1M+ installs, high ratings |
| hiragana | not top 25 | NihonGo, Learn Japanese! Hiragana, Kana Pro | 50k to 1M installs |
| katakana | not top 25 | NihonGo, Kana Pro, Katakana Pro | 50k to 100k installs |
| kanji | not top 25 | Japanese Kanji Study, Learn Japanese! Kanji, Kanji Dojo | 50k to 1M installs, up to 63k ratings |
| jlpt n5 | not top 25 | Migii JLPT, JLPT N5 Complete Lesson, JPmate | 1k to 1M installs, mixed |
| japanese grammar | not top 25 | Penglo, Bunpro, Todaii | small to 1M installs |
| japanese vocabulary | not top 25 | Japanese Vocabulary N5-N1, FunEasyLearn, renshuu | 100k+ installs |
| offline japanese | not top 25 | Learn Japanese offline, Learn Japanese Offline + games, kawaiiNihongo | 5k to 100k installs |
| kana practice | not top 25 | Kana Pro, NihonGo, Kanana | 50k to 100k installs |
| japanese writing | not top 25 | ScriptPad, Write It! Japanese, Japanese Writing Wizard | mixed |
| romaji | not top 25 | J Song Romaji, Learn Japanese-Hiragana-Romaji, RomajiDesu | mixed tools, not direct rivals |

### Better-fit long-tail terms

| Keyword | LinguaTomo rank | Top 3 apps | Why it fits |
|---|---|---|---|
| LinguaTomo | #1 | LinguaTomo | Brand search works once people hear the name |
| learn japanese offline | not top 25 | Learn Japanese offline, Todaii, JA Sensei | Top result has 100k installs but only 367 ratings and score 4.0 |
| japanese handwriting practice app | not top 25 | Write It! Japanese, Japanese Writing Awabe, Kanji Blossom | 4th and 5th results have 500 to 5k installs and no ratings |
| jlpt n5 kanji app | not top 25 | JLPT N5 Kanji Grammar Kana, N5 Kanji, JLPT N5 Kanji | Top results include apps with only 1k installs |
| learn japanese offline free | not top 25 | Learn Japanese offline, Todaii, JA Sensei | Clear intent, matches LinguaTomo positioning |
| japanese kana writing app | not top 25 | Kana Pro, Japanese Kana Flashcards, Write It! Japanese | Matches writing studio and Snap & Grade |
| katakana practice offline | not top 25 | Hiragana Pro, Write It! Japanese, Kana Pro | Good long-tail for kana clips |
| japanese study app offline | not top 25 | Learn Japanese offline, HeyJapan, Learn Japanese Offline + games | Fits free offline study angle |
| japanese learning app free offline | not top 25 | LingoDeer, FunEasyLearn, Mondly | Harder, but good description phrase |

Source data is in the temporary `aso_result.json` and `aso_competitors.json` from the run (not committed; numbers above are the summary).

## What changed on the Play listing

**Full description** (updated 30 Dec 2026, submitted for review; 2,945 characters):

- Leads with the clear promise: warm, calm Japanese learning app led by Leo, offline lessons, handwriting and spaced repetition, free core, no ads, no tracking SDKs.
- Corrects old copy: 1,575 words (not 1,500+), 46 hiragana, 46 katakana, 241 curated kanji (N5 to N3 core sets), 828 grammar points N5 to N1, context sentences for beginner words.
- Says Snap & Grade is Android, 3 free checks a day, unlimited with Plus. iOS is not claimed as live.
- Uses natural phrases for Google Play search: learn Japanese offline, hiragana, katakana, kanji, JLPT N5, N4 and N3, Japanese grammar, Japanese vocabulary, kana writing, spaced repetition, free, no ads.
- Keeps optional Plus honest: monthly, yearly with 7 day trial for new customers, one-time lifetime; prices in local currency in Google Play; never blocks the core course.

**Short description** stays: `Learn Japanese with Leo: kana, kanji, JLPT words, no ads` (56 characters). It is clear and already has the main words.

**Store listing experiments:** the experiments page redirected to the Listings tab for this app. With 1 visitor and 0 experiments, the account does not expose store listing experiments yet. Revisit once there are a few hundred visitors, then test the short description and screenshot order. No custom listing needed before then.

## Android vitals snapshot (30 Dec 2026)

- Play Console Android vitals overview shows **Data unavailable** for crash rate, ANR rate, LMK rate, memory, start-up and rendering. The app has 1 install, below the reporting threshold.
- No warnings on the Play listing. Keep checking weekly once installs grow; crashes and ANRs affect Play discoverability.
- Check URL: https://play.google.com/console/u/6/developers/7858612360490046837/app/4972316353536891816/vitals/metrics/overview

## Next ASO actions

1. Track these 10 phrases first: learn japanese offline, offline japanese, learn japanese offline free, japanese handwriting practice app, japanese kana writing app, katakana practice offline, japanese writing, hiragana, katakana, jlpt n5. Plus the brand name "LinguaTomo".
2. Re-run the keyword check in 2 to 4 weeks (or set up AsoBeast self-host/trial) after the new description is live and the first installs arrive.
3. Keep getting the name out: Kana Shorts with the "Kana in 15 seconds" template, GitHub release and README, Anoncracy maker post, tester codes. Brand searches convert best.
4. Add a few real ratings through normal use (never incentivised). Ratings and installs do the heavy lifting for ranking once the listing text matches.
5. When Play experiments unlock, test one new short description and a screenshot order led by the kana writing or Snap & Grade screen.

## Related

- `marketing/demo/kana_ki_16s.mp4` and `tool/make_kana_short.py`: first "Kana in 15 seconds" Short template (16 seconds, 1080x1920).
- `marketing/github-marketing-resources-2026-12-30.md`: where the ASO and content tools came from.
