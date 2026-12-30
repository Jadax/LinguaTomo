# GitHub marketing resources review

**Date:** 30 December 2026
**Scope:** LinguaTomo marketing and open-source repo promotion. Checked the 12 links provided, read the READMEs and topic pages, skipped anything that needs paid tools or sounds spammy.

## Short verdict

Most of the value is in three places:

1. **pr124/app-development-marketing-links** for a practical toolkit (Remotion, Postiz, Post Bridge), onboarding teardown patterns and short-video playbooks.
2. **AsoBeast + the ASO playbooks** for Google Play keyword tracking, long-description density and store listing experiments.
3. **GitHub's own 5 tips for promoting an open-source project** for the public LinguaTomo repo: clear problem, docs, screenshots, responsiveness and easy issue reporting.

The rest are either general reading lists, AI ad factories we should not imitate, or not marketing at all.

## Link by link

| Link | What it is | Value for LinguaTomo | Use or skip |
|---|---|---|---|
| https://github.com/pr124/app-development-marketing-links | Curated indie app toolkit: design, onboarding, marketing, TikTok, UGC, automation. | High. Concrete tools and teardown patterns. | Use as reference. Adopt onboarding patterns and video tools. Skip AI UGC/avatar factories. |
| https://blog.github.com/ai-and-ml/generative-ai/coding-agents-automation-and-git-under-the-hood-top-blog-posts-of-2026/ | GitHub's 2026 roundup of AI coding agents, Git and repo automation posts. | Low for marketing. Useful only for repo automation and developer credibility. | Bookmark for dev workflow, not a channel. |
| https://github.com/topics/marketing-tools | Topic page: Mautic, OpnForm, animockup, awesome lists, SEO tool lists. | Medium. animockup is handy for quick demo visuals. | Use animockup if useful. Skip email automation (Mautic, phpList) and generic lists. |
| https://github.com/topics/mobile-app-ideas | Only two repos; app ideas scraped from Reddit requests. | Low for marketing. Useful later for feature ideas and niche checks. | Keep for product ideas, not distribution. |
| https://blog.github.com/open-source/maintainers/5-tips-for-promoting-your-open-source-project/ | GitHub's 5 promotion tips: self-promote, focus on the problem, document, be responsive, onboard contributors. | High. LinguaTomo repo is public and people already read grammar JSON on GitHub. | Adopted on the repo: description, website, topics, README Try block with screenshots, issue templates. |
| https://github.com/topics/marketing-agency | AI marketing OS and agency repos (digital-marketing-pro, Product-Marketing-Agency). | Low to medium. Mostly B2B/agency workflows. | Skip installing. Borrow checklists from digital-marketing-pro only if needed. |
| https://github.com/ds4cabs/AwesomeMarketing | Classic marketing learning hub: positioning, segmentation, analytics, pricing. | Low. General B2B theory, nothing new for LinguaTomo beyond what the pricing research already covers. | Reference only. Do not spend launch time reading it. |
| https://github.com/topics/ai-marketing-tools | AI ad generators, social managers, GTM skill packs (OpenAdKit, Blowhorn, adaptico-os). | Low. Most produce generic AI copy, which conflicts with LinguaTomo's human tone. | Skip AI ad factories. Watch Blowhorn/adaptico-os only. |
| https://github.pluskevin.com/topics/mobile-marketing | Mirror page gave HTTP 550 / error. | None. Dead link. | Use GitHub topic `mobile-marketing` instead. |
| https://github.com/topics/social-media-marketing | AI social skill packs, Postmill open-source scheduler, video generators. | Medium. Useful patterns for hooks and carousels; Postmill is an alternative scheduler. | Borrow hook/caption ideas. Avoid AI-written captions. Consider Postmill/Postiz later. |
| https://github.com/topics/app-store-optimization?l=typescript | ASO tools in TypeScript: AsoBeast, App-Store-Optimization-CLI, google-play-scraper, SearchKeeper, AppStoreCat, Appfigures CLI. | High. AsoBeast tracks App Store and Google Play keyword rankings and can self-host with Docker. | Evaluate AsoBeast for Google Play keywords. Use google-play-scraper for cheap competitor checks. Apple-only tools wait for iOS. |
| https://github.com/marketplace?type=apps | GitHub Marketplace apps. | None for marketing. Dev workflow integrations (CI, code review, issue sync). | Skip for marketing. |

## What is worth adding to the plan

### 1. GitHub repo as a trust page (done today)

From GitHub's open-source promotion tips:

- Repo description now says what LinguaTomo is, in plain words: "Free core Japanese learning app with Leo the cat: kana, kanji, 1,575 words, N5 to N1 grammar, offline lessons and spaced repetition. Flutter for Android, web and iOS."
- Repo website points to https://astraiva.app/apps/linguatomo.html.
- Topics added: android, flutter, japanese, jlpt, language-learning, offline-first, spaced-repetition.
- README now starts with a Try LinguaTomo block: Play, web, product page, free kana trainer, privacy policy, three real screenshots and a link to open an issue.
- Added GitHub issue templates for bug reports and grammar corrections. The tester who found the N3 ように issue read the repo directly, so make that path easy.

Next GitHub steps: create a GitHub Release for 1.20.2 with short release notes (repo currently has no releases), and keep the README quick start current.

### 2. ASO stack for Google Play

From Gingiris ASO playbook and the AsoBeast repo:

