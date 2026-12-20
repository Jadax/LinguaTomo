# Monetisation and sustainability

LinguaTomo needs income without breaking its promises. This document records
the research, the chosen model, the ethical guardrails and the Play Console
setup needed to run it.

## Guardrails (non-negotiable)

1. **No advertising.** No banner, interstitial, rewarded or native ad units, and
   no ad SDKs.
2. **No tracking or data selling.** No analytics SDKs, no behavioural
   profiling, no sale or sharing of learning data.
3. **The core course stays free forever.** The full word course, kana and kanji
   studio, grammar library, live writing canvas, spaced repetition, lessons,
   achievements and offline learning remain free for every learner.
4. **Plus is additive and optional.** It never expires progress, never adds
   timers, never punishes free learners and never interrupts a lesson.
5. **Warm, plain pricing.** Real store prices only (never invented numbers or
   fake countdowns), honest renewal and trial wording, an always-visible
   "Not now", and a one-tap restore.
6. **Local-first.** Plus entitlement is cached locally so premium features keep
   working offline; purchases are handled by Google Play/App Store and can be
   managed or cancelled there.
7. **No dark patterns.** No pre-ticked consent, no disguised buttons, no
   nagging on the dashboard or during lessons. Paywall surfaces only appear
   where a Plus feature is used or in Account/Passport.

## Research: what actually earns for an Android education app in 2026

Benchmarks reviewed from RevenueCat's *State of Subscription Apps 2026*,
Adapty's *State of In-App Subscriptions 2026* education benchmarks, and
Android monetisation data for 2026:

| Model | Evidence | Fit for LinguaTomo |
|---|---|---|
| Ads | $0.50–$2 eCPM banners; needs ~6,600 DAU for $1k/month at ~5 impressions/DAU; hurts retention | Rejected: breaks "no ads / no tracking" and would earn cents at launch scale |
| Paid-up-front app | New Android apps without an audience rarely monetise; cuts install reach | Rejected: blocks learners who most need a free start |
| Pure tips / donations | Tiny conversion; unpredictable | Kept only as the warm framing of Plus — not the primary engine |
| **Freemium subscription + lifetime IAP** | Education D35 download-to-paid median ~2.3%; trial LTV premium +50.4% over direct buyers; education is annual-heavy (22% of revenue) while monthly underperforms; one-time purchases grew to 17% of education revenue | **Chosen:** reaches every learner free, converts motivated ones at a fair price, remains independent |

Key findings that shaped the design:

- **Soft freemium fits education.** Hard paywalls convert more but block the
  "try a lesson first" discovery that education users need. A hybrid soft
  paywall — free core, clear Plus extras — keeps reach while monetising the
  features with real ongoing value.
- **Trials matter most in education.** A yearly plan with a 7-day free trial
  increases 12-month LTV by ~50% versus direct purchase, and 71% of education
  trial starts happen on day 0 while 23.5% happen after day 30 — so the paywall
  stays available calmly after the first session rather than nagging.
- **Annual leads, monthly supports, lifetime captures subscription-averse
  learners.** Yearly is highlighted as best value; monthly stays available;
  lifetime gives people who hate subscriptions a fair one-time route.
- **No RevenueCat/analytics dependency initially.** Google Play Billing 9 via
  Flutter's official `in_app_purchase` + `in_app_purchase_android` keeps the
  app tracking-free and avoids an extra 1% platform fee until revenue exists.
  Play Console financial reports and Vitals cover early measurement.

## The product: LinguaTomo Plus ("Leo's Circle")

Optional membership with three store offers:

| Offer | Product ID | Base plan / type | Base price (EUR) | Trial |
|---|---|---|---|---|
| Yearly | `linguatomo_plus` | `yearly` auto-renewing subscription | €24.99 / year | 7-day free trial offer `free-trial` (new customer acquisition) |
| Monthly | `linguatomo_plus` | `monthly` auto-renewing subscription | €3.99 / month | none |
| Lifetime | `linguatomo_plus_lifetime` | one-time non-consumable, purchase option `lifetime` (Buy) | €49.99 | n/a |

Play Console auto-calculates local prices from the EUR base price (for example
US $26.99/year, $4.29/month, $54.99 lifetime in the December 2026 price
tables). All three offers are active in Play Console as of 20 December 2026
and available in 175 countries/regions.

### What Plus unlocks

