"""Build LinguaTomo pages for astraiva.app.

Writes into the sibling Astraiva Website repository:
  - apps/linguatomo.html (product page, expanded)
  - tools/hiragana-katakana-trainer.html (free browser kana trainer)
  - guides/learn-hiragana-fast.html
  - guides/learn-japanese-offline.html
  - guides/jlpt-n5-vocabulary-list.html
  - sitemap.xml entries

Run from the LinguaTomo repo:
  python tool/build_site_pages.py
"""

from __future__ import annotations

import json
import re
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SITE = REPO.parent.parent / "Astraiva Website"
PLAY = "https://play.google.com/store/apps/details?id=com.astraiva.linguatomo"
WEB = "https://jadax.github.io/LinguaTomo-Web/"
PRIVACY = "https://astraiva.app/privacy/linguatomo.html"
OG_IMAGE = "https://astraiva.app/assets/img/linguatomo-art.webp"

ORG = {
    "@type": "Organization",
    "@id": "https://astraiva.app/#organization",
    "name": "Astraiva",
    "url": "https://astraiva.app/",
    "email": "astraiva.apps@gmail.com",
    "founder": {"@type": "Person", "name": "Tushant Sharma", "url": "https://github.com/Jadax"},
}


def head(title: str, desc: str, path: str, jsonld: list[dict], extra_style: str = "", og_type: str = "website", image: str = OG_IMAGE, image_alt: str = "LinguaTomo, learn Japanese with Leo") -> str:
    canonical = f"https://astraiva.app/{path}"
    ld = "\n".join(
        '  <script type="application/ld+json">\n'
        + json.dumps(block, ensure_ascii=False, indent=2)
        + "\n  </script>"
        for block in jsonld
    )
    return f"""<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <title>{title}</title>
  <meta name="description" content="{desc}">
  <meta name="author" content="Astraiva, Tushant Sharma">
  <meta name="robots" content="index, follow">
  <meta name="theme-color" content="#0c0c11">
  <link rel="canonical" href="{canonical}">

  <!-- Open Graph -->
  <meta property="og:type" content="{og_type}">
  <meta property="og:site_name" content="Astraiva">
  <meta property="og:locale" content="en_US">
  <meta property="og:url" content="{canonical}">
  <meta property="og:title" content="{title}">
  <meta property="og:description" content="{desc}">
  <meta property="og:image" content="{image}">
  <meta property="og:image:alt" content="{image_alt}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="{title}">
  <meta name="twitter:description" content="{desc}">
  <meta name="twitter:image" content="{image}">
  <meta name="twitter:image:alt" content="{image_alt}">

  <!-- Structured data -->
{ld}

  <link rel="icon" type="image/x-icon" href="../favicon.ico">
  <link rel="icon" type="image/png" sizes="32x32" href="../favicon-32x32.png">
  <link rel="icon" type="image/png" sizes="16x16" href="../favicon-16x16.png">
  <link rel="apple-touch-icon" sizes="180x180" href="../apple-touch-icon.png">
  <link rel="icon" type="image/svg+xml" href="../favicon.svg">
  <link rel="stylesheet" href="../css/fonts.css">
  <link rel="stylesheet" href="../css/style.css">
{extra_style}
  <script>
    try {{
      var t = localStorage.getItem("astraiva-theme");
      if (!t) t = window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", t);
    }} catch (e) {{}}
  </script>
  <script src="../js/consent.js" defer></script>
  <script src="../js/main.js" defer></script>
</head>
<body>

  <a class="skip-link" href="#content">Skip to content</a>

  <header class="site-header" id="top">
    <nav class="nav container" aria-label="Primary">
      <a class="brand" href="../index.html" aria-label="Astraiva, home">
        <img class="brand-logo" src="../assets/img/astraiva-logo-black.png" alt="Astraiva" width="164" height="30">
      </a>

      <ul class="nav-links" id="nav-links">
        <li><a href="../index.html#top">Home</a></li>
        <li><a href="../index.html#work">Work</a></li>
        <li><a href="../index.html#tools">Tools</a></li>
        <li><a href="../services.html">Services</a></li>
        <li><a href="../about.html">About</a></li>
        <li><a href="../support.html">Support</a></li>
        <li><a href="../contact.html">Contact</a></li>
      </ul>

      <div class="nav-actions">
        <button class="theme-toggle" id="theme-toggle" type="button" aria-label="Toggle theme" aria-pressed="false">
          <svg class="icon-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
            <circle cx="12" cy="12" r="4.5"/>
            <path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5 5l1.4 1.4M17.6 17.6L19 19M19 5l-1.4 1.4M6.4 17.6L5 19"/>
          </svg>
          <svg class="icon-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M20 13.5A8 8 0 0 1 10.5 4 7.5 7.5 0 1 0 20 13.5Z"/>
          </svg>
        </button>
        <button class="menu-toggle" id="menu-toggle" type="button" aria-label="Open menu" aria-expanded="false">
          <span></span><span></span>
        </button>
      </div>
    </nav>
  </header>

  <main id="content">
"""


def footer() -> str:
    return """
  </main>

  <footer class="site-footer">
    <div class="container footer-inner">
      <div class="footer-brand">
        <img class="brand-logo brand-logo-sm" src="../assets/img/astraiva-logo-black.png" alt="Astraiva" width="120" height="22">
      </div>
      <p class="footer-copy">© <span id="year">2026</span> Astraiva. Built by Tushant Sharma. Made by hand, no templates.</p>
      <ul class="footer-links">
        <li><a href="../index.html">Home</a></li>
        <li><a href="../about.html">About</a></li>
        <li><a href="../services.html">Services</a></li>
        <li><a href="../contact.html">Contact</a></li>
        <li><a href="../support.html">Support</a></li>
        <li><a href="https://ko-fi.com/jadax" target="_blank" rel="noopener">Ko-fi</a></li>
        <li><a href="https://www.linkedin.com/company/astraiva-app/" target="_blank" rel="noopener">LinkedIn</a></li>
        <li><a href="../privacy.html">Privacy</a></li>
        <li><a href="../terms.html">Terms</a></li>
      </ul>
    </div>
    <p class="footer-note">Product names referenced belong to their respective owners and are used for identification only.</p>
  </footer>

  <script src="../js/main.js"></script>
</body>
</html>
"""


EXTRA_STYLE = """  <style>
    .lt-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; margin: 18px 0 8px; }
    .lt-card { background: rgba(255,255,255,.04); border: 1px solid rgba(255,255,255,.10); border-radius: 16px; padding: 16px 18px; }
    [data-theme="light"] .lt-card { background: #fff; border-color: rgba(12,12,17,.10); }
    .lt-card h3 { margin: 0 0 6px; font-size: 1.02rem; }
    .lt-card p { margin: 0; font-size: .95rem; opacity: .9; }
    .lt-shots { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 14px; margin: 16px 0; }
    .lt-shots figure { margin: 0; }
    .lt-shots img { width: 100%; height: auto; border-radius: 18px; display: block; }
    .lt-shots figcaption { font-size: .82rem; opacity: .75; margin-top: 6px; text-align: center; }
    .lt-price { width: 100%; border-collapse: collapse; margin: 14px 0; font-size: .95rem; }
    .lt-price th, .lt-price td { text-align: left; padding: 9px 10px; border-bottom: 1px solid rgba(255,255,255,.12); vertical-align: top; }
    [data-theme="light"] .lt-price th, [data-theme="light"] .lt-price td { border-bottom-color: rgba(12,12,17,.12); }
    .lt-price th { font-weight: 700; }
    .lt-steps { counter-reset: step; list-style: none; padding-left: 0; }
    .lt-steps li { counter-increment: step; position: relative; padding-left: 42px; margin-bottom: 12px; }
    .lt-steps li::before { content: counter(step); position: absolute; left: 0; top: 0; width: 28px; height: 28px; border-radius: 50%; background: #e8604c; color: #fff; font-weight: 700; display: flex; align-items: center; justify-content: center; font-size: .9rem; }
    .lt-word-table { width: 100%; border-collapse: collapse; font-size: .93rem; }
    .lt-word-table th, .lt-word-table td { text-align: left; padding: 7px 8px; border-bottom: 1px solid rgba(255,255,255,.10); }
    [data-theme="light"] .lt-word-table th, [data-theme="light"] .lt-word-table td { border-bottom-color: rgba(12,12,17,.10); }
    .lt-word-table td:first-child { font-size: 1.15rem; white-space: nowrap; }
    .lt-search { width: 100%; padding: 10px 12px; border-radius: 12px; border: 1px solid rgba(255,255,255,.18); background: rgba(255,255,255,.05); color: inherit; font: inherit; margin: 10px 0 14px; }
    [data-theme="light"] .lt-search { border-color: rgba(12,12,17,.18); background: #fff; }
  </style>
"""


