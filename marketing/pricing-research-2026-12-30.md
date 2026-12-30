# LinguaTomo pricing research: yearly, monthly and lifetime

**Date:** 30 December 2026
**Question:** does the LinguaTomo Plus pricing (live since 20 December 2026) make sense, and what should change?

---

## 1. Today

| Plan | Base price (EUR) | Local example | What is included |
|---|---|---|---|
| Free | 0 | 0 | Full core course: 1,575 words across 5 tiers, 46 hiragana, 46 katakana, 241 curated kanji (N5/N4/N3), 828 grammar points N5 to N1, writing studio, FSRS spaced repetition, lessons, weekly challenges, achievements, Nest, postcards, seasonal stories, offline learning. 3 Snap & Grade photo checks a day. No ads, no tracking. |
| Plus, yearly | EUR 24.99 a year | US $26.99, INR 2,900, GBP 24.99 | 7-day free trial (new customers), then yearly. Unlimited Snap & Grade photo checks, cloud backup and sync across devices, Plus supporter badge. |
| Plus, monthly | EUR 3.99 a month | US $4.29, INR 460, GBP 3.99 | Same Plus benefits, cancel any time. |
| Plus, lifetime | EUR 49.99 once | US $54.99; other local prices set by Play | Same Plus benefits, one payment, owned for good. |

Play Console status: all three offers active in 175 countries/regions since 20 December 2026. `linguatomo_plus` is the subscription product (base plans `yearly` and `monthly`; yearly carries offer `free-trial`, 7 days, new customer acquisition). `linguatomo_plus_lifetime` is a one-time product (purchase option `lifetime`, Buy).

Positioning today: "The core course is free forever. Plus is optional: unlimited photo checks, cloud backup & sync, and a supporter badge. No ads, no tracking."

---

## 2. What comparable Japanese learning apps charge (checked December 2026)

Prices below are from 2026 roundups and app store listings; they move around, so treat them as bands.

| App | Model | Typical price seen | Notes |
|---|---|---|---|
| Duolingo | Ads plus subscription | about $7 to $14 a month depending on plan and region | Free tier ad-supported; Super/Max family plans exist |
| Bunpro | Subscription, grammar-first | about $5 to $10 a month, around $50 to $150 a year, lifetime around $150 to $300 | Largest lifetime numbers in the category; grammar SRS is its whole job |
| LingoDeer | Subscription | about $9 to $15 a month; yearly around $96 to $120; lifetime around $120 to $160 | Structured lessons across Asian languages |
| Renshuu | Freemium subscription | Pro around $50 a year, monthly and lifetime options | Free version generous; community quizzes |
| WaniKani | Subscription | about $9 a month, yearly discount | Kanji only, no free tier beyond trial levels |
| Migii JLPT | Subscription | about $7 to $10 a month, yearly bundles | JLPT test prep, ads in free tier |
| Various JLPT / kana apps | Ads + weekly/monthly subscription | $4.99 to $14.99 a month; frequent $9.99 a week trials | The pricing people complain about in Play reviews |

Patterns that matter:

- **Japanese learning is a multi-month or multi-year goal.** Subscriptions are normal here, unlike single-purpose utilities. Learners expect to pay monthly or yearly for a serious course.
- **Lifetime is popular and anchors trust.** Bunpro, LingoDeer, Renshuu and others list lifetime options in the $100 to $300 range. A lifetime at about 2x the yearly price (LinguaTomo: 49.99 vs 24.99) reads as a fair one-time deal, not a trick.
- **Advertising in free tiers is the standard.** Every large competitor except paid-first tools shows ads or locks most content. LinguaTomo's "no ads, no tracking, core course free" is a real differentiator in a category full of ad-heavy free tiers and weekly trials.
- **Free tiers are usually generous in this category** (Duolingo's free course, Renshuu's free version). A free tier that blocks the whole course would not fit the category and would undercut the "honest, warm" positioning.

## 3. Industry benchmarks, RevenueCat and Adapty 2026