- **Unlimited Snap & Grade photo checks** — free plan includes 3 photo
  handwriting checks per day (resets at local midnight); Plus removes the cap.
  Live Writing and all paper-free practice stay unlimited for everyone.
- **Cloud backup & sync across devices** — Supabase sign-in, backup and
  cross-device merge are included with Plus. Local learning stays free and
  offline either way; sign-out and cloud-data deletion stay free.
- **Plus supporter badge** on the Passport — a small warm acknowledgement, and
  a clear statement that the learner is keeping LinguaTomo independent.

Everything else in the course remains free: 1,575 words, kana/kanji studio,
grammar corpus, lessons, FSRS review, weekly challenges, Nest rewards,
seasonal stories, achievements and all accessibility modes.

## Implementation map

| Area | File |
|---|---|
| Product IDs and free quota | `lib/config/monetization_config.dart` |
| Store adapter (Play Billing 9) | `lib/services/billing_service.dart` |
| Entitlement state + offline cache + reconciliation | `lib/providers/membership_state.dart` |
| Daily free photo-check allowance | `lib/providers/photo_quota_state.dart` |
| Paywall and membership screen | `lib/views/plus_view.dart` |
| Cloud sync gating | `lib/providers/sync_state.dart`, `lib/views/account_view.dart` |
| Photo gating | `lib/views/snap_grade_view.dart` |
| Supporter badge | `lib/views/passport_view.dart` |
| Tests | `test/monetization_test.dart` |

Billing rules implemented:

- Prices, trial length and local currency come from Google Play
  `ProductDetails`; no hardcoded prices in UI.
- Subscriptions use Google Play Billing Library 9.1.0 (required after
  31 August 2026) via `in_app_purchase` 3.3.2 / `in_app_purchase_android` 0.5.5.
- Purchases are acknowledged via `completePurchase`; entitlement is granted on
  purchase/restore events and reconciled with `queryPastPurchases` on launch.
- If the store is unreachable (offline or no Play Store), cached Plus access is
  kept and free users simply stay free; no learner is blocked from the course.
- Web/desktop shows a clear note that billing lives in the Android/iOS apps.

## Play Console setup checklist (completed 20 December 2026)

1. Upload an app bundle that declares the `com.android.vending.BILLING`
   permission (the `in_app_purchase_android` plugin merges it automatically).
   Done: bundle 46 (1.20.0) is live on the Internal testing track and in
   Production review.
2. **Monetise with Play → Products → Subscriptions**: create product
   `linguatomo_plus` (name "LinguaTomo Plus"). Add base plans `yearly`
   (auto-renewing, 1 year, €24.99) and `monthly` (auto-renewing, 1 month,
   €3.99). On the yearly base plan add offer `free-trial` (7 days free).
3. **Monetise with Play → Products → One-time products**: create
   `linguatomo_plus_lifetime` ("LinguaTomo Plus Lifetime"), €49.99,
   non-consumable.
4. Set the app's prices & distribution to all 178 existing countries.
5. Add license testers (Play Console → Setup → License testing) and test each
   plan with test cards on a device/emulator signed into Play.
6. Complete the Payments profile / merchant account if Play prompts for it —
   required before paid products can go live.

## Store listing and policy notes

The Play Store description must not claim "no paywalls" or "entirely free"
once Plus exists. Honest wording: *"The core course is free — no ads, no
tracking. An optional LinguaTomo Plus membership adds unlimited photo grading
and cloud backup across devices."* Data Safety: Play Billing transactions are
processed by Google Play; the app itself still has no analytics/tracking SDKs.
Keep the privacy policy URL (`https://astraiva.app/privacy/linguatomo.html`)
updated to mention Google Play purchases and how to cancel/restore.

## Measurement without tracking SDKs

- **Google Play Console → Financial reports**: revenue, subscribers, churn,
  conversion (install → trial → paid), refunds.
- **Play Console → Statistics**: installs by country and Android version.
- **Subscription cancellations/surveys** in Play Console.
- No client analytics events are collected. If product experiments are needed
  later, prefer Play Console store listing experiments and keep any remote
  configuration free of personal data.

## Future monetisation ideas (evaluated, not built yet)

- Regional price localisation via Play's automatic exchange rates.
- Family/learner bundles only if a fair guardian flow exists.
- Premium printable/downloadable study packs as one-time products — only with
  clearly licensed original content.
- Never: ads, lead-gen data sharing, gambling/loot boxes, expiring learner
  progress, or locking core kana/word lessons.