def page(path: str, title: str, desc: str, jsonld: list[dict], body: str, og_type: str = "website", extra: str = "", image_alt: str = "LinguaTomo, learn Japanese with Leo") -> None:
    html = head(title, desc, path, jsonld, EXTRA_STYLE + extra, og_type, image_alt=image_alt) + body + footer()
    target = SITE / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(html, encoding="utf-8")
    print("wrote", path, len(html))


def breadcrumb(path: str, crumbs: list[tuple[str, str]]) -> dict:
    items = []
    for i, (name, url) in enumerate(crumbs):
        entry = {"@type": "ListItem", "position": i + 1, "name": name}
        if i < len(crumbs) - 1:
            entry["item"] = f"https://astraiva.app/{url}"
        items.append(entry)
    return {
        "@context": "https://schema.org",
        "@type": "BreadcrumbList",
        "@id": f"https://astraiva.app/{path}#breadcrumb",
        "itemListElement": items,
    }


def faq_ld(path: str, faqs: list[tuple[str, str]]) -> dict:
    return {
        "@context": "https://schema.org",
        "@type": "FAQPage",
        "@id": f"https://astraiva.app/{path}#faq",
        "mainEntity": [
            {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}}
            for q, a in faqs
        ],
    }


def article_ld(path: str, headline: str, desc: str, date: str = "2026-12-30") -> dict:
    return {
        "@context": "https://schema.org",
        "@type": "Article",
        "@id": f"https://astraiva.app/{path}#article",
        "headline": headline,
        "description": desc,
        "datePublished": date,
        "dateModified": date,
        "inLanguage": "en",
        "author": {"@id": "https://astraiva.app/#founder"},
        "publisher": {"@id": "https://astraiva.app/#organization"},
        "mainEntityOfPage": f"https://astraiva.app/{path}",
    }


def faq_html(faqs: list[tuple[str, str]]) -> str:
    out = []
    for q, a in faqs:
        out.append(f'          <h3>{q}</h3>\n          <p>{a}</p>')
    return "\n".join(out)


# ---------------------------------------------------------------------------
# Product page
# ---------------------------------------------------------------------------