- Google Play search relies on text understanding and the long description matters more than on the App Store. Keep Japanese learning keywords natural in the full description: learn Japanese, hiragana, katakana, kanji, JLPT N5 to N1, grammar, offline, spaced repetition.
- Android vitals and technical performance affect Play ranking. Keep crash-free sessions high and check vitals in Play Console.
- Google Play store listing experiments do not need review. Test short description and screenshot order once there are enough visitors.
- AsoBeast is open source (AGPL-3.0), supports App Store and Google Play, and can be self-hosted with Docker or tried for 7 days at asobeast.com. Try it on LinguaTomo's 10 to 15 target keywords before paying for AppTweak or AppFollow.
- For quick competitor checks, `google-play-scraper` (TypeScript/Node) pulls Play listings and search results. No paid account needed.
- Apple-only tools from this list (App-Store-Optimization-CLI, ggapp1/aso-keyword-toolkit, ASOScan skills) are for the iOS launch later.

Suggested first keyword set to track: learn japanese, learn japanese free, japanese learning app, hiragana, katakana, kanji, jlpt n5, japanese grammar, japanese vocabulary, offline japanese, kana practice, romaji, japanese writing.

### 3. Content engine from pr124 list

- **Kana in 15 seconds series:** use Remotion or animockup to make a repeatable template. One kana, stroke order, one real word, end card with "Free on Android and web". Reuse the same template weekly.
- **Onboarding lessons:** pr124 has teardowns for Duolingo, Speak, Headspace and others. Common pattern: ask one goal question, personalise the path, show value fast, then mention Plus. LinguaTomo already asks level; test one simple goal question ("Why are you learning Japanese?" with a few choices) before the first lesson and keep Plus soft, not blocking.
- **First 100 users on Reddit:** the pr124 list links a lightweight community-led routine. It matches the current plan: answer real questions, share the free kana trainer when useful, never buy votes.
- **Video scheduling:** Postiz (open source option), Post Bridge or Publora let one clip go to Shorts, TikTok and Reels. Set this up when the weekly cadence starts, not before.
- **Micro-creators:** SlideShift and manual outreach both work; personal DMs with a free lifetime code and no script. Skip AI avatar/UGC ad tools; they sound fake and can break platform rules.
- **Do not use Reddit SEO/astroturf tools:** anything that posts or upvotes on your behalf breaks Reddit rules and the honest voice.

### 4. Skip or park

- Mautic, phpList (email marketing suites): overkill before there is an email list.
- AI marketing OS/agency frameworks and multi-agent agencies: too heavy for a solo dev and easy to hide behind.
- AI ad generators and AI UGC avatars: generic, conflicts with the warm human tone.
- AppSumo style lifetime deal platforms: not in these links, still worth skipping as a primary plan.
- GitHub Marketplace apps: dev tooling, not marketing.
- github.pluskevin.com: dead mirror.

## Action checklist

| Action | Effort | Payoff | Status |
|---|---|---|---|
| GitHub description, homepage, topics, README Try block, issue templates | 30 min | Trust and discoverability for repo visitors and testers | Done 30 Dec |
| Create GitHub Release for 1.20.2 with notes | 10 min | Release history, easier sharing | Done 30 Dec: https://github.com/Jadax/LinguaTomo/releases/tag/v1.20.2 |
| Pick 10 to 15 ASO keywords and run them through AsoBeast trial or google-play-scraper | 1 hour | Know where LinguaTomo ranks and which listing words to change | Done 30 Dec with google-play-scraper (46 head terms + 16 long-tail). Full description updated and submitted. See `aso-keyword-check-2026-12-30.md` |
| Check Play Console Android vitals weekly | 5 min a week | Technical ranking signal and quality | Checked 30 Dec: data unavailable at 1 install; check weekly |
| Build one Remotion/animockup template for Kana in 15 seconds | 1 to 2 hours | Repeatable weekly Shorts with low effort | Done 30 Dec: `tool/make_kana_short.py` and `marketing/demo/kana_ki_16s.mp4` (Pillow + ffmpeg template) |
| Add a goal question to onboarding and measure D2 return | Half day plus test | Better first-week habit | Backlog |
| Set up Postiz or Post Bridge when posting 3 clips a week | 1 hour | One upload, three platforms | Later |
| Contact 10 study micro-creators with free lifetime codes | 1 hour | First outside voices | Next |

## Source notes

- pr124/app-development-marketing-links README (Core Tools, Onboarding, Marketing, TikTok, UGC sections).
- GitHub Blog, 5 tips for promoting your open source project, Klint Finley, Feb 2025.
- GitHub Blog, Coding agents, automation, and Git under the hood: Top blog posts of 2026, Dec 2026.
- Gingiris/gingiris-aso-growth README (core principles, cold start timeline, App Store vs Google Play, ASO tools).
- AsoBeast/asobeast README (open-source ASO keyword rank tracker, AGPL-3.0, Docker self-host or 7-day hosted trial).
- ds4cabs/AwesomeMarketing README (marketing strategy, analytics, pricing sections).
- GitHub topic listings checked 30 Dec 2026: marketing-tools, mobile-app-ideas, marketing-agency, ai-marketing-tools, mobile-marketing, social-media-marketing, app-store-optimization (TypeScript).
- github.pluskevin.com/topics/mobile-marketing returned HTTP 550 and was skipped.