- Education apps: median day-35 download-to-paid conversion about 2.3%; Android median across categories 0.9%, iOS 2.6%.
- Trial-to-paid in education is strong; education trial users show about **+50% 12-month LTV** vs direct buyers. Education has a high late-trial-start rate (23.5% start after day 30), so the paywall must remain calmly available later, not only at install.
- Annual plans are the revenue driver in education (about 22% of revenue in Adapty's 2025 split; monthly underperforms when offered alone). Weekly plans dominate overall category revenue but are widely criticised and conflict with LinguaTomo's calm positioning. No weekly plan.
- One-time purchases are growing in education (about 17%, up from 6% in 2023): a real segment prefers buying once.
- Freemium converts lower per install than hard paywalls but retains as well and matches education's "try before paying" expectation. LinguaTomo's choice of freemium with a clear, additive Plus is consistent with the evidence.

## 4. The maths for LinguaTomo

Assume 1,000 installs in a month and an optimistic 1.5% install-to-Plus conversion (15 buyers). This is illustrative only; there are no sales yet.

| Mix (15 buyers) | Up-front revenue | 12-month expectation |
|---|---|---|
| All yearly at EUR 24.99 with 7-day trial, 50% trial-to-paid, 40% renew at year 2 | about EUR 262 (10 buyers x 24.99 + small renewal tail) | roughly EUR 337 per 15 buyers |
| All monthly at EUR 3.99, 30% monthly churn | about EUR 42 in month one | expected lifetime per buyer = 3.99 / 0.30 = **EUR 13.30**; a yearly buyer at 40% renewal is 24.99 / 0.6 = **EUR 41.65** |
| All lifetime at EUR 49.99 | about EUR 749 | same; no renewals |

Takeaways:

1. **Yearly with the trial is the right hero plan.** It collects meaningfully more per converting user than monthly, and the trial matches the "experience it first" behaviour education users show.
2. **Monthly is the safety valve for commitment-shy learners.** It should stay available but not be promoted as the default; the paywall already lists Yearly first and marks it "Best value".
3. **Lifetime at 2x yearly is fair and self-selecting.** It captures the "never subscribe" segment without cannibalising yearly (learners who pick lifetime often would not have subscribed at all).
4. **No weekly plan.** It is the pricing model that generates the angriest reviews in this category and contradicts the calm brand.

## 5. Recommendation

**Keep the three current plans and prices for now.** They sit below Bunpro, LingoDeer and most JLPT apps at the yearly level, above cheap one-time utilities because this is a full course, and well below ad-heavy subscription apps that lock basic kana behind weekly fees.

What to test after real installs:

- After 500 installs or 20 reviews, test yearly EUR 19.99 vs 24.99 (or a "first year" offer) and lifetime EUR 39.99 vs 49.99. Compare net revenue, not conversion alone.
- Consider an India-specific lower yearly price only if Play shows installs without trials; Play's automatic regional pricing already makes India about INR 2,900 a year, which is at the high end for that market. A regional base plan or Play offer can fix that later without changing the global price.
- Keep the 7-day trial on yearly for new customers. If trial abuse or refunds appear, shorten to 3 days before removing it.
- Never gate core lessons, kana, word lessons or grammar behind Plus. The free course is the marketing, the review engine and the promise.

## 6. Store listing and paywall wording

- Lead with what is free: "The core course is free forever. No ads, no tracking."
- Name what Plus adds plainly: unlimited Snap & Grade photo checks, cloud backup & sync, supporter badge.
- Every price and trial length comes from Google Play in the learner's currency, never hardcoded.
- No fake countdowns, no "was" prices, no weekly plan, no dark patterns. Cancel and restore instructions are on the paywall.

## 7. Sources

- RevenueCat, State of Subscription Apps 2026 (category benchmarks, trial and annual findings) https://www.revenuecat.com/state-of-subscription-apps
- RevenueCat, Android paywall gap analysis, March 2026 https://www.revenuecat.com/blog/engineering/android-paywall-gap
- Adapty, State of in-app subscriptions 2026 / education benchmarks https://adapty.io/blog/education-app-subscription-benchmarks/
- ItsJapanese, best Japanese learning apps 2026 (Bunpro/LingoDeer price bands) https://itsjapanese.com/language/best-japanese-learning-apps
- Mojolin, best language learning apps for Japanese 2026 (Renshuu Pro around $49.99/year) https://mojolin.com/best/best-language-learning-apps-for-japanese
- Otaku Cave, 12 tools compared (Bunpro $5/mo, $50/yr, $150 lifetime) https://www.otakucave.com/blogs/news/the-best-apps-for-learning-japanese-in-2026-12-tools-compared
- Nihongo Master, best apps 2026 (WaniKani/Bunpro/LingoDeer monthly bands) https://www.nihongomaster.com/learn-japanese/best-apps-to-learn-japanese
- AppBriefs, best apps to learn Japanese 2026 (Plan pricing example) https://appbriefs.com/best-apps-to-learn-japanese
- LinguaTomo Play Console price tables, checked 20 and 30 December 2026.