def build_product() -> None:
    path = "apps/linguatomo.html"
    title = "LinguaTomo: Learn Japanese with Leo, Free and Offline | Astraiva"
    desc = "LinguaTomo is a warm, offline-first Japanese learning app with 1,500+ words, hiragana, katakana and kanji writing practice, 828 grammar points and FSRS spaced repetition. Free core course, no ads, no tracking; optional Plus."
    faqs = [
        ("Is LinguaTomo free?", "Yes. The full core course is free: 1,575 words across five tiers, hiragana, katakana, 241 curated kanji, 828 grammar points, writing studio, spaced repetition, lessons, weekly challenges, achievements, the Nest, postcards and seasonal stories. There are no ads and no tracking SDKs. Optional LinguaTomo Plus adds unlimited Snap &amp; Grade photo checks, cloud backup and sync, and a supporter badge. Free learners get 3 photo checks a day."),
        ("What does LinguaTomo Plus cost?", "Plus is available as a yearly plan at EUR 24.99 with a 7-day free trial for new customers, a monthly plan at EUR 3.99, or a one-time lifetime purchase at EUR 49.99. These are base prices before tax. Google Play shows the exact price in your local currency, including applicable tax, before you confirm. You can cancel a subscription any time in Google Play."),
        ("Does LinguaTomo work offline?", "Yes. The whole core course, including lessons, writing practice and spaced repetition, runs on your device without an internet connection. Only the optional account and playback of text-to-speech voices that are not installed on the device need the network, and Plus cloud sync needs the internet when it runs."),
        ("Does LinguaTomo use native-speaker audio?", "Not yet. Pronunciation uses your device's Japanese text-to-speech voice, which varies by phone and browser. Native-speaker recordings are planned. Every word also shows romaji and a context sentence, so a silent voice never blocks a lesson."),
        ("Is my learning data private?", "Yes. Progress lives on your device. There are no advertising or analytics SDKs. An account is optional, used only for Plus backup and sync. Deleting your cloud data is available in the app under Account &amp; Sync."),
        ("Which platforms does LinguaTomo run on?", "Android and the web today. The web app runs in Chrome, Edge and other modern browsers. An iOS build is in development."),
        ("How many Japanese words and kanji does LinguaTomo teach?", "1,575 words across five tiers from Starter to Expert, 46 hiragana, 46 katakana, and 241 curated kanji covering N5, N4 and N3 core sets. The kanji sets are curated cores, not the complete Joyo list, and JLPT labels are study references rather than official certificates."),
    ]
    jsonld = [
        {
            "@context": "https://schema.org",
            "@type": "SoftwareApplication",
            "@id": "https://astraiva.app/apps/linguatomo.html#software",
            "name": "LinguaTomo",
            "url": "https://astraiva.app/apps/linguatomo.html",
            "softwareVersion": "1.20.6",
            "applicationCategory": "EducationalApplication",
            "operatingSystem": "Android, Web",
            "description": "A warm, offline-first Japanese learning app with 1,575 words, kana and kanji writing practice, 828 grammar points from N5 to N1 and FSRS spaced repetition. Free core course with no ads, optional Plus.",
            "downloadUrl": PLAY,
            "installUrl": PLAY,
            "offers": [
                {"@type": "Offer", "name": "Free core course", "price": "0", "priceCurrency": "EUR"},
                {"@type": "Offer", "name": "LinguaTomo Plus yearly (7-day free trial)", "price": "24.99", "priceCurrency": "EUR"},
                {"@type": "Offer", "name": "LinguaTomo Plus monthly", "price": "3.99", "priceCurrency": "EUR"},
                {"@type": "Offer", "name": "LinguaTomo Plus lifetime", "price": "49.99", "priceCurrency": "EUR"},
            ],
            "featureList": [
                "1,575 words across 5 tiers with context sentences",
                "46 hiragana, 46 katakana and 241 curated kanji with graded writing practice",
                "828 grammar points from N5 to N1 with examples",
                "FSRS spaced repetition with 90% desired retention",
                "Listen-first quizzes with device Japanese text-to-speech and typed romaji recall",
                "Japan Exam Path with 7 checkpoints from zero and speaking practice",
                "Snap & Grade photo handwriting check on Android (3 free a day, unlimited with Plus)",
                "Immersive reader for pasting Japanese text",
                "Weekly challenges, 85 achievements, the Nest, postcards and seasonal stories",
                "Offline-first, no ads, no tracking SDKs",
            ],
            "publisher": {"@id": "https://astraiva.app/#organization"},
        },
        breadcrumb(path, [("Astraiva", ""), ("LinguaTomo", "")]),
        faq_ld(path, faqs),
    ]
    body = f"""
    <section class="legal-hero">
      <div class="container">
        <div class="legal-hero-inner">
          <p class="section-label">App · Flutter</p>
          <h1>LinguaTomo</h1>
          <p>Learn Japanese with Leo. Warm, free at heart, and built to work offline.</p>
          <div class="legal-meta">
            <span>Status: Live · Free core · Optional Plus</span>
            <span>Android and Web · iOS in progress</span>
          </div>
        </div>
      </div>
    </section>

    <section class="legal-body">
      <div class="container">
        <figure class="qm-shot">
          <img src="../assets/img/linguatomo-art.webp" alt="LinguaTomo, learn Japanese with Leo the Norwegian Forest Cat" width="1280" height="720" loading="eager">
        </figure>

        <div class="legal-prose">
          <h2>A calmer way to learn Japanese</h2>
          <p>
            LinguaTomo is an offline-first Japanese course for Android and the web, with a Norwegian Forest
            Cat called Leo keeping you company. It starts from your first hiragana stroke and goes through
            JLPT N1 grammar, with 1,575 words, kana and kanji writing practice, spaced repetition and gentle
            cultural stories in one calm app.
          </p>
          <p>
            The full core course is free forever, with no ads, no analytics or tracking SDKs, and no data
            selling. An optional membership, LinguaTomo Plus, adds unlimited photo handwriting checks, cloud
            backup and a supporter badge for learners who want to support development.
          </p>

          <div class="legal-callout">
            <p>
              <strong>Try it now:</strong> install the Android app from Google Play or open the free web app
              in your browser. Both include the full core course.
            </p>
            <p style="margin-top: 14px;">
              <a class="btn btn-primary" href="{PLAY}" target="_blank" rel="noopener">Get it on Google Play</a>
              <a class="btn btn-ghost" href="{WEB}" target="_blank" rel="noopener">Try the web app</a>
              <a class="btn btn-ghost" href="../tools/hiragana-katakana-trainer.html">Free kana trainer</a>
              <a class="btn btn-ghost" href="{PRIVACY}">Privacy policy</a>
              <a class="btn btn-ghost" href="https://ko-fi.com/jadax" target="_blank" rel="noopener">Support on Ko-fi</a>
            </p>
          </div>

          <h2>What you can learn</h2>
          <div class="lt-grid">
            <div class="lt-card"><h3>Japan Exam Path</h3><p>A 7-checkpoint route from zero: hiragana, katakana, first 20 words, first grammar ideas, speaking out loud, writing and a 10-word check. Honest notes on JLPT N5, JLPT N4 and JFT-Basic for work in Japan later.</p></div>
            <div class="lt-card"><h3>Speaking practice</h3><p>Listen to a short exchange, repeat it out loud and self-check. Speaking is not tested by the JLPT, so it sits beside exam preparation for real conversation.</p></div>
            <div class="lt-card"><h3>1,575 words, 5 tiers</h3><p>Starter to Expert, organised across 8 everyday themes, with context sentences for beginner words and a lesson path that builds up gently.</p></div>
            <div class="lt-card"><h3>Hiragana, katakana, kanji</h3><p>46 hiragana and 46 katakana, plus 241 curated kanji (N5, N4 and N3 core sets) with readings, meanings and example words.</p></div>
            <div class="lt-card"><h3>828 grammar points</h3><p>Clear N5 to N1 explanations with example sentences, backed by an attributed open grammar corpus.</p></div>
            <div class="lt-card"><h3>Writing studio</h3><p>Trace the coloured guide, copy with a faint guide, then write from memory. Works for kana and kanji, on screen or with Snap &amp; Grade.</p></div>
            <div class="lt-card"><h3>Spaced repetition</h3><p>FSRS scheduling at 90% desired retention brings words, grammar and kanji back right before they fade, with no punishment for a missed day.</p></div>
            <div class="lt-card"><h3>Listen-first quizzes</h3><p>Hear a word using your device's Japanese voice, pick the meaning, and later type the romaji from memory. Every answer has a context sentence.</p></div>
          </div>

          <h2>Screens</h2>
          <div class="lt-shots">
            <figure><img src="../assets/img/linguatomo/home.webp" alt="LinguaTomo dashboard with Leo the cat by the fireside" width="540" height="960" loading="lazy"><figcaption>Your Nest and daily plan</figcaption></figure>
            <figure><img src="../assets/img/linguatomo/word.webp" alt="A Japanese word lesson question in LinguaTomo" width="540" height="960" loading="lazy"><figcaption>Word lessons with context</figcaption></figure>
            <figure><img src="../assets/img/linguatomo/write.webp" alt="Hiragana writing practice canvas in LinguaTomo" width="540" height="960" loading="lazy"><figcaption>Trace, copy, memory</figcaption></figure>
            <figure><img src="../assets/img/linguatomo/snap.webp" alt="Snap and Grade photo handwriting check in LinguaTomo" width="540" height="960" loading="lazy"><figcaption>Snap &amp; Grade on paper</figcaption></figure>
            <figure><img src="../assets/img/linguatomo/learn.webp" alt="LinguaTomo learning library with word route, reader and grammar" width="540" height="960" loading="lazy"><figcaption>Your learning library</figcaption></figure>
            <figure><img src="../assets/img/linguatomo/passport.webp" alt="LinguaTomo Proficiency Passport skill evidence screen" width="540" height="960" loading="lazy"><figcaption>Proficiency Passport</figcaption></figure>
          </div>

          <h2>How a day with LinguaTomo looks</h2>
          <ol class="lt-steps">
            <li><strong>Follow the Japan Exam Path or start with a five-word lesson.</strong> The path shows one next checkpoint, and Leo introduces each word with a picture, reading and context sentence before a listen-first question.</li>
            <li><strong>Practise writing.</strong> Spend two minutes in the writing studio: trace a kana, copy it faintly, then write it from memory. Or write on paper and use Snap &amp; Grade to check recognition and balance.</li>
            <li><strong>Let spaced repetition do the remembering.</strong> Words, grammar and kanji return through the Memory Garden exactly when you are about to forget them.</li>
            <li><strong>Come back tomorrow.</strong> Keep a gentle streak, earn a postcard, read a seasonal story, or try the weekly challenge. There are no timers in Comfort mode and no penalty for a missed day.</li>
          </ol>

          <h2>Free vs LinguaTomo Plus</h2>
          <table class="lt-price">
            <thead><tr><th>What you get</th><th>Free</th><th>LinguaTomo Plus</th></tr></thead>
            <tbody>
              <tr><td>The full core course: 1,575 words, kana, kanji, 828 grammar points, lessons, spaced repetition, challenges, Nest and stories</td><td>Yes, free forever</td><td>Yes</td></tr>
              <tr><td>Offline learning, no ads, no tracking SDKs</td><td>Yes</td><td>Yes</td></tr>
              <tr><td>Snap &amp; Grade photo handwriting check</td><td>3 a day</td><td>Unlimited</td></tr>
              <tr><td>Cloud backup and sync across devices (optional account)</td><td>No</td><td>Yes</td></tr>
              <tr><td>Plus supporter badge on your Passport</td><td>No</td><td>Yes</td></tr>
              <tr><td>Price</td><td>EUR 0</td><td>EUR 24.99 a year with a 7-day free trial for new customers, EUR 3.99 a month, or EUR 49.99 once. Base prices before tax; Google Play shows your local price including applicable tax before you pay.</td></tr>
            </tbody>
          </table>
          <p>
            Plus never locks lessons, never expires progress and can be cancelled at any time in Google Play.
            Purchases are handled by Google Play. You can restore a purchase from the Plus page in the app.
          </p>

          <h2>What is not in LinguaTomo yet</h2>
          <ul>
            <li>Audio uses your device's Japanese text-to-speech voice. Native-speaker recordings are not included yet and voice quality varies by device.</li>
            <li>There is no speech recognition or live conversation partner yet. Speaking practice is listen-and-repeat with self-check, not pronunciation scoring.</li>
            <li>There are no full JLPT mock exams or graded readers yet.</li>
            <li>The kanji sets are curated N5, N4 and N3 cores, not the complete Joyo list.</li>
            <li>Occasional photo handwriting checks only run in the Android and iOS apps, not in the browser.</li>
            <li>An iOS build is in progress and signed iOS distribution is not live yet.</li>
          </ul>
          <p>
            We would rather tell you that here than have you discover it after installing. JLPT, CEFR and
            ILR labels in the app are study references, not official certificates or exact conversions.
          </p>

          <h2>Guides and free tools</h2>
          <ul>
            <li><a href="../guides/learn-hiragana-fast.html">How to learn hiragana in a week</a> with a day-by-day plan</li>
            <li><a href="../guides/learn-japanese-offline.html">How to learn Japanese offline</a> with free tools and a daily routine</li>
            <li><a href="../guides/jlpt-n5-vocabulary-list.html">JLPT N5 vocabulary list</a> with romaji and meanings</li>
            <li><a href="../tools/hiragana-katakana-trainer.html">Free hiragana and katakana trainer</a> that runs in your browser</li>
          </ul>

          <h2 id="faq">Questions</h2>
{faq_html(faqs)}

          <p class="form-note">
            Disclosure: LinguaTomo is made by Astraiva, the studio behind this page. The core course is free;
            the optional Plus membership supports its development.
          </p>
        </div>
      </div>
    </section>
"""
    page(path, title, desc, jsonld, body)


# ---------------------------------------------------------------------------
# Kana trainer tool
# ---------------------------------------------------------------------------

HIRAGANA = [
    ("あ", "a"), ("い", "i"), ("う", "u"), ("え", "e"), ("お", "o"),
    ("か", "ka"), ("き", "ki"), ("く", "ku"), ("け", "ke"), ("こ", "ko"),
    ("さ", "sa"), ("し", "shi"), ("す", "su"), ("せ", "se"), ("そ", "so"),
    ("た", "ta"), ("ち", "chi"), ("つ", "tsu"), ("て", "te"), ("と", "to"),
    ("な", "na"), ("に", "ni"), ("ぬ", "nu"), ("ね", "ne"), ("の", "no"),
    ("は", "ha"), ("ひ", "hi"), ("ふ", "fu"), ("へ", "he"), ("ほ", "ho"),
    ("ま", "ma"), ("み", "mi"), ("む", "mu"), ("め", "me"), ("も", "mo"),
    ("や", "ya"), ("ゆ", "yu"), ("よ", "yo"),
    ("ら", "ra"), ("り", "ri"), ("る", "ru"), ("れ", "re"), ("ろ", "ro"),
    ("わ", "wa"), ("を", "wo"), ("ん", "n"),
]
KATAKANA = [
    ("ア", "a"), ("イ", "i"), ("ウ", "u"), ("エ", "e"), ("オ", "o"),
    ("カ", "ka"), ("キ", "ki"), ("ク", "ku"), ("ケ", "ke"), ("コ", "ko"),
    ("サ", "sa"), ("シ", "shi"), ("ス", "su"), ("セ", "se"), ("ソ", "so"),
    ("タ", "ta"), ("チ", "chi"), ("ツ", "tsu"), ("テ", "te"), ("ト", "to"),
    ("ナ", "na"), ("ニ", "ni"), ("ヌ", "nu"), ("ネ", "ne"), ("ノ", "no"),
    ("ハ", "ha"), ("ヒ", "hi"), ("フ", "fu"), ("ヘ", "he"), ("ホ", "ho"),
    ("マ", "ma"), ("ミ", "mi"), ("ム", "mu"), ("メ", "me"), ("モ", "mo"),
    ("ヤ", "ya"), ("ユ", "yu"), ("ヨ", "yo"),
    ("ラ", "ra"), ("リ", "ri"), ("ル", "ru"), ("レ", "re"), ("ロ", "ro"),
    ("ワ", "wa"), ("ヲ", "wo"), ("ン", "n"),
]


def build_kana_tool() -> None:
    path = "tools/hiragana-katakana-trainer.html"
    title = "Hiragana and Katakana Trainer: Free Kana Quiz | Astraiva"
    desc = "Practise hiragana and katakana in your browser with a free kana chart, instant quiz and optional Japanese voice. No signup, no upload, works on phone and desktop."
    faqs = [
        ("Is this hiragana and katakana trainer free?", "Yes. The trainer runs entirely in your browser, needs no account, and stores your best quiz streak only in this browser's local storage. It is a free tool from Astraiva, the studio behind the LinguaTomo Japanese learning app."),
        ("Does the trainer work on a phone?", "Yes. The kana chart and quiz are designed for phone screens first and also work on tablets and desktop."),
        ("Does it play Japanese pronunciation?", "When your browser has a Japanese speech voice installed, tap any kana in the chart to hear it. Voice quality depends on your device and browser, and no audio is downloaded or uploaded."),
        ("How long does it take to learn hiragana?", "Most learners can recognise all 46 basic hiragana in about a week of 10 to 15 minute daily practice, and katakana in another week. Writing them from memory takes longer, which is why LinguaTomo includes a trace, copy and memory writing studio."),
        ("Is the romaji reading shown always correct?", "The trainer uses standard Hepburn-style readings. A few kana (such as を, へ and は) change sound when used as particles in a sentence, which the chart notes."),
        ("Where can I practise writing kana, not just reading?", "LinguaTomo is a free Japanese learning app with a writing studio for hiragana, katakana and kanji, photo handwriting checks and spaced repetition. It is available on Google Play and as a web app."),
    ]
    jsonld = [
        {
            "@context": "https://schema.org",
            "@type": "WebApplication",
            "@id": "https://astraiva.app/tools/hiragana-katakana-trainer.html#app",
            "name": "Hiragana and Katakana Trainer",
            "url": "https://astraiva.app/tools/hiragana-katakana-trainer.html",
            "applicationCategory": "EducationalApplication",
            "operatingSystem": "Any modern browser",
            "browserRequirements": "Requires JavaScript",
            "description": "Free browser trainer for hiragana and katakana with a full chart, instant multiple-choice quiz and optional Japanese pronunciation.",
            "offers": {"@type": "Offer", "price": "0", "priceCurrency": "EUR"},
            "publisher": ORG,
        },
        breadcrumb(path, [("Astraiva", ""), ("Tools", ""), ("Hiragana and Katakana Trainer", "")]),
        faq_ld(path, faqs),
    ]
    hira_json = json.dumps(HIRAGANA, ensure_ascii=False)
    kata_json = json.dumps(KATAKANA, ensure_ascii=False)
    extra = """  <style>
    .kt-wrap { max-width: 860px; margin: 0 auto; }
    .kt-panel { background: rgba(255,255,255,.04); border: 1px solid rgba(255,255,255,.10); border-radius: 20px; padding: 18px; margin: 16px 0; }
    [data-theme="light"] .kt-panel { background: #fff; border-color: rgba(12,12,17,.10); }
    .kt-tabs { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 12px; }
    .kt-tab { border: 1px solid rgba(255,255,255,.18); background: transparent; color: inherit; padding: 8px 16px; border-radius: 999px; font: inherit; font-weight: 700; cursor: pointer; }
    [data-theme="light"] .kt-tab { border-color: rgba(12,12,17,.18); }
    .kt-tab[aria-pressed="true"] { background: #e8604c; border-color: #e8604c; color: #fff; }
    .kt-chart { display: grid; grid-template-columns: repeat(auto-fill, minmax(74px, 1fr)); gap: 8px; }
    .kt-cell { position: relative; border: 1px solid rgba(255,255,255,.12); border-radius: 14px; background: rgba(255,255,255,.03); color: inherit; font: inherit; cursor: pointer; padding: 8px 4px 6px; text-align: center; min-height: 74px; }
    [data-theme="light"] .kt-cell { background: #fff; border-color: rgba(12,12,17,.12); }
    .kt-cell:hover, .kt-cell:focus-visible { border-color: #e8604c; outline: none; }
    .kt-kana { display: block; font-size: 34px; line-height: 1.05; font-weight: 600; }
    .kt-romaji { display: block; font-size: 12px; opacity: .72; margin-top: 3px; min-height: 14px; }
    .kt-chart.kt-hide-romaji .kt-romaji { visibility: hidden; }
    .kt-controls { display: flex; flex-wrap: wrap; gap: 14px; align-items: center; margin-top: 12px; font-size: .92rem; }
    .kt-controls label { display: flex; gap: 6px; align-items: center; cursor: pointer; }
    .kt-quiz-top { display: flex; justify-content: space-between; gap: 10px; flex-wrap: wrap; font-weight: 700; font-size: .95rem; }
    .kt-prompt { font-size: 92px; line-height: 1.1; text-align: center; margin: 10px 0 4px; font-weight: 600; }
    .kt-question { text-align: center; opacity: .85; margin-bottom: 14px; }
    .kt-options { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
    .kt-option { padding: 14px 10px; border-radius: 14px; border: 1px solid rgba(255,255,255,.18); background: rgba(255,255,255,.03); color: inherit; font: inherit; font-size: 1.08rem; font-weight: 700; cursor: pointer; }
    [data-theme="light"] .kt-option { border-color: rgba(12,12,17,.18); background: #fff; }
    .kt-option:hover:not(:disabled), .kt-option:focus-visible { border-color: #e8604c; outline: none; }
    .kt-option.kt-correct { border-color: #4f9c63; background: rgba(79,156,99,.18); }
    .kt-option.kt-wrong { border-color: #d9534f; background: rgba(217,83,79,.18); }
    .kt-option:disabled { cursor: default; opacity: .85; }
    .kt-feedback { min-height: 26px; margin: 12px 0 4px; font-weight: 700; text-align: center; }
    .kt-actions { display: flex; gap: 10px; flex-wrap: wrap; justify-content: center; margin-top: 8px; }
    .kt-btn { padding: 11px 20px; border-radius: 999px; border: 0; background: #e8604c; color: #fff; font: inherit; font-weight: 700; cursor: pointer; }
    .kt-btn-ghost { background: transparent; color: inherit; border: 1px solid rgba(255,255,255,.22); }
    [data-theme="light"] .kt-btn-ghost { border-color: rgba(12,12,17,.22); }
    .kt-note { font-size: .86rem; opacity: .78; margin-top: 10px; }
    .kt-best { font-weight: 700; color: #ffb28f; }
    [data-theme="light"] .kt-best { color: #c0442f; }
    @media (prefers-reduced-motion: reduce) { .kt-cell, .kt-option { transition: none; } }
  </style>"""
    body = f"""
    <section class="legal-hero">
      <div class="container">
        <div class="legal-hero-inner">
          <p class="section-label">Free tool · Browser</p>
          <h1>Hiragana and Katakana Trainer</h1>
          <p>Learn the two Japanese syllabaries with a full chart and an instant quiz. No signup, no upload, works on phone and desktop.</p>
          <div class="legal-meta">
            <span>Free · No account · Stored only in this browser</span>
            <span>46 hiragana · 46 katakana</span>
          </div>
        </div>
      </div>
    </section>

    <section class="legal-body">
      <div class="container">
        <div class="kt-wrap">

          <div class="kt-panel">
            <h2 style="margin-top:0;">Quiz yourself</h2>
            <div class="kt-tabs" role="group" aria-label="Choose a kana set">
              <button class="kt-tab" type="button" data-set="hiragana" aria-pressed="true">Hiragana</button>
              <button class="kt-tab" type="button" data-set="katakana" aria-pressed="false">Katakana</button>
              <button class="kt-tab" type="button" data-set="both" aria-pressed="false">Both</button>
            </div>
            <div class="kt-quiz-top">
              <span id="kt-score">Score: 0 of 0</span>
              <span>Streak: <span id="kt-streak">0</span> · Best: <span class="kt-best" id="kt-best">0</span></span>
            </div>
            <div class="kt-prompt" id="kt-prompt" aria-live="polite">あ</div>
            <p class="kt-question">Which reading is this?</p>
            <div class="kt-options" id="kt-options"></div>
            <div class="kt-feedback" id="kt-feedback" aria-live="polite"></div>
            <div class="kt-actions">
              <button class="kt-btn" type="button" id="kt-next">Next kana</button>
              <button class="kt-btn kt-btn-ghost" type="button" id="kt-reset">Reset score</button>
            </div>
            <p class="kt-note">Wrong answers appear again sooner so you get another go. The best streak is saved on this device only.</p>
          </div>

          <div class="kt-panel">
            <h2 style="margin-top:0;">Full kana chart</h2>
            <div class="kt-tabs" role="group" aria-label="Choose a chart set">
              <button class="kt-tab" type="button" data-chart="hiragana" aria-pressed="true">Hiragana</button>
              <button class="kt-tab" type="button" data-chart="katakana" aria-pressed="false">Katakana</button>
              <button class="kt-tab" type="button" data-chart="both" aria-pressed="false">Both</button>
            </div>
            <div class="kt-chart" id="kt-chart"></div>
            <div class="kt-controls">
              <label><input type="checkbox" id="kt-toggle-romaji" checked> Show romaji</label>
              <span class="kt-note" id="kt-voice-note">Tap a kana to hear it when your device has a Japanese voice.</span>
            </div>
            <p class="kt-note">Notes: を is usually read “o” as a particle, へ “e” as a particle, and は “wa” as a particle. ん is a standalone nasal sound. Katakana ヲ is rare in modern text.</p>
          </div>

          <div class="legal-callout">
            <p>
              <strong>Want to write kana, not just read them?</strong> LinguaTomo is a free Japanese learning
              app with a writing studio for hiragana, katakana and kanji, photo handwriting checks, 1,575
              words with spaced repetition and 828 grammar points. The core course is free, works offline
              and has no ads.
            </p>
            <p style="margin-top: 14px;">
              <a class="btn btn-primary" href="{PLAY}" target="_blank" rel="noopener">Get LinguaTomo on Google Play</a>
              <a class="btn btn-ghost" href="{WEB}" target="_blank" rel="noopener">Try the web app</a>
              <a class="btn btn-ghost" href="../guides/learn-hiragana-fast.html">Read: learn hiragana in a week</a>
            </p>
          </div>

          <div class="legal-prose">
            <h2 id="faq">Questions</h2>
{faq_html(faqs)}
            <p class="form-note">Disclosure: this free trainer is made by Astraiva, the studio behind the LinguaTomo app.</p>
          </div>

        </div>
      </div>
    </section>

    <script>
    (function () {{
      var HIRAGANA = {hira_json};
      var KATAKANA = {kata_json};
      var set = "hiragana";
      var chartSet = "hiragana";
      var score = 0, total = 0, streak = 0;
      var best = 0;
      try {{ best = parseInt(localStorage.getItem("astraiva-kana-best") || "0", 10) || 0; }} catch (e) {{}}
      var current = null;
      var answered = false;
      var misses = [];

      var promptEl = document.getElementById("kt-prompt");
      var optionsEl = document.getElementById("kt-options");
      var feedbackEl = document.getElementById("kt-feedback");
      var scoreEl = document.getElementById("kt-score");
      var streakEl = document.getElementById("kt-streak");
      var bestEl = document.getElementById("kt-best");
      var chartEl = document.getElementById("kt-chart");

      function pool() {{
        if (set === "both") return HIRAGANA.concat(KATAKANA);
        return set === "katakana" ? KATAKANA : HIRAGANA;
      }}

      function renderScore() {{
        scoreEl.textContent = "Score: " + score + " of " + total;
        streakEl.textContent = String(streak);
        bestEl.textContent = String(best);
      }}

      function shuffled(list) {{
        var a = list.slice();
        for (var i = a.length - 1; i > 0; i--) {{
          var j = Math.floor(Math.random() * (i + 1));
          var t = a[i]; a[i] = a[j]; a[j] = t;
        }}
        return a;
      }}

      function pickQuestion() {{
        var all = pool();
        var source = misses.length && Math.random() < 0.35 ? misses : all;
        current = source[Math.floor(Math.random() * source.length)];
        answered = false;
        promptEl.textContent = current[0];
        feedbackEl.textContent = "";
        var wrongs = shuffled(all.filter(function (k) {{ return k[1] !== current[1]; }}));
        var seen = {{}};
        seen[current[1]] = true;
        var options = [current[1]];
        for (var i = 0; i < wrongs.length && options.length < 4; i++) {{
          if (!seen[wrongs[i][1]]) {{ seen[wrongs[i][1]] = true; options.push(wrongs[i][1]); }}
        }}
        options = shuffled(options);
        optionsEl.innerHTML = "";
        options.forEach(function (label) {{
          var b = document.createElement("button");
          b.type = "button";
          b.className = "kt-option";
          b.textContent = label;
          b.addEventListener("click", function () {{ choose(b, label); }});
          optionsEl.appendChild(b);
        }});
      }}

      function choose(button, label) {{
        if (answered || !current) return;
        answered = true;
        total += 1;
        var ok = label === current[1];
        var kids = optionsEl.querySelectorAll(".kt-option");
        for (var i = 0; i < kids.length; i++) {{
          kids[i].disabled = true;
          if (kids[i].textContent === current[1]) kids[i].classList.add("kt-correct");
        }}
        if (ok) {{
          score += 1;
          streak += 1;
          feedbackEl.textContent = "Correct! " + current[0] + " = " + current[1];
          if (streak > best) {{
            best = streak;
            try {{ localStorage.setItem("astraiva-kana-best", String(best)); }} catch (e) {{}}
          }}
          speak(current[0]);
        }} else {{
          streak = 0;
          button.classList.add("kt-wrong");
          feedbackEl.textContent = "Not quite. " + current[0] + " = " + current[1];
          misses = misses.filter(function (m) {{ return m[0] !== current[0]; }});
          misses.push(current);
        }}
        renderScore();
      }}

      function speak(text) {{
        try {{
          if (!("speechSynthesis" in window)) return;
          window.speechSynthesis.cancel();
          var u = new SpeechSynthesisUtterance(text);
          u.lang = "ja-JP";
          u.rate = 0.8;
          window.speechSynthesis.speak(u);
        }} catch (e) {{}}
      }}

      function renderChart() {{
        var items = chartSet === "both" ? HIRAGANA.concat(KATAKANA) : (chartSet === "katakana" ? KATAKANA : HIRAGANA);
        chartEl.innerHTML = "";
        items.forEach(function (k) {{
          var b = document.createElement("button");
          b.type = "button";
          b.className = "kt-cell";
          b.setAttribute("aria-label", k[0] + " " + k[1]);
          b.innerHTML = '<span class="kt-kana"></span><span class="kt-romaji"></span>';
          b.querySelector(".kt-kana").textContent = k[0];
          b.querySelector(".kt-romaji").textContent = k[1];
          b.addEventListener("click", function () {{ speak(k[0]); }});
          chartEl.appendChild(b);
        }});
      }}

      var quizTabs = document.querySelectorAll("[data-set]");
      for (var i = 0; i < quizTabs.length; i++) {{
        quizTabs[i].addEventListener("click", function (ev) {{
          set = ev.currentTarget.getAttribute("data-set");
          for (var j = 0; j < quizTabs.length; j++) quizTabs[j].setAttribute("aria-pressed", quizTabs[j] === ev.currentTarget ? "true" : "false");
          misses = [];
          pickQuestion();
        }});
      }}
      var chartTabs = document.querySelectorAll("[data-chart]");
      for (var k = 0; k < chartTabs.length; k++) {{
        chartTabs[k].addEventListener("click", function (ev) {{
          chartSet = ev.currentTarget.getAttribute("data-chart");
          for (var j = 0; j < chartTabs.length; j++) chartTabs[j].setAttribute("aria-pressed", chartTabs[j] === ev.currentTarget ? "true" : "false");
          renderChart();
        }});
      }}
      document.getElementById("kt-next").addEventListener("click", pickQuestion);
      document.getElementById("kt-reset").addEventListener("click", function () {{
        score = 0; total = 0; streak = 0; misses = [];
        renderScore(); pickQuestion();
      }});
      document.getElementById("kt-toggle-romaji").addEventListener("change", function (ev) {{
        chartEl.classList.toggle("kt-hide-romaji", !ev.target.checked);
      }});
      if (!("speechSynthesis" in window)) {{
        document.getElementById("kt-voice-note").textContent = "This browser does not offer speech; the chart and quiz still work.";
      }}
      renderScore();
      renderChart();
      pickQuestion();
    }})();
    </script>
"""
    page(path, title, desc, jsonld, body, og_type="website", extra=extra)


# ---------------------------------------------------------------------------
# Guides
# ---------------------------------------------------------------------------


def build_hiragana_guide() -> None:
    path = "guides/learn-hiragana-fast.html"
    title = "How to Learn Hiragana in a Week: A Free Day-by-Day Plan"
    desc = "A practical 7-day plan to learn all 46 hiragana with recall practice, writing strokes and common-confusion drills. Free kana trainer and app included."
    faqs = [
        ("How long does it take to learn hiragana?", "Most learners can recognise all 46 basic hiragana in about a week of 10 to 15 minutes a day. Writing them from memory takes one or two weeks more, and reading them at speed takes a few weeks of practice with real words."),
        ("Should I learn hiragana or katakana first?", "Learn hiragana first because most beginner vocabulary and grammar notes use it. Start katakana a week or two later, and keep both in rotation; katakana is used for loanwords and names."),
        ("What is the fastest way to memorise hiragana?", "Practise recall, not re-reading. Cover the chart, see one character, say its sound before checking. Pair each character with a real word and write it in strokes. Ten minutes of recall beats an hour of looking at a chart."),
        ("Do I need to learn stroke order?", "Stroke order makes hiragana easier to write smoothly and recognise. You do not need to obsess over it, but learning the standard order from the start prevents bad habits."),
        ("Is there a free app to learn hiragana?", "Yes. LinguaTomo has a free hiragana and katakana studio with a trace, copy and memory writing canvas, a kana quiz and spaced repetition. The browser kana trainer on this site is a quick way to test recognition for free."),
    ]
    jsonld = [
        article_ld(path, title, desc),
        breadcrumb(path, [("Astraiva", ""), ("Guides", ""), ("Learn Hiragana in a Week", "")]),
        faq_ld(path, faqs),
    ]
    body = f"""
    <section class="legal-hero">
      <div class="container">
        <div class="legal-hero-inner">
          <p class="section-label">Guide · Japanese for beginners</p>
          <h1>How to learn hiragana in a week</h1>
          <p>A calm, day-by-day plan to recognise and write all 46 basic hiragana. Ten to fifteen minutes a day is enough.</p>
          <div class="legal-meta">
            <span>Updated 30 December 2026</span>
            <span>10 to 15 minutes a day</span>
          </div>
        </div>
      </div>
    </section>

    <section class="legal-body">
      <div class="container">
        <div class="legal-prose">

          <p>
            Hiragana is the first alphabet most Japanese learners meet. There are 46 basic characters, each
            representing one sound, and almost everything written for beginners uses them. The good news:
            you do not need talent, a textbook or a subscription. You need a week of short daily sessions
            built around <strong>recall</strong> and a little writing.
          </p>

          <h2>Before day one: how kana are organised</h2>
          <p>
            Hiragana are arranged in a grid called <em>gojūon</em>, in rows by consonant sound:
          </p>
          <ul>
            <li><strong>Vowels:</strong> あ a, い i, う u, え e, お o</li>
            <li><strong>K row:</strong> か ka, き ki, く ku, け ke, こ ko</li>
            <li><strong>S row:</strong> さ sa, し shi, す su, せ se, そ so</li>
            <li><strong>T row:</strong> た ta, ち chi, つ tsu, て te, と to</li>
            <li><strong>N row:</strong> な na, に ni, ぬ nu, ね ne, の no</li>
            <li><strong>H row:</strong> は ha, ひ hi, ふ fu, へ he, ほ ho</li>
            <li><strong>M row:</strong> ま ma, み mi, む mu, め me, も mo</li>
            <li><strong>Y row:</strong> や ya, ゆ yu, よ yo</li>
            <li><strong>R row:</strong> ら ra, り ri, る ru, れ re, ろ ro</li>
            <li><strong>W row and N:</strong> わ wa, を wo, ん n</li>
          </ul>
          <p>
            Rows are groups of five, so a week of 6 to 7 characters a day covers everything. You do not have
            to learn them in this order, but going row by row makes the sound pattern obvious.
          </p>

          <h2>The 7-day plan</h2>
          <ol class="lt-steps">
            <li><strong>Day 1: vowels and K row.</strong> Say each sound aloud, then write each character five times in stroke order. Finish with a 10-question recall quiz. Target: あいうえお かきくけこ.</li>
            <li><strong>Day 2: S row and T row.</strong> Review yesterday's 10 first, without looking, then learn さしすせそ and たちつてと. Notice the sound changes: し is “shi”, ち is “chi”, つ is “tsu”.</li>
            <li><strong>Day 3: N row and H row.</strong> Review days 1 and 2, then learn なにぬねの and はひふへほ. Write ふ slowly; it is a common trip-up character.</li>
            <li><strong>Day 4: M row and Y row.</strong> Review everything so far. Learn まみむめも and やゆよ. Y row has only three characters; use the extra time to practise writing from memory.</li>
            <li><strong>Day 5: R row, W row and N.</strong> Finish the set: らりるれろ, わを, and ん. Then try a full 46-character recall quiz. Expect a few misses; that is normal.</li>
            <li><strong>Day 6: confusion day.</strong> Drill the pairs people mix up: ぬ/め, ね/れ/わ, る/ろ, は/ほ/ま, き/さ, し/つ, そ/ん. Use the timer-free quiz on the <a href="../tools/hiragana-katakana-trainer.html">kana trainer</a>.</li>
            <li><strong>Day 7: read real words.</strong> Read simple words you already know: ねこ (cat), いぬ (dog), そら (sky), やま (mountain), さかな (fish). Then write five of them from memory.</li>
          </ol>

          <h2>How to practise so it sticks</h2>
          <p>
            Re-reading a chart feels productive but does very little. The memory strengthens when you try to
            recall a character before seeing the answer. Three habits make the biggest difference:
          </p>
          <ul>
            <li><strong>Cover the romaji.</strong> See ぬ and say “nu” before checking. Every mistake you catch is a memory being built.</li>
            <li><strong>Write in strokes, not pictures.</strong> Learn the standard stroke order and say the sound while you write. The motion becomes a second cue for the sound.</li>
            <li><strong>Come back tomorrow.</strong> Short daily sessions beat weekend marathons. A spaced repetition app handles the timing for you.</li>
          </ul>

          <div class="legal-callout">
            <p>
              <strong>Practise right now:</strong> the free browser <a href="../tools/hiragana-katakana-trainer.html">hiragana and katakana trainer</a>
              gives you a full chart and an instant quiz with no signup.
            </p>
            <p style="margin-top: 14px;">
              <a class="btn btn-primary" href="../tools/hiragana-katakana-trainer.html">Open the kana trainer</a>
              <a class="btn btn-ghost" href="{PLAY}" target="_blank" rel="noopener">Get LinguaTomo on Google Play</a>
            </p>
          </div>

          <h2>Where LinguaTomo fits</h2>
          <p>
            LinguaTomo is a free Japanese learning app with a writing studio for all 46 hiragana, 46
            katakana and 241 curated kanji. Each character has a three-step practice loop: trace the coloured
            guide, copy it with a faint guide, then write it from memory. The app scores the shape and returns
            tricky characters for review, and the Snap &amp; Grade camera check can read handwriting on paper
            on Android. The core course is free, works offline and has no ads, with an optional Plus
            membership for unlimited photo checks and cloud backup.
          </p>

          <h2 id="faq">Questions</h2>
{faq_html(faqs)}

          <p class="form-note">
            Disclosure: LinguaTomo and the kana trainer are made by Astraiva, the studio behind this guide.
            The core course is free; the optional Plus membership supports development.
          </p>

        </div>
      </div>
    </section>
"""
    page(path, title, desc, jsonld, body, og_type="article", image_alt="Learn hiragana in a week")


def build_offline_guide() -> None:
    path = "guides/learn-japanese-offline.html"
    title = "How to Learn Japanese Offline: Free Apps, Tools and a Daily Plan"
    desc = "Learn Japanese offline on Android or your computer: which content to keep on device, a 20-minute daily routine for kana, vocabulary, grammar and listening, and the free tools to use."
    faqs = [
        ("Can you really learn Japanese offline?", "Yes. Kana, vocabulary, grammar, writing practice and spaced repetition all work without an internet connection when the content is installed on your device. You only miss live conversation, streaming video and new corrections from a teacher."),
        ("Which app works offline for Japanese?", "LinguaTomo is built offline-first: 1,575 words, 46 hiragana, 46 katakana, 241 kanji, 828 grammar points, lessons and spaced repetition all run on device. The Android app and the web app both work offline."),
        ("Is LinguaTomo free?", "The full core course is free forever with no ads and no tracking SDKs. An optional Plus membership adds unlimited photo handwriting checks, cloud backup and sync, and a supporter badge."),
        ("How do I get Japanese audio offline?", "LinguaTomo uses your device's built-in Japanese text-to-speech voice when one is installed. On many Android phones you can download the Japanese voice in system settings so it works offline. Voice quality depends on the device; native-speaker recordings are planned."),
        ("What is a good offline daily study routine?", "A 20-minute day: five minutes of spaced repetition, five minutes of a new word lesson, five minutes of writing practice, and five minutes reading a familiar text or grammar point. Routine beats length."),
    ]
    jsonld = [
        article_ld(path, title, desc),
        breadcrumb(path, [("Astraiva", ""), ("Guides", ""), ("Learn Japanese Offline", "")]),
        faq_ld(path, faqs),
    ]
    body = f"""
    <section class="legal-hero">
      <div class="container">
        <div class="legal-hero-inner">
          <p class="section-label">Guide · Offline learning</p>
          <h1>How to learn Japanese offline</h1>
          <p>On a plane, on a commute or without data: here is what to keep on your device and how to use twenty minutes a day.</p>
          <div class="legal-meta">
            <span>Updated 30 December 2026</span>
            <span>20-minute daily plan</span>
          </div>
        </div>
      </div>
    </section>

    <section class="legal-body">
      <div class="container">
        <div class="legal-prose">

          <p>
            Learning Japanese offline is entirely possible. Most of what makes early progress is
            self-contained: kana recognition, vocabulary, grammar explanations, writing practice and
            reviewing words at the right time. All of that can live on your phone. Here is how to set it up
            and what a good offline day looks like.
          </p>

          <h2>What you need on your device</h2>
          <div class="lt-grid">
            <div class="lt-card"><h3>Kana first</h3><p>Hiragana and katakana charts and practice. Print or save a chart, and use a writing canvas to build recognition through recall.</p></div>
            <div class="lt-card"><h3>A core vocabulary</h3><p>Start with 300 to 500 high-frequency words with example sentences. Breadth comes later.</p></div>
            <div class="lt-card"><h3>Basic grammar</h3><p>A sentence pattern explained with examples. Learn one pattern at a time and read examples aloud.</p></div>
            <div class="lt-card"><h3>A review schedule</h3><p>Spaced repetition is what turns “I saw it once” into “I know it”. FSRS apps work entirely offline.</p></div>
          </div>

          <h2>A 20-minute offline day</h2>
          <ol class="lt-steps">
            <li><strong>Five minutes of review.</strong> Open your spaced repetition queue first, while your head is fresh. Recall before revealing the answer.</li>
            <li><strong>Five minutes on new words.</strong> Take one short lesson. Say each word aloud, read its context sentence, then answer the quiz.</li>
            <li><strong>Five minutes of writing.</strong> Write three kana or one kanji from memory in a writing canvas or on paper, then check.</li>
            <li><strong>Five minutes of reading or grammar.</strong> Read a short familiar text or one grammar point with its examples. Highlight one thing to notice tomorrow.</li>
          </ol>

          <h2>Getting audio offline</h2>
          <p>
            Audio helps. LinguaTomo uses your phone's Japanese text-to-speech voice. On Android, open
            <em>Settings → System → Languages &amp; input → Text-to-speech output</em> and download the Japanese voice
            if it is not installed; it then works without an internet connection. Voice quality depends on the
            device. Recorded native-speaker audio needs licensed files and is planned for a future release.
            The browser kana trainer uses whatever Japanese voice the browser provides, which usually needs
            the network the first time.
          </p>

          <h2>How LinguaTomo works offline</h2>
          <p>
            LinguaTomo is offline-first by design. The course content is bundled with the app: 1,575 words
            across five tiers, 46 hiragana and 46 katakana, 241 curated kanji, 828 grammar points from N5 to
            N1, 18 Can-Do missions, 12 postcards and seasonal stories. Progress is stored on your device.
            Lessons, the writing studio, the Memory Garden, weekly challenges and achievements all work in
            airplane mode.
          </p>
          <p>
            Two features need a connection: an optional account for Plus cloud backup and sync, and
            on-device text-to-speech voices that are not installed. Snap &amp; Grade's text recognition runs
            on the phone itself, so it also works offline. The free plan includes 3 photo checks a day; Plus
            adds unlimited checks, cloud sync and a supporter badge. The core course stays free.
          </p>

          <div class="legal-callout">
            <p>
              <strong>Try it:</strong> install LinguaTomo from Google Play, or open the free web app and
              bookmark it for offline use in your browser.
            </p>
            <p style="margin-top: 14px;">
              <a class="btn btn-primary" href="{PLAY}" target="_blank" rel="noopener">Get it on Google Play</a>
              <a class="btn btn-ghost" href="{WEB}" target="_blank" rel="noopener">Try the web app</a>
              <a class="btn btn-ghost" href="learn-hiragana-fast.html">Read: learn hiragana in a week</a>
              <a class="btn btn-ghost" href="jlpt-n5-vocabulary-list.html">JLPT N5 vocabulary list</a>
            </p>
          </div>

          <h2 id="faq">Questions</h2>
{faq_html(faqs)}

          <p class="form-note">
            Disclosure: LinguaTomo is made by Astraiva, the studio behind this guide. The core course is
            free; the optional Plus membership supports development.
          </p>

        </div>
      </div>
    </section>
"""
    page(path, title, desc, jsonld, body, og_type="article", image_alt="Learn Japanese offline with LinguaTomo")


def load_n5_words() -> list[dict]:
    src = REPO / "lib" / "data" / "words_n5.dart"
    text = src.read_text(encoding="utf-8")
    pat = re.compile(
        r"\('(n5_\d+)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*WordCategory\.(\w+),\s*DifficultyTier\.(\w+),\s*'([^']*)'\)"
    )
    return [
        {"id": m[0], "jp": m[1], "romaji": m[2], "en": m[3], "cat": m[4]}
        for m in pat.findall(text)
    ]


def build_n5_guide() -> None:
    path = "guides/jlpt-n5-vocabulary-list.html"
    title = "JLPT N5 Vocabulary List: 160+ Words with Romaji and Meanings"
    desc = "A free JLPT N5 vocabulary list with Japanese, romaji and English meanings, grouped into everyday themes. Search, study and practise with a free app."
    words = load_n5_words()
    cats = [
        ("greetings", "Greetings and everyday phrases"),
        ("home", "Home and things"),
        ("people", "People and family"),
        ("food", "Food and drink"),
        ("activities", "Daily activities and time"),
        ("places", "Places and travel"),
        ("nature", "Nature and weather"),
        ("animals", "Animals"),
    ]
    faqs = [
        ("Is there an official JLPT N5 vocabulary list?", "No. The Japan Foundation and JEES do not publish an official vocabulary list for the JLPT. The words on this page are a study reference based on common beginner materials and the vocabulary taught in LinguaTomo, not an official list or a guarantee of exam content."),
        ("How many words do I need for JLPT N5?", "Study lists for N5 usually contain around 600 to 800 words, including greetings, numbers, time, family, food, places and everyday verbs. This page covers the first 160 or so most frequent words; LinguaTomo's Starter and N5 sets contain the rest with spaced repetition."),
        ("How long does it take to pass JLPT N5?", "Many beginners need around 3 to 6 months of regular study of about 30 to 60 minutes a day, depending on prior experience with kanji and immersion. Consistent daily review matters more than long weekend sessions."),
        ("How do I memorise N5 words?", "Learn each word with a context sentence and test yourself with recall, not re-reading. Spaced repetition brings words back right before you forget them. Writing the kanji and hearing the word aloud also help."),
        ("Is there a free app for JLPT N5 words?", "Yes. LinguaTomo teaches 1,575 words across five tiers with context sentences and FSRS spaced repetition, plus 828 grammar points from N5 to N1. The core course is free and works offline."),
    ]
    jsonld = [
        article_ld(path, title, desc),
        breadcrumb(path, [("Astraiva", ""), ("Guides", ""), ("JLPT N5 Vocabulary List", "")]),
        faq_ld(path, faqs),
    ]

    sections = []
    for cat, label in cats:
        rows = [w for w in words if w["cat"] == cat]
        if not rows:
            continue
        trs = "\n".join(
            f'<tr><td>{w["jp"]}</td><td>{w["romaji"]}</td><td>{w["en"]}</td></tr>' for w in rows
        )
        sections.append(
            f'<h3>{label} ({len(rows)} words)</h3>\n'
            f'<table class="lt-word-table">\n<thead><tr><th>Japanese</th><th>Romaji</th><th>Meaning</th></tr></thead>\n'
            f"<tbody>\n{trs}\n</tbody>\n</table>"
        )
    total = sum(len([w for w in words if w["cat"] == cat]) for cat, _ in cats)
    table_html = "\n".join(sections)
    body = f"""
    <section class="legal-hero">
      <div class="container">
        <div class="legal-hero-inner">
          <p class="section-label">Guide · JLPT N5</p>
          <h1>JLPT N5 vocabulary list</h1>
          <p>{total} beginner Japanese words with romaji and English meanings, grouped into everyday themes. Search the list or study it with spaced repetition.</p>
          <div class="legal-meta">
            <span>Updated 30 December 2026</span>
            <span>Study reference, not an official JLPT list</span>
          </div>
        </div>
      </div>
    </section>

    <section class="legal-body">
      <div class="container">
        <div class="legal-prose">

          <p>
            The JLPT N5 is the first level of the Japanese-Language Proficiency Test. It tests beginner
            vocabulary, basic grammar, hiragana, katakana and a small set of kanji. This page gathers
            {total} essential N5 words with romaji and meanings so you can search them quickly, print the
            page or work through a theme at a time.
          </p>
          <p>
            The list is a study reference, not an official word list. The JLPT does not publish one, and
            exam questions come from a wider pool of around 600 to 800 beginner words.
          </p>

          <input class="lt-search" id="lt-word-search" type="search" placeholder="Search Japanese, romaji or English (for example: water, みず, mizu)" aria-label="Search the N5 vocabulary list">

          <h2>How to study this list</h2>
          <ol class="lt-steps">
            <li><strong>Start with greetings and phrases.</strong> They appear in every conversation and are easy wins.</li>
            <li><strong>Learn five words a day, not fifty.</strong> For each word, read it, say it aloud and picture the meaning.</li>
            <li><strong>Review yesterday's words before adding new ones.</strong> Recall first, then check.</li>
            <li><strong>Use spaced repetition.</strong> LinguaTomo schedules words with FSRS so they return right before you forget them.</li>
          </ol>

          <div class="legal-callout">
            <p>
              <strong>Practise with the free app:</strong> LinguaTomo teaches 1,575 words with context
              sentences, audio through your device's Japanese voice, writing practice and spaced repetition,
              plus 828 grammar points from N5 to N1. The core course is free, works offline and has no ads.
            </p>
            <p style="margin-top: 14px;">
              <a class="btn btn-primary" href="{PLAY}" target="_blank" rel="noopener">Get LinguaTomo on Google Play</a>
              <a class="btn btn-ghost" href="{WEB}" target="_blank" rel="noopener">Try the web app</a>
              <a class="btn btn-ghost" href="../tools/hiragana-katakana-trainer.html">Free kana trainer</a>
            </p>
          </div>

          <h2>The N5 vocabulary list</h2>
          <div id="lt-word-tables">
{table_html}
          </div>
          <p class="lt-note" id="lt-word-empty" style="display:none;">No words match that search.</p>

          <h2>What else the N5 tests</h2>
          <ul>
            <li><strong>Hiragana and katakana:</strong> recognition and reading speed. <a href="../tools/hiragana-katakana-trainer.html">Quiz yourself free</a>, or read the <a href="learn-hiragana-fast.html">7-day hiragana plan</a>.</li>
            <li><strong>Basic grammar:</strong> particles, polite verb forms and simple sentence patterns. LinguaTomo's grammar library covers 828 points from N5 to N1.</li>
            <li><strong>Kanji:</strong> N5-level characters for numbers, times, places and everyday objects, practised with stroke order in the writing studio.</li>
            <li><strong>Listening and reading:</strong> short passages and questions. The LinguaTomo immersive reader and listen-first quizzes are free practice.</li>
          </ul>

          <h2 id="faq">Questions</h2>
{faq_html(faqs)}

          <p class="form-note">
            Disclosure: LinguaTomo is made by Astraiva, the studio behind this guide. The core course is
            free; the optional Plus membership supports development.
          </p>

        </div>
      </div>
    </section>

    <script>
    (function () {{
      var input = document.getElementById("lt-word-search");
      if (!input) return;
      input.addEventListener("input", function () {{
        var q = input.value.trim().toLowerCase();
        var tables = document.querySelectorAll("#lt-word-tables table");
        var shown = 0;
        for (var i = 0; i < tables.length; i++) {{
          var rows = tables[i].querySelectorAll("tbody tr");
          var tableVisible = 0;
          for (var r = 0; r < rows.length; r++) {{
            var txt = rows[r].textContent.toLowerCase();
            var show = !q || txt.indexOf(q) !== -1;
            rows[r].style.display = show ? "" : "none";
            if (show) {{ tableVisible += 1; shown += 1; }}
          }}
          tables[i].style.display = tableVisible ? "" : "none";
          var heading = tables[i].previousElementSibling;
          if (heading && heading.tagName === "H3") heading.style.display = tableVisible ? "" : "none";
        }}
        document.getElementById("lt-word-empty").style.display = shown ? "none" : "";
      }});
    }})();
    </script>
"""
    page(path, title, desc, jsonld, body, og_type="article", image_alt="JLPT N5 vocabulary list")


# ---------------------------------------------------------------------------
# Sitemap
# ---------------------------------------------------------------------------


def update_sitemap() -> None:
    sm = SITE / "sitemap.xml"
    text = sm.read_text(encoding="utf-8")
    new_pages = [
        "tools/hiragana-katakana-trainer.html",
        "guides/learn-hiragana-fast.html",
        "guides/learn-japanese-offline.html",
        "guides/jlpt-n5-vocabulary-list.html",
    ]
    for p in new_pages:
        url = f"https://astraiva.app/{p}"
        if url in text:
            continue
        entry = (
            f"  <url>\n    <loc>{url}</loc>\n    <lastmod>2026-12-30</lastmod>\n"
            f"    <changefreq>monthly</changefreq>\n    <priority>0.85</priority>\n  </url>\n"
        )
        text = text.replace("</urlset>", entry + "</urlset>")
    # bump linguatomo lastmod
    text = re.sub(
        r"(<loc>https://astraiva\.app/apps/linguatomo\.html</loc>\s*<lastmod>)[^<]+(</lastmod>)",
        r"\g<1>2026-12-30\g<2>",
        text,
    )
    sm.write_text(text, encoding="utf-8")
    print("updated sitemap")


def main() -> None:
    build_product()
    build_kana_tool()
    build_hiragana_guide()
    build_offline_guide()
    build_n5_guide()
    update_sitemap()


if __name__ == "__main__":
    main()
