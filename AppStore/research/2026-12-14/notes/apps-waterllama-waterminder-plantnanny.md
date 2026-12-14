# Water trackers: Waterllama, WaterMinder, Plant Nanny

Notes as of 2026-12-14, for a competitive analysis of a small, privacy-first iPhone and Apple Watch water
tracker that never charges for logging water. Researcher r1 of four, following the shared method.

## Method and provenance

- **Listings.** Apple's lookup API (US) and the US product pages on apps.apple.com, both fetched on
  2026-12-14. Lookup and page counts differ slightly because they were read minutes apart; both are given.
- **Fetch record.** All 36 requests returned HTTP 200 on the first try (08:14–08:16 UTC): for each app, the
  lookup, the product page and the review pages of 10 storefronts. Nothing was retried and nothing failed.
- **Reviews.** Only the public "See all reviews" page, in us, gb, ca, au, nz, ie, in, sg, za and ph
  (`https://apps.apple.com/<cc>/app/id<ID>?see-all=reviews`). Each storefront gave 10 featured reviews,
  so each app has 100 unique reviews; no review appeared in two storefronts. No other review route was used.
- **Sampling caveat.** Apple chooses which reviews are featured. The samples are therefore older and more
  critical than the lifetime histograms, and they are not representative. A review's date is the date it
  was last edited.
- **Coding.**
  - Every review was read and tagged with the shared codebook, as P (praise), C (complaint) or R (request).
  - A review can carry several tags. Each tag and polarity is counted at most once per review.
  - For tags with a negative name, P means the opposite praise: price_high:P = price called fair;
    ads:P = no ads, or ads called tolerable; paywall_basic:P = generous free tier;
    reminders_annoying:P = reminders called gentle; bugs:P = called stable.
  - N records an observation with no polarity. It is used once, for Plant Nanny's reward-for-review evidence.
- **Hand-tallied counts.** A script counted every review of Waterllama and WaterMinder and Plant Nanny's
  first 50 reviews (positions 0–49), from saved code files. Plant Nanny's other 50 (positions 50–99) were
  coded in the same pass, but their codes could not be saved, so their counts were **tallied by hand** from
  the coding notes. They appear as a separate "hand" column in Plant Nanny's table and are included in its
  totals in the cross-app table. Allow about ±1 per cell for those.
- **Prices.**
  - Names and US prices come from Apple's page, which shows at most 10 in-app purchases.
  - Billing periods are read from product names, or from the public third-party pages cited. Where a period
    is inferred, the text says so.
- **Quotes and reviewers.**
  - At most five quotes per app, each under 15 words, each checked word for word against the review text.
    Everything else is paraphrased.
  - No reviewer names or ages are recorded. Young users appear only as a share of the sample.

## Key-question takeaways

**1. What each app offers, and what is free or paid.**
- **Waterllama.** Free:
  - logging water, smart reminders and Watch reminders;
  - the goal calculator and a custom goal;
  - Apple Health, Lock Screen widgets, streaks and the default llama.

  Premium unlocks other drinks (150+) and custom drinks, 100+ characters, challenges, reminder sounds and
  editing past entries ([lookup](https://itunes.apple.com/lookup?id=1454778585&country=us)).

  Reviews show the free tier narrowing: by 2024–25 only plain water is free, and fixing a mis-tapped entry
  needs Premium.
- **WaterMinder.** The broadest feature set: a standalone Watch app, widgets, Siri Shortcuts, Apple Health,
  friends and an AI coach.
  - Premium is a subscription with a 7-day free trial
    ([lookup](https://itunes.apple.com/lookup?id=653031147&country=us)).
  - The free tier shows ads: banners and full-screen ads, per reviews and a 2024 developer reply.
  - Public pages give no full free/Premium split. Confirmed Premium: an automatic weather goal; per one
    reviewer, also challenges and other drinks.
- **Plant Nanny.** Logging water and the plant game are free, with ads. The SPARKFUL subscription, shared
  across the developer's apps, unlocks:
  - 42+ plants;
  - a custom daily goal, a custom bedtime and all alert sounds;
  - a premium widget;
  - ad-free use, though rewarded ads remain
    ([sparkful.app/subscription](https://sparkful.app/subscription)).

  Reviews say 6 plant species stayed free after the 2023 updates.

**2. In-app purchases and US prices.** None of the three sells a weekly plan.

| | Monthly | Yearly or other term | Lifetime / one-time | Trial | Ads |
|---|---|---|---|---|---|
| Waterllama | $0.99, $3.99 | Annual is offered per the listing, but its price can't be identified | Offered. Probably $19.99 full price (was $24.99 until 2026-05-25), with $8.99–$9.99 discounted offers *(inferred)* | None stated on the listing; Adapty (2025) describes a discounted trial | None |
| WaterMinder | $2.99 | Yearly: $7.49 (offer), $14.99, $19.99, $23.99, $29.99 | None listed today (it was a paid app until about 2021) | 7 days | Yes. Remove Ads $0.99, or Premium |
| Plant Nanny | $3.99, $7.99 | Biannual $44.99, Annual $69.99 | None | Not stated; one 2023 reviewer used a free trial | Yes. The subscription removes all but rewarded ads |

Tips and consumables:
- WaterMinder: Tip Jar Subscription $0.99, Small Tip $1.99.
- Plant Nanny: clover packs at $1.99, $4.99 and $19.99; Watering Can $1.99; Featured $1.99; Forest Park Pack $3.99.

**3. Ratings** (US lifetime, product page).

| | Ratings | Average | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ |
|---|---|---|---|---|---|---|---|---|
| Waterllama | 166,342 | 4.9 | 91.9% | 5.1% | 1.7% | 0.5% | 0.8% | **1.3%** |
| WaterMinder | 36,257 | 4.7 | 85.4% | 8.9% | 2.7% | 1.0% | 2.0% | **3.0%** |
| Plant Nanny | 106,864 | 4.7 | 79.6% | 15.1% | 3.9% | 0.6% | 0.7% | **1.4%** |

**4. Review themes** (100 per app).
- **Waterllama.** Praise centres on characters and challenges (36), design (34), simplicity (26) and drinks (20).
  - The top complaint is the narrow free tier (14), then pushy discount offers (6) and price (6).
  - The top request is design, including dark mode (7).
- **WaterMinder.** Praise centres on the Watch (23), design (20) and simplicity (20).
  - Complaints are dominated by bugs (23), the Watch (15) and sync (11), mostly complications and widgets
    that don't update.
  - Requests are for smarter reminders (6) and more Apple Health data (6).
- **Plant Nanny.** The plant game dominates praise (49), then design (34) and reminders (15).
  - Complaints: the game itself (12), paywalled plants (11), ads (9), price (9), bugs (9), and plants moved
    behind the subscription (6).
  - Requests are mostly game ideas (13), plus backdating or undo (5).

**5. Paying users.**
- **Waterllama.** 28 of 100 say or imply they paid. 25 are satisfied. A one-time purchase is the most
  valued thing: 9 name it, against 4 subscribers.
- **WaterMinder.** 17 say or imply they paid, mostly in the paid-app era of 2017–21. Their verdicts split
  7 positive, 9 negative and 1 pending. The resentment is about a Watch complication that broke after
  purchase and paying twice (upfront, then tips).
- **Plant Nanny.** No reviewer in the sample says they paid; one tried the trial and declined. Free users
  resent about $70–100 a year for a tracker, and the plants that were moved behind the subscription.

---

## 1. Water tracker Waterllama (Llama Luna Apps Inc., id 1454778585)

Sources:
- [lookup](https://itunes.apple.com/lookup?id=1454778585&country=us)
- [US product page](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585)
- [reviews](https://apps.apple.com/us/app/id1454778585?see-all=reviews) (and 9 other storefronts)

### 1) Snapshot

| Field | Value |
|---|---|
| US ratings | 166,342 at 4.9 on the page; lookup: 166,280, 4.868 |
| Histogram | 5★ 152,829 (91.9%) · 4★ 8,477 (5.1%) · 3★ 2,907 (1.7%) · 2★ 809 (0.5%) · 1★ 1,320 (0.8%) → 1–2★ **1.3%** |
| First release | 2019-03-30 |
| Last update | 1.94.30, 2026-11-03 |
| Minimum OS | iOS 17 |
| Genres | Health & Fitness; Food & Drink |
| Languages | 22 ("English and 21 more") |
| Apple Watch app | Yes (Watch screenshots; Apple Watch listed among platforms) |
| Widgets | Yes: Home Screen, Lock Screen and Control Center (listing and version history) |
| iMessage | Yes (20+ stickers) |
| Family Sharing | Yes |
| Also runs on | iPad; Mac (M1) and Vision per Compatibility |
| App Privacy | **Data Not Linked to You only:** User Content, Usage Data, Diagnostics (purpose: Analytics). No "Data Used to Track You" and nothing linked to you |
| Age rating | 9+ (Health or Wellness Topics), no "Advertising" (the lookup still shows 4+) |
| Badges | Editors' Choice. Featured in Apple stories: a developer roundup, a fitness-toolkit list, an "Apps We Love" hydration story and an app-aesthetics list |

The listing also cites a 2022 App Store Award and a 2022 Apple Design Award finalist spot.

The latest What's New (1.94.30) adds support for the foldable iPhone. The release before it added:
- AI daily and weekly recaps on iOS 27;
- asking Siri when you last had a drink;
- XL and L widgets with quick-add and custom colours;
- a Liquid Glass icon.

### 2) Business model

- **Upfront price:** free.
- **How Premium is sold:** as a monthly or annual subscription, or a one-time purchase. No trial is stated in
  the listing ([lookup](https://itunes.apple.com/lookup?id=1454778585&country=us)).
- **In-App Purchases on the US page**, in page order
  ([page](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585)):
  1. Water Reminder Tracker $8.99
  2. Water Reminder Tracker $9.99
  3. Water Reminder Tracker $19.99
  4. Water Reminder Tracker $8.99
  5. Monthly - Full Access $0.99
  6. Water Reminder Tracker $9.99
  7. Water Reminder Tracker $9.99
  8. Water Reminder Tracker $9.99
  9. Water Reminder Tracker $19.99
  10. Monthly - Full Access $3.99

  The page gives no billing period for the eight "Water Reminder Tracker" items.
- **Which item is which (inferred).**
  - A price tracker lists "Full Access" at $6.99, and shows a $19.99 "Water Reminder Tracker" that was
    $24.99 until 2026-05-25. It gives no billing periods
    ([apppricinglab](https://apppricinglab.com/iap/apple/1454778585)).
  - A paywall screenshot dated 2024-09-06 shows the $0.99 monthly plan beside "Water Reminder Tracker" items
    at $8.99, $9.99, $16.99 and $19.99, with no trial
    ([Adapty paywall library](https://adapty.io/paywall-library/water-tracker-waterllama/)).
  - Adapty's newsletter of 2025-03-24 describes the paywall as having an upfront discount, a discounted
    trial and a lifetime option. It also estimates last-month revenue at about $100K; that figure is
    unverified ([Adapty newsletter #20](https://adapty.io/blog/paywall-newsletter-20/)).
  - Reviewers quote one-time prices of about $8–10 (2022–24), about £6 and S$8 (2024). One 2024 reviewer
    describes a time-limited 64%-off lifetime deal against a full price near $25.
  - Taken together: the $19.99 item (formerly $24.99) is most likely the full-price lifetime, and the
    $8.99–$9.99 items are likely discounted lifetime offers. Neither is confirmed, and the annual price
    can't be identified.
- **Ads:** none.
  - The age rating has no "Advertising" label.
  - Developer replies say a small independent team keeps the app ad-free, so Premium funds its development.
- **Where the paywall appears** (review evidence):
  - right after install, as a one-hour, half-price lifetime offer (a 2024 review);
  - when a locked item is tapped: drinks, characters, editing;
  - as time-limited discount pop-ups, including a "piñata" offer (6 complaints, 2022–26);
  - with a discounted offer in the paywall flow (Adapty, 2025).

| Feature | Free | Premium | Evidence |
|---|---|---|---|
| Log water | ✓ | | listing's free list |
| Other drinks (150+), custom drinks, personalised drink panel | | ✓ | listing's Premium list; 2024–25 reviews: only water is free |
| Edit intake history | | ✓ | listing; a 2025 review (a mis-tap needed Premium to fix) |
| Cup size | listed as free | changing the cup size listed as Premium | the listing contradicts itself |
| Smart reminders, Watch reminders | ✓ | | listing |
| Reminder sounds (10+) | | ✓ | listing |
| Goal calculator, custom goal | ✓ | | listing |
| Weather/location-aware goal | | likely ✓ | one reviewer bought Premium for it (2023) |
| Streaks, calendar, default llama | ✓ | | listing |
| 100+ characters, 10+ challenges | | ✓ | listing |
| Lock Screen widgets | ✓ | | listing |
| Other widgets, Watch app, Control Center, Shortcuts/Siri, Live Activity, recaps | not stated | not stated | |
| Apple Health, oz/ml | ✓ | | listing |

### 3) Features

Sources: listing and version history
([page](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585)).

- **Logging.**
  - From the app, widgets (XL/L widgets add with one tap), the Watch (up to 2,000 ml at a time),
    Control Center, Shortcuts and Siri.
  - "Add water" buttons inside reminders (1.87, 2025-01).
  - Editing an entry's drink, amount and time (1.88, 2025-04). This is a Premium feature.
- **Drinks.**
  - 150+ beverages with hydration and caffeine values.
  - Custom beverages with a colour mixer, which can copy traits from a similar drink (1.89).
  - Calories (1.92).
  - Apple Health receives Water, Caffeine and Dietary Energy.
- **Goal.** Calculated from weight, activity, weather and gender, including pregnancy and breastfeeding. A
  custom goal can be set.
- **Reminders.** Smart reminders and Watch reminders. Premium adds 10+ sounds.
- **Widgets, Watch, Siri, Live Activity.**
  - Widgets: Home Screen, Lock Screen and iOS 18 Control Center; dark and tinted versions; custom colours;
    a skipped-day mode and dehydration widgets.
  - Live Activity: a dehydration mode after 5 days without logging (1.92).
  - Watch app, plus interactive Smart Stack widgets.
  - Shortcuts and Siri (1.86). Siri can answer when you last had a drink (iOS 27).
- **Apple Health and sync.**
  - Apple Health: write.
  - Sync between devices: none. In 2024 the developer said it wanted to add it.
  - The developer says the Watch icon can't sync because of a system limitation.
- **History and insights.** Charts, a calendar, monthly recaps (1.93), a 2025 Wrapped (1.91), and AI daily
  and weekly recaps through Apple's on-device model on iOS 27.
- **Gamification and social.** 140 characters, 10+ challenges, monthly in-app events, streaks, 50+ tips
  (500+ illustrations), and iMessage stickers. No friends feature was found.
- **Personalisation.** Liquid Glass (1.90), dark icons, widget colours, oz/ml. Reviewers ask for an in-app
  dark mode.

### 4) Reviews

- **Sample.** 10 per storefront, 100 in all.
- **Date span.** 2020-08-05 to 2026-12-06.
- **By year.** 2020: 1 · 2021: 5 · 2022: 24 · 2023: 26 · 2024: 22 · 2025: 12 · 2026: 10.

| cc | dates | cc | dates |
|---|---|---|---|
| us | 2022-01-21 – 2026-02-06 | ie | 2022-04-17 – 2026-08-26 |
| gb | 2021-03-23 – 2026-06-15 | in | 2022-03-27 – 2026-12-06 |
| ca | 2020-08-05 – 2026-09-05 | sg | 2022-10-16 – 2026-04-16 |
| au | 2022-06-29 – 2026-11-01 | za | 2021-12-31 – 2026-06-09 |
| nz | 2022-05-11 – 2024-06-19 | ph | 2021-12-11 – 2026-09-08 |

- **Sample rating mix vs lifetime.** Sample: 5★ 75, 4★ 16, 3★ 5, 2★ 1, 1★ 3 (1–2★ 4%). Lifetime 1–2★ share:
  1.3%.
- **Developer replies:** 85 of 100.
- **Young users:** about 2 in 100 reviews seem to come from young users.

Theme counts (script, all 100 reviews; P = praise, C = complaint, R = request):

| Theme | P | C | R | | Theme | P | C | R |
|---|---|---|---|---|---|---|---|---|
| gamification | 36 | 1 | 2 | | goal | 7 | 0 | 1 |
| design | 34 | 1 | 7 | | health_sync | 5 | 0 | 0 |
| simplicity | 26 | 0 | 0 | | reminders_reliability | 4 | 0 | 0 |
| drinks | 20 | 0 | 4 | | cups | 4 | 0 | 1 |
| price_high (P = fair) | 13 | 6 | 0 | | bugs | 1 | 4 | 0 |
| wants_lifetime | 13 | 0 | 1 | | history_stats | 2 | 0 | 3 |
| widget | 13 | 1 | 2 | | ads (P = no ads) | 3 | 0 | 0 |
| watch | 13 | 1 | 3 | | edit_logs | 1 | 1 | 2 |
| paywall_basic (P = generous) | 8 | **14** | 0 | | reminders_control | 1 | 0 | 2 |
| reminders_annoying (P = gentle) | 8 | 0 | 0 | | sync_backup | 0 | 2 | 1 |
| other:medical_need | 10 | 0 | 0 | | support | 2 | 0 | 0 |
| other:pushy_upsell | 0 | 6 | 0 | | onboarding | 1 | 1 | 0 |
| other:review_prompt | 0 | 3 | 0 | | siri_shortcuts | 0 | 0 | 1 |
| other:support_ukraine_devs | 3 | 0 | 0 | | other:guilt_free | 2 | 0 | 0 |
| other:tips_education | 2 | 0 | 0 | | | | | |

Also counted: other:calories R 1, other:help_faq R 1, other:messaging_tone C 1. No mentions: trial_billing,
bait_switch, social, units, privacy. 5 reviews carry no theme tag.

**Top complaints** (paraphrased):
- **Paywall (14).** Only water and the llama are free. Drinks, characters and challenges are locked, and so
  is editing a wrong entry. One reviewer: "I need to pay to edit the data" (a 2★ review, 2025).
- **Pushy offers (6).** Time-limited discount pop-ups and countdown lifetime deals, some offers expiring
  before a reviewer could buy. A 5★ reviewer called the one-hour, half-price offer shown right after install
  a "predatory marketing tactic" (2024).
- **Price (6).** Too much for cosmetic characters: "is an online elephant worth $25?" (a 4★ review, 2024).
  Also a monthly price unaffordable in one market.
- **Bugs (4).** A buggy Watch app and occasional glitches.
- **Rating prompts (3).**
- **No cross-device sync (2).**

**Top requests:**
- design (7), at least two of them for a dark mode or Liquid Glass;
- more or specific drinks (4);
- history graphs (3);
- Watch: a minimal complication and customisable presets (3);
- one or two each: widget options, reminder scheduling, editing, game ideas, cups, goal, Siri, sync, a
  one-time purchase (from a reviewer unaware one exists), calories (since added) and a FAQ.

**Paying users** (24 say they paid, 4 imply it):
- **Billing model.** 9 name a one-time or lifetime purchase, 4 a subscription (one at 80% off) and 1 a tip;
  14 don't say.
- **What they paid for**, most often:
  - drinks and their hydration values (about 5);
  - challenges and characters as motivation (about 5);
  - exact vessel sizes and goal settings (about 3);
  - weather-aware goals (1);
  - supporting the developers (2).
- **Verdicts.** 25 are satisfied. Many say the price was fair against rivals' monthly fees.
  "most worth-it App Store purchase I have ever made" (2024). "Worth every penny" (2026).
- **Regrets (3):**
  - widgets and Watch presets that can't be customised (2021);
  - buyer's remorse over a buggy Watch app and no graphs or editing (2022);
  - a "candy" tip whose promised character never arrived (2024).

Each paying review, paraphrased (year):
- *One-time or lifetime:*
  - bought lifetime and called it worth the money (2022);
  - bought lifetime a day after installing (2022);
  - bought lifetime for drink values and challenges that cut soda and coffee (2023);
  - paid the one-time fee after a diagnosis, for quick phone and Watch logging (2024);
  - one-time payment for drink types, against rivals' monthly fees (2024);
  - one-time payment called their best purchase (2024);
  - one-off lifetime, thanking the team for not making it monthly (2024);
  - bought outright, but dislikes the goal banner's pep talk (2026);
  - praises fair one-time pricing against subscriptions (2026, implied).
- *Subscription:*
  - for drink hydration values and goal tweaks (2022);
  - at 80% off; some things are locked but it is worth it (2025);
  - wants dark mode and Liquid Glass (2025);
  - values exact custom vessels and wants a minimal Watch complication (2026).
- *Unspecified:*
  - paid but the widgets and Watch presets are fixed (2021);
  - regret over the Watch app and missing graphs and editing (2022);
  - bought to support the developers (2022);
  - upgraded after trying every rival (2022);
  - paid for customisable amounts and a goal by weight and activity (2022);
  - satisfied after a week (2023);
  - went Premium within hours (2023);
  - bought for the weather goal (2023);
  - bought the full set on day two (2024);
  - paid after a week of free use, for the widget, Watch and challenges (2024);
  - a daily habit, worth it (2024);
  - calls Pro cheap (2023 and 2024, implied);
  - would pay about $10 for challenges and custom drinks (2023, implied).
- *Tip:* the "candy" character that never arrived (2024).

**Developer replies** (85), paraphrased:
- They thank warmly and often explain that the app stays ad-free because Premium funds a small team.
- They defended the piñata as a discount and said buying it by accident is unlikely.
- In 2024 they said sync between devices was planned, and that the Watch icon can't sync for system reasons.
- Twice they asked a reviewer for an extra star, and once they apologised for a 5-star prompt.
- They gave support addresses.

### 5) Signals for a privacy-first, one-tap tracker

- **A one-time purchase buys goodwill.** 13 reviews praise the one-time option and 13 call the price fair.
  Paying reviewers who name a model choose one-time over subscription 9 to 4. Keep a lifetime option visible,
  priced near Waterllama's $10–20.
- **Locking corrections reads as locking logging.** The narrow free tier is the top complaint (14), and
  paywalling the fix for a mis-tap drew one of the sharpest reviews. Keep edit, delete and undo free with
  logging.
- **Countdown offers annoy even fans** (6 complaints, some from 5★ reviewers). A calm paywall the user opens
  is a visible difference.
- **"Privacy-first" has to go further than Waterllama.** Its label already shows no tracking and no linked
  data. Only "Data Not Collected" and no account would stand out.
- **Watch, widgets and Health are table stakes** (13, 13 and 5 praise mentions). Open requests: dark mode,
  history graphs, sync between devices and Watch complication options.

**Gaps.**
- The billing period of each "Water Reminder Tracker" item, the annual price and any trial length are not on
  Apple's page.
- The developer's help page on in-app purchases did not render for a fetch
  ([waterllama.notion.site](https://waterllama.notion.site/In-app-Purchases-9779b66f97684216a5065d005f570406)).
- Whether widgets (other than Lock Screen), Control Center, the Live Activity, recaps and the Watch app are
  free is not stated.
- Cup-size customisation is listed as both free and Premium.

---

## 2. Water Tracker by WaterMinder® (Funn Media, LLC, id 653031147)

Sources:
- [lookup](https://itunes.apple.com/lookup?id=653031147&country=us)
- [US product page](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147)
- [reviews](https://apps.apple.com/us/app/id653031147?see-all=reviews) (and 9 other storefronts)

### 1) Snapshot

| Field | Value |
|---|---|
| US ratings | 36,257 at 4.7 on the page; lookup: 36,253, 4.747 |
| Histogram | 5★ 30,966 (85.4%) · 4★ 3,233 (8.9%) · 3★ 978 (2.7%) · 2★ 349 (1.0%) · 1★ 731 (2.0%) → 1–2★ **3.0%** |
| First release | 2013-07-19 |
| Last update | 8.3.11, 2026-12-03 |
| Minimum OS | iOS 17 |
| Genres | Health & Fitness; Utilities |
| Languages | 24 |
| Apple Watch app | Yes, standalone (listing; Apple Watch listed among platforms) |
| Widgets | Yes: Home Screen and Lock Screen; a Friends widget since 8.3 |
| iMessage | Yes |
| Family Sharing | Yes |
| Also runs on | iPad, Apple Vision |
| App Privacy | **Data Used to Track You:** Purchases, Identifiers, Usage Data. **Linked to You:** Contact Info (the developer's advertising or marketing). **Not Linked:** Purchases, Identifiers, Usage Data, Diagnostics (third-party advertising; analytics) |
| Age rating | 9+, "Contains: Advertising; Health or Wellness Topics" |
| Badges | Editors' Choice; featured in a fitness-toolkit story |

All 26 version-history entries on the page fall between August and December 2026. Feature releases among
them:
- **8.0 (2026-09-10):** the WaterMinder Coach, an AI chat that logs drinks, creates cups and runs about
  30 in-app actions.
- **8.2 (2026-10-15):** support for the foldable iPhone, water physics, a Liquid Glass History, and redesigned
  sharing and smart reminders. Other drinks log faster on the Watch.
- **8.3 (2026-10-22):** Poke and Cheer for friends, a Friends widget, and actions from the notification.
- **8.3.4 (2026-11-06):** automatic weather through WeatherKit (Premium), a capsule character, hiding cups,
  and a caffeine-metabolism chart toggle.

### 2) Business model

- **Upfront price:** free today.
- **Premium:** an auto-renewing subscription with a 7-day free trial
  ([lookup](https://itunes.apple.com/lookup?id=653031147&country=us)).
- **In-App Purchases on the US page**, in page order
  ([page](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147)):
  1. WaterMinder Premium Yearly $14.99
  2. WaterMinder Premium Yearly $29.99
  3. WaterMinder Premium Yearly $29.99
  4. WaterMinder Yearly Offer $7.49
  5. WaterMinder Monthly $2.99
  6. Tip Jar Subscription $0.99
  7. Small Tip $1.99
  8. WaterMinder Premium Yearly $23.99
  9. WaterMinder Premium Yearly $14.99
  10. WaterMinder Yearly $19.99
- **Billing periods** come from the names: monthly ($2.99); yearly ($7.49 offer to $29.99); a recurring
  $0.99 tip; a one-time $1.99 tip.
- **Products beyond the page's ten.** A price tracker's snapshot of 2026-08-27 also lists Remove Ads $0.99
  and a $19.99 Premium Yearly, and no lifetime product
  ([apppricinglab](https://apppricinglab.com/iap/apple/653031147)).
- **How the model changed** (review evidence):
  - **2017–21: paid upfront.** Reviewers paid $4.49 in the Australian store (2018), £4.99 (2019, 2021) and
    about 7–9 in local currency (2020).
    A Tip Jar unlocked characters beyond the first ten, which some resented as paying twice.
  - **2023: subscription.** A paying reviewer calls the annual fee small.
  - **2024: ads.** A developer reply says the free version now has ads, removable with the Remove Ads product
    or with Premium.
  - **2025: trial paywall at first launch.** An Australian review describes a forced 7-day trial into about
    A$49 a year, followed by pressure toward a A$4.99 monthly plan.
- **Ads:** yes.
  - Banners and full-screen ads, including when logging a drink (2026).
  - Notifications that advertised the developer's other apps (2024).
- **Where the paywall appears:**
  - the trial screen at first launch (2025);
  - locked features: challenges, other drinks, the weather goal;
  - ads in the free tier.
- **Disputed sign-up.** A 2025 reviewer says setup sent them to an outside sign-up page with a pre-ticked
  monthly charge. The developer denies any such redirect, and the claim is unverified.

| Feature | Free | Premium | Evidence |
|---|---|---|---|
| Log water with cups | ✓ (with ads) | | 2024–26 reviews of free use |
| Ad-free | | ✓ (or Remove Ads $0.99) | developer reply 2024; price tracker |
| Automatic weather goal (WeatherKit) | | ✓ | version history 8.3.4 |
| Challenges, other drink types | | ✓ | a 2023 reviewer weighing Premium |
| Watch app, complications, widgets, Siri, Health, friends, AI Coach, characters | not stated | not stated | |
| Tips | | optional ($0.99 recurring, $1.99 once) | IAP list |

### 3) Features

Sources: listing and version history
([page](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147)).

- **Logging.**
  - Predefined cups, and custom cups with a size, icon, colour and drink type; cups can be hidden.
  - Logging from the notification (8.3).
  - The AI Coach logs drinks by chat (8.0).
  - Watch logging.
- **Drinks.** Other drink types colour the body figure according to their hydration impact. A
  caffeine-metabolism chart (8.3.4). Caffeine was added by 2021, per a reviewer.
- **Goal.** Built from Apple Health data (the listing names weight, sex and date of birth). Automatic weather
  is Premium.
- **Reminders.** Advanced and smart reminders, redesigned in 8.2.
- **Widgets, Watch, Siri, Live Activity.**
  - Standalone Watch app with complications.
  - Home Screen, Lock Screen and Friends widgets.
  - Siri Shortcuts.
  - No Live Activity found.
- **Apple Health and sync.** Apple Health integration. iCloud sync: the developer tells reviewers to turn it
  on for the Watch to sync.
- **History and insights.** Stats and insights; a Liquid Glass History (8.2).
- **Gamification and social.**
  - 50+ characters, challenges, achievements and streaks.
  - Sharing progress with friends, plus Poke and Cheer (8.3).
  - iMessage stickers.
- **Personalisation.** Dark mode, app-icon change, ring layout, water physics. Units: US oz, UK oz, litres,
  millilitres.

### 4) Reviews

- **Sample.** 10 per storefront, 100 in all.
- **Date span.** 2017-10-08 to 2026-12-03.
- **By year.** 2017: 5 · 2018: 3 · 2019: 12 · 2020: 13 · 2021: 10 · 2022: 3 · 2023: 8 · 2024: 9 ·
  2025: 8 · 2026: 29.

| cc | dates | cc | dates |
|---|---|---|---|
| us | 2017-11-30 – 2026-10-07 | ie | 2019-07-16 – 2026-11-29 |
| gb | 2019-04-13 – 2024-03-23 | in | 2019-06-23 – 2026-10-31 |
| ca | 2017-10-08 – 2025-03-05 | sg | 2018-11-26 – 2026-10-16 |
| au | 2018-01-27 – 2026-11-20 | za | 2024-02-09 – 2026-12-03 |
| nz | 2017-10-12 – 2026-11-01 | ph | 2019-01-21 – 2026-10-17 |

- **Sample rating mix vs lifetime.** Sample: 5★ 63, 4★ 12, 3★ 10, 2★ 5, 1★ 10 (1–2★ 15%). Lifetime 1–2★
  share: 3.0%. The sample's older reviews describe the paid-app era.
- **Developer replies:** 96 of 100.
- **Young users:** none evident in the sample.

Theme counts (script, all 100 reviews):

| Theme | P | C | R | | Theme | P | C | R |
|---|---|---|---|---|---|---|---|---|
| watch | 23 | **15** | 2 | | goal | 4 | 0 | 3 |
| design | 20 | 1 | 1 | | support | 4 | 2 | 0 |
| simplicity | 20 | 0 | 0 | | price_high (P = fair) | 4 | 8 | 0 |
| reminders_reliability | 12 | 4 | 0 | | bugs (P = stable) | 4 | **23** | 0 |
| drinks | 10 | 1 | 3 | | widget | 3 | 6 | 0 |
| cups | 9 | 2 | 1 | | siri_shortcuts | 3 | 0 | 2 |
| reminders_control | 7 | 3 | 6 | | paywall_basic | 2 | 5 | 0 |
| gamification | 6 | 2 | 5 | | wants_lifetime | 2 | 0 | 1 |
| health_sync | 5 | 1 | 6 | | reminders_annoying (P = gentle) | 2 | 0 | 0 |
| history_stats | 5 | 0 | 2 | | onboarding | 1 | 3 | 1 |
| sync_backup | 1 | **11** | 0 | | ads | 0 | 3 | 0 |
| trial_billing | 0 | 2 | 0 | | edit_logs | 0 | 2 | 1 |
| units | 0 | 2 | 0 | | social | 0 | 1 | 1 |
| bait_switch | 0 | 1 | 0 | | privacy | 1 | 0 | 0 |
| other:misleading_listing | 0 | 2 | 0 | | other:accessibility / medical_need / tips_education | 1 each | 0 | 0 |
| other:bloat / promo_notifications / pushy_upsell / repetitive | 0 | 1 each | 0 | | other:day_cutoff | 0 | 0 | 1 |

Every codebook theme is mentioned at least once. 7 reviews carry no theme tag.

**Top complaints** (paraphrased):
- **Bugs and the Watch (23, 15), sync (11), widgets (6).** Over many years: complications that don't update or
  vanish, a widget that doesn't register a drink, the iPhone and Watch disagreeing, crashes, and data loss.
  The usual fix offered is reinstalling and restarting. "I consider this the biggest waste of money"
  (2020, paid).
- **Price (8) and paywall (5).** Paid upfront and then asked for tips: "Great but beware paying twice" (2021).
  The subscription is called expensive. "Disgusting revenue grabbing behaviour" (2025, over the first-launch
  trial).
- **Reminders (4 reliability, 3 control).** Reminders stop arriving, or fire right after a drink was logged.
- **Ads (3) and a free feature moved to paid (1).** Ads appeared in a free app people had used for years.
  "I cannot log a single entry without a full screen ad popping up" (2026).
- **Onboarding (3), trial billing (2).** The first-launch trial paywall, and the disputed outside sign-up.
- **Others:** misleading listing (2), units (2), editing (2), support (2), cups (2), game (2), and one each
  for drinks, social, Apple Health, design, bloat, promo notifications and repetitive copy.

**Top requests:**
- smarter reminders (6): aware of the last drink, mute until tomorrow, finer intervals;
- more Apple Health data (6), such as sugary drinks recorded correctly;
- game ideas (5): more achievements and clearer descriptions;
- a weather-based goal (3), more drinks (3), Watch improvements (2), Siri (2), history (2);
- one each: day cut-off, undo, social, onboarding, cups, a one-off purchase.

**Paying users** (10 say they paid, 7 imply it):
- **Era.** 13 of the 17 date from 2017–21, when the app was sold upfront.
- **What they paid for**, most often:
  - Watch logging and the complication (about 7);
  - reminders (about 3);
  - drink types sent to Apple Health;
  - characters.
- **Verdicts:** 7 positive, 9 negative, 1 pending.
- **Positive:**
  - "Well worth the small annual fee." (2023), for reminders that adapt, quick Watch entry and the filling
    figure;
  - a bargain upfront (2019);
  - worth it for the drink types sent to Apple Health and for VoiceOver (2021);
  - worth it once support fixed the Watch app (2020);
  - worth the price for the best complication of its time (2017);
  - worth getting (2020);
  - glad to pay once instead of subscribing (2024).
- **Negative:**
  - wanted refunds over a complication that didn't log or sync (2019, 2021);
  - widget and complication never synced: a waste (2020);
  - reminders stopped after a few weeks (2020);
  - not worth about $7 because reminders ignore the last drink (2020);
  - paid upfront and then asked for tips (2020, 2021);
  - believed only US ounces existed (2018);
  - paying for an app whose sounds and multi-device use fail (2025).
- **Pending:** bought for a Watch, which crashed until it was reinstalled (2026).

**Developer replies** (96), paraphrased:
- Short thanks, and troubleshooting steps: remove and reinstall the Watch app, restart both devices, turn on
  Background App Refresh and iCloud sync. Support tickets or email.
- 2021: offered a free promo code for the Tip Jar features to a reviewer who resented paying twice.
- 2024: explained that ads now fund the free version, and pointed to Remove Ads or Premium.
- 2025: denied the outside sign-up.
- 2026: said a weather-based goal idea would go to the team. Automatic weather shipped as Premium in 8.3.4
  five days later.
- 2026 replies are signed by the team.

### 5) Signals for a privacy-first, one-tap tracker

- **Watch reliability decides paid satisfaction.** There are 15 Watch complaints and 23 bug complaints, most
  about complications and widgets that don't update or sync. Three paying reviewers wanted refunds or called
  the app a waste after the complication failed. A one-tap Watch log that always shows the phone's total is a
  wedge.
- **Reminders must know about the last drink and the goal.** Asked for 6 times, and complained about when a
  reminder arrives right after a logged drink.
- **Changing the monetisation costs trust.** Paid upfront, then tips, then ads and a trial paywall at first
  launch. Ads on the logging path produced the angriest recent reviews, and the privacy labels now show
  tracking. Never put ads or a prompt between the tap and the logged drink.
- **Health accuracy and accessibility earn loyalty.** A paying reviewer valued drink types sent correctly to
  Apple Health, and VoiceOver. Requests for more Apple Health data (6) show the same.

**Gaps.**
- No public page gives WaterMinder's free/Premium split, beyond the weather goal and one reviewer's mention
  of challenges and drinks.
- A search summary mentioned a one-time Premium product in another storefront's listing. Neither Apple's
  US page nor the price tracker shows one, so it is **unverified**.
- Whether the AI Coach, the friends features and the Watch app need Premium is unknown.
- Whether a lifetime option is shown in the app today is unknown.

---

## 3. Plant Nanny Cute Water Tracker (SPARKFUL INC., id 1424178757)

Sources:
- [lookup](https://itunes.apple.com/lookup?id=1424178757&country=us)
- [US product page](https://apps.apple.com/us/app/plant-nanny-cute-water-tracker/id1424178757)
- [reviews](https://apps.apple.com/us/app/id1424178757?see-all=reviews) (and 9 other storefronts)

### 1) Snapshot

| Field | Value |
|---|---|
| US ratings | 106,864 at 4.7 on the page; lookup: 106,862, 4.721 |
| Histogram | 5★ 85,039 (79.6%) · 4★ 16,111 (15.1%) · 3★ 4,221 (3.9%) · 2★ 694 (0.6%) · 1★ 799 (0.7%) → 1–2★ **1.4%** |
| First release | 2019-01-17 |
| Last update | 6.28.0, 2026-11-15 |
| Minimum OS | iOS 15 |
| Genres | Health & Fitness; Entertainment |
| Languages | 5 (English, Japanese, Korean, Simplified and Traditional Chinese) |
| Apple Watch app | Yes (watchOS 9). Reviewers up to 2026 say it can't log water |
| Widgets | Yes (listing); a premium widget is a subscription benefit |
| iMessage | No |
| Family Sharing | No |
| Also runs on | iPad |
| App Privacy | **Data Used to Track You:** Identifiers. **Linked to You:** Contact Info, Identifiers (other purposes). **Not Linked:** User Content, Identifiers, Usage Data, Diagnostics (third-party advertising; analytics; other) |
| Age rating | 13+, "Contains: Advertising" (the lookup still shows 12+) |
| Badges | No Editors' Choice badge |

The latest What's New: 6.27.0 to 6.28.0 add support for foldable iPhones, and the 2026 entries are mostly
stability fixes. 6.24.0 (2026-03-18) added the "Expedition H2O" levels, plants and garden decor.

### 2) Business model

- **Upfront price:** free.
- **In-App Purchases on the US page**, in page order
  ([page](https://apps.apple.com/us/app/plant-nanny-cute-water-tracker/id1424178757)):
  1. SPARKFUL - Monthly Plan $7.99
  2. SPARKFUL - Annual Plan $69.99
  3. Watering Can $1.99
  4. Featured $1.99
  5. Pile of Clovers $1.99
  6. Pack of Clovers $4.99
  7. SPARKFUL - Biannual Plan $44.99
  8. Bottle of Clovers $19.99
  9. Forest Park Pack $3.99
  10. SPARKFUL - Monthly Plan $3.99
- **Billing periods.** Monthly and annual come from the names. "Biannual" presumably means every six months,
  but no page confirms it. There is no lifetime plan.
  - SPARKFUL's pricing note names a monthly and an annual plan, with prices raised in some countries from
    2024-01-01. It gives no US prices
    ([SPARKFUL](https://sparkful.app/help/articles/2024-regional-pricing-update-for-sparkful-subscription)).
  - Reviewers report about $10 a month and $90–100 a year in Canada (2022, 2026), and £70 a year in Britain
    (2026).
- **Trial:** none stated. One 2023 reviewer tried a free trial.
- **Ads:** yes.
  - The age rating says "Contains: Advertising".
  - The subscription removes ads in all SPARKFUL apps, but rewarded ads stay
    ([sparkful.app/subscription](https://sparkful.app/subscription)).
  - Clovers, the in-game currency, can be earned by watching ads.
- **Where the paywall appears** (review evidence):
  - a subscription screen at first launch whose close button a reviewer missed (2024);
  - a subscription prompt or ad after every water log (2023, 2024);
  - two subscription icons and an ads-for-coins button on the main screen (2024);
  - pop-up ads on opening and on logging (2026).
- **How the model changed.** Updates in 2021 and mid-2023 moved plant species, some of which users had
  already been growing, behind the subscription. Per one reviewer, the 2023 update also replaced the seed
  and sunshine currencies with clovers earned through ads.

| Feature | Free | Subscription | Evidence |
|---|---|---|---|
| Log water, reminders, calculated goal | ✓ | | listing; reviews |
| Plants | a starter set (6 species after 2023, per reviews) | 42+ plants | SPARKFUL page; reviews |
| Custom daily water goal | | ✓ | SPARKFUL page |
| Custom bedtime, all alert sounds, tailored nudges | | ✓ | SPARKFUL page; listing |
| Widget | a widget exists (tier not stated) | premium iOS widget | listing; SPARKFUL page |
| Advanced water log | | ✓ | listing |
| Ad-free | | ✓ (rewarded ads remain) | SPARKFUL page |
| Expedition H2O premium gifts, plant names in greenhouses | | ✓ | SPARKFUL page |
| Clovers, pots, decor | earned in play or through ads | or bought ($1.99–$19.99) | IAP list; reviews |

### 3) Features

Sources: listing, SPARKFUL page and reviews.

- **Logging.**
  - Tap, or press and hold, to water the plant.
  - A custom cup size. Several saved volumes are possible by 2021 per a reviewer, although others ask for
    more presets.
  - The listing names easy log editing, but reviewers (2019–21) say yesterday's water can't be logged.
- **Drinks.** None besides water evidenced. Reviewers (2020–21) asked for tea, juice and other drinks.
- **Goal.** Calculated from health data and exercise, with three difficulty levels. A custom daily goal is a
  subscription benefit. Weather- and illness-based goals are requested.
- **Reminders.** At intervals. Premium adds a custom bedtime, all alert sounds and tailored nudges.
  Reviewers want shorter or smarter intervals.
- **Widgets, Watch, Siri, Live Activity.** A widget, plus a premium widget. A Watch app that, per reviews,
  can't log. No Siri, Control Center or Live Activity found.
- **Apple Health and sync.** Apple Health sync (listing). A reviewer could not restore iCloud data from the
  older Plant Nanny version (2021).
- **History and insights.** Charts and monthly comparisons; an advanced water log for subscribers.
- **Gamification and social.** Plants with growth stages and variants, greenhouses, creatures, pots,
  missions, mini-challenges, rewards, streaks, and the Expedition H2O levels. No friends feature.
- **Personalisation.** Pots and garden decor, bought with clovers or as packs.

### 4) Reviews

- **Sample.** 10 per storefront, 100 in all.
- **Date span.** 2019-01-29 to 2026-05-25.
- **By year.** 2019: 17 · 2020: 17 · 2021: 8 · 2022: 18 · 2023: 15 · 2024: 15 · 2025: 4 · 2026: 6.
- **Language.** Three Singapore reviews are in Chinese.

| cc | dates | cc | dates |
|---|---|---|---|
| us | 2019-01-29 – 2024-11-04 | ie | 2020-04-29 – 2026-03-01 |
| gb | 2019-05-15 – 2026-01-03 | in | 2019-05-10 – 2025-06-09 |
| ca | 2019-01-29 – 2026-03-27 | sg | 2019-11-21 – 2026-05-25 |
| au | 2019-07-11 – 2024-10-28 | za | 2019-09-26 – 2025-05-15 |
| nz | 2019-02-10 – 2025-06-18 | ph | 2019-04-24 – 2024-12-18 |

- **Sample rating mix vs lifetime.** Sample: 5★ 52, 4★ 26, 3★ 15, 2★ 2, 1★ 5 (1–2★ 7%). Lifetime 1–2★
  share: 1.4%. Four reviews mention or show reviewing for an in-app reward such as a plant pot, and one of
  them warns that this inflates the ratings: "I was also kind of forced to do this for a plant pot" (2021).
- **Developer replies:** 28 of 100. Nearly all are one of two templates posted in June 2023: a thank-you, or
  a pointer to support in Settings. None addresses the paywall complaints.
- **Young users:** roughly 5 in 100 reviews (about 4–7, judged from wording only) seem to come from young
  users.

Theme counts, P / C / R. **The "51–100 (hand)" column was tallied by hand**; the totals include it.

| Theme | 1–50 (script) | 51–100 (hand) | **Total** |
|---|---|---|---|
| gamification | 26 / 6 / 8 | 23 / 6 / 5 | **49 / 12 / 13** |
| design | 15 / 5 / 0 | 19 / 0 / 1 | **34 / 5 / 1** |
| reminders_reliability | 4 / 0 / 0 | 11 / 1 / 0 | **15 / 1 / 0** |
| simplicity | 8 / 2 / 1 | 2 / 0 / 0 | **10 / 2 / 1** |
| paywall_basic (P = generous) | 5 / 4 / 0 | 1 / 7 / 0 | **6 / 11 / 0** |
| cups | 6 / 4 / 3 | 0 / 1 / 2 | **6 / 5 / 5** |
| goal | 4 / 1 / 4 | 0 / 0 / 2 | **4 / 1 / 6** |
| reminders_control | 3 / 2 / 3 | 1 / 2 / 2 | **4 / 4 / 5** |
| ads (P = tolerable or none) | 1 / 7 / 1 | 2 / 2 / 0 | **3 / 9 / 1** |
| price_high | 0 / 6 / 0 | 0 / 3 / 0 | **0 / 9 / 0** |
| bugs | 0 / 4 / 0 | 0 / 5 / 0 | **0 / 9 / 0** |
| bait_switch | 0 / 3 / 0 | 0 / 3 / 0 | **0 / 6 / 0** |
| edit_logs (backdate, undo) | 0 / 1 / 1 | 0 / 1 / 4 | **0 / 2 / 5** |
| watch | 0 / 2 / 4 | 0 / 0 / 0 | **0 / 2 / 4** |
| drinks | 0 / 0 / 2 | 0 / 0 / 1 | **0 / 0 / 3** |
| history_stats | 0 / 0 / 0 | 2 / 0 / 2 | **2 / 0 / 2** |
| wants_lifetime | 0 / 0 / 2 | 0 / 0 / 0 | **0 / 0 / 2** |
| sync_backup | 0 / 1 / 0 | 0 / 1 / 0 | **0 / 2 / 0** |
| widget | 1 / 0 / 0 | 0 / 0 / 0 | **1 / 0 / 0** |
| onboarding | 0 / 0 / 0 | 0 / 1 / 0 | **0 / 1 / 0** |
| other:logging_friction | 0 / 2 / 0 | 0 / 2 / 0 | **0 / 4 / 0** |
| other:review_incentive | 0 / 2 / 0 + 1 N | 1 N | **0 / 2 / 0 + 2 N (4 reviews)** |
| other:pushy_upsell | 0 / 2 / 0 | 0 / 1 / 0 | **0 / 3 / 0** |
| other:tips_education | 4 / 0 / 0 | 0 | **4 / 0 / 0** |
| other:medical_need | 2 / 0 / 0 | 1 / 0 / 0 | **3 / 0 / 0** |
| other:neurodivergent (motivation) | 2 / 0 / 0 | 1 / 0 / 0 | **3 / 0 / 0** |
| other:original_version (keep or merge the older app) | 0 / 0 / 3 | 0 | **0 / 0 / 3** |
| other:guilt_free | 2 / 0 / 0 | 0 | **2 / 0 / 0** |
| other:messaging_tone / help_faq / translation | 0/0/0 · 0/0/1 · 0/1/0 | 0/1/0 · 0 · 0 | **0/1/0 · 0/0/1 · 0/1/0** |

No mentions: trial_billing, reminders_annoying, health_sync, siri_shortcuts, social, units, privacy, support.
One review carries no theme tag.

**Top complaints** (paraphrased, totals):
- **The game itself (12).** Confusing currencies, plants that are too expensive in clovers, too few plants,
  repeating creatures.
- **Paywalled plants (11)** and **plants moved behind the subscription (6).** Species users had saved up for,
  or were already growing, became subscription-only. This drew 1★ reviews from long-streak users: "taking
  the features I already had away from the users" (2023).
- **Ads (9) and pushy prompts (3).** An ad or subscription prompt after every log, scam-like pop-up ads:
  "you get a subscription prompt every. single. time. you. record." (2024).
- **Price (9).** "£70 a year for a tracking app is ridiculous" (2026). "In what world does this app have
  better value than Netflix?" (2022).
- **Bugs (9)** (slow loading, freezes, battery drain) and **logging friction (4)** (splash screen, button
  delay, hold-to-log, a first-drink pop-up).
- **Others:** cup presets (5), reminder intervals (4), design (5).

**Top requests:**
- game ideas (13): a streak repair, choosing the next plant, more customisation;
- a goal that adapts to weather, season or illness (6);
- more cup presets (5), and reminders at shorter or smarter intervals (5);
- backdating or undo (5);
- logging from the Watch (4);
- other drinks (3);
- keeping or merging the original app (3);
- a one-time purchase to unlock everything or remove ads (2);
- a log of drink times (2).

**Paying users:** none in the sample says they paid.
- One tried the free trial in 2023 and declined: not worth it for more plants and a few clovers, and they
  would pay once to unlock everything and remove ads.
- Several free users say they would pay to support the developers if it were cheaper or a one-time purchase.
- Resentment is about the subscription's price, and about content that was free being moved behind it.

### 5) Signals for a privacy-first, one-tap tracker

- **Caring for something works, but Plant Nanny charged for the motivation.** Gamification earns 49 praise
  mentions. Taking previously free plants away (6 bait-and-switch) produced its angriest reviews. Never remove
  what users already had.
- **Anything between the tap and the log is a reason to quit.** Ads or prompts after each log, splash screens,
  hold-to-log, slow loading: friction 4, ads 9, prompts 3, bugs 9. A one-tap path with nothing after it is a
  real difference.
- **About $70 a year for a tracker is resented.** 9 price complaints, no paying reviewer in the sample, and
  the custom goal is paywalled.
- **Basics are missing:** backdate and undo (5 requests), logging from the Watch (4), drinks (3). A tracker
  that does them free can win on them.
- **Don't treat Plant Nanny's 4.7 as a clean benchmark.** Rewards for reviews inflate it (4 reviews show the
  practice).

**Gaps.**
- Whether "Biannual" bills every six months, and the trial's length, are not stated publicly.
- The exact free/paid line for widgets and the advanced water log is unclear.
- Whether the Watch app logs water in 2026: the latest review that says it can't is from January 2026.
- No paying user in the sample.

---

## Cross-app: Waterllama · WaterMinder · Plant Nanny

### Feature matrix

Each cell is free / paid / no / unknown. "Unknown" means the feature is known or likely to exist, but its tier
isn't stated. Sources are the sections above.

| Feature (codebook) | Waterllama | WaterMinder | Plant Nanny |
|---|---|---|---|
| Log water | free | free (with ads) | free (with ads) |
| No ads | free (no ads) | paid (Premium or Remove Ads $0.99) | paid (subscription; rewarded ads stay) |
| reminders_control: smart or scheduled reminders | free | unknown (smart reminders exist) | free intervals; bedtime and nudges paid |
| Reminder sounds | paid | unknown | paid |
| Log from a reminder | unknown (exists since 1.87) | unknown (exists since 8.3) | unknown |
| widget: Home Screen | unknown (exists) | unknown (exists) | unknown (exists); premium widget paid |
| widget: Lock Screen | free | unknown (exists) | unknown |
| widget: quick-add / interactive | unknown (XL/L quick-add) | unknown | unknown |
| watch: app | free (inferred: Watch reminders free) | unknown (standalone app) | free, but can't log (per reviews) |
| watch: complication | unknown (exists) | unknown (exists) | unknown |
| health_sync: Apple Health | free | unknown (exists) | unknown (exists) |
| siri_shortcuts: Siri, Shortcuts | unknown (exists) | unknown (exists) | no evidence |
| siri_shortcuts: Control Center | unknown (exists) | no evidence | no evidence |
| siri_shortcuts: Live Activity | unknown (exists) | no evidence | no evidence |
| drinks: drinks besides water | paid | paid (per a 2023 reviewer) | no evidence (requested) |
| drinks: custom drinks | paid | unknown (custom cups take a drink type) | no evidence |
| drinks: caffeine | unknown (exists) | unknown (exists) | no evidence |
| cups: custom sizes | unclear (listed free and paid) | unknown (exists) | free (custom cup) |
| goal: calculator | free | unknown (from Apple Health data) | free |
| goal: set your own | free | unknown | paid |
| goal: weather-aware | paid (likely; one reviewer) | paid | no (requested) |
| history_stats: history, charts | free calendar; charts unknown | unknown (exists) | free basic; advanced log paid |
| history_stats: recaps, AI insights | unknown (monthly and AI recaps) | unknown (AI Coach) | no evidence |
| history_stats: export | unknown | unknown | unknown |
| edit_logs: edit, delete | paid | unknown | unknown (listing names editing) |
| edit_logs: backdate | unknown | unknown | no (reviews 2019–21) |
| gamification: characters or plants | 1 free, 100+ paid | unknown today (tip-locked in 2021) | starter set free, 42+ paid |
| gamification: challenges | paid | paid (per a 2023 reviewer) | unknown (missions exist) |
| gamification: streaks, achievements | free | unknown (exist) | unknown (exist) |
| social: friends, sharing | no (iMessage stickers only) | unknown (friends, Poke and Cheer) | no |
| design: themes, icons, dark mode | unknown (icons, widget colours; no in-app dark mode) | unknown (dark mode, icons) | paid or earned (pots, decor) |
| sync_backup: sync between devices | no (developer, 2024) | unknown (iCloud sync) | unknown |
| units: oz / ml | free | unknown (US oz, UK oz, L, ml) | unknown |
| privacy: label | no tracking; nothing linked | tracking; contact info linked | tracking; contact info and identifiers linked |
| Family Sharing | yes | yes | no |
| Lifetime / one-time option | yes | no (today) | no |
| Weekly plan | no | no | no |
| Languages | 22 | 24 | 5 |

### Combined theme table

Counts are P / C / R per app, 100 reviews each. **The Plant Nanny column includes 50 reviews tallied by
hand**; see its table.

| Theme | Waterllama | WaterMinder | Plant Nanny* |
|---|---|---|---|
| paywall_basic (P = generous) | 8 / **14** / 0 | 2 / 5 / 0 | 6 / **11** / 0 |
| price_high (P = fair) | 13 / 6 / 0 | 4 / 8 / 0 | 0 / 9 / 0 |
| wants_lifetime | 13 / 0 / 1 | 2 / 0 / 1 | 0 / 0 / 2 |
| trial_billing | 0 / 0 / 0 | 0 / 2 / 0 | 0 / 0 / 0 |
| bait_switch | 0 / 0 / 0 | 0 / 1 / 0 | 0 / 6 / 0 |
| ads (P = none or tolerable) | 3 / 0 / 0 | 0 / 3 / 0 | 3 / 9 / 1 |
| reminders_reliability | 4 / 0 / 0 | 12 / 4 / 0 | 15 / 1 / 0 |
| reminders_control | 1 / 0 / 2 | 7 / 3 / 6 | 4 / 4 / 5 |
| reminders_annoying (P = gentle) | 8 / 0 / 0 | 2 / 0 / 0 | 0 / 0 / 0 |
| widget | 13 / 1 / 2 | 3 / 6 / 0 | 1 / 0 / 0 |
| watch | 13 / 1 / 3 | 23 / **15** / 2 | 0 / 2 / 4 |
| health_sync | 5 / 0 / 0 | 5 / 1 / 6 | 0 / 0 / 0 |
| siri_shortcuts | 0 / 0 / 1 | 3 / 0 / 2 | 0 / 0 / 0 |
| drinks | 20 / 0 / 4 | 10 / 1 / 3 | 0 / 0 / 3 |
| cups | 4 / 0 / 1 | 9 / 2 / 1 | 6 / 5 / 5 |
| goal | 7 / 0 / 1 | 4 / 0 / 3 | 4 / 1 / 6 |
| history_stats | 2 / 0 / 3 | 5 / 0 / 2 | 2 / 0 / 2 |
| edit_logs | 1 / 1 / 2 | 0 / 2 / 1 | 0 / 2 / 5 |
| gamification | **36** / 1 / 2 | 6 / 2 / 5 | **49** / 12 / 13 |
| social | 0 / 0 / 0 | 0 / 1 / 1 | 0 / 0 / 0 |
| design | 34 / 1 / 7 | 20 / 1 / 1 | 34 / 5 / 1 |
| sync_backup | 0 / 2 / 1 | 1 / **11** / 0 | 0 / 2 / 0 |
| bugs (P = stable) | 1 / 4 / 0 | 4 / **23** / 0 | 0 / 9 / 0 |
| units | 0 / 0 / 0 | 0 / 2 / 0 | 0 / 0 / 0 |
| privacy | 0 / 0 / 0 | 1 / 0 / 0 | 0 / 0 / 0 |
| support | 2 / 0 / 0 | 4 / 2 / 0 | 0 / 0 / 0 |
| onboarding | 1 / 1 / 0 | 1 / 3 / 1 | 0 / 1 / 0 |
| simplicity | 26 / 0 / 0 | 20 / 0 / 0 | 10 / 2 / 1 |
| other:pushy_upsell | 0 / 6 / 0 | 0 / 1 / 0 | 0 / 3 / 0 |
| other:logging_friction | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 4 / 0 |
| other:review_prompt / review_incentive | 0 / 3 / 0 (prompts) | 0 / 0 / 0 | 0 / 2 / 0 + 2 N (rewards for reviews) |
| other:medical_need | 10 / 0 / 0 | 1 / 0 / 0 | 3 / 0 / 0 |
| other:tips_education | 2 / 0 / 0 | 1 / 0 / 0 | 4 / 0 / 0 |
| other:guilt_free | 2 / 0 / 0 | 0 / 0 / 0 | 2 / 0 / 0 |
| other:misleading_listing | 0 / 0 / 0 | 0 / 2 / 0 | 0 / 0 / 0 |
| Paying reviewers (says / implies) | 24 / 4 | 10 / 7 | 0 / 0 (1 trial) |
| Young users (share of sample) | about 2% | none evident | about 5% |

\* Plant Nanny: positions 0–49 counted by script, positions 50–99 tallied by hand.

### Cross-app observations

- **Pricing tracks sentiment.**
  - Waterllama: no ads, a one-time option, and nothing linked to the user. It has the highest rating, the
    lowest 1–2★ share and the happiest payers.
  - WaterMinder: a subscription plus ads.
  - Plant Nanny: a high subscription plus ads and consumables.

  The last two carry the tracking labels and most of the anger about ads and paywalls.
- **None charges for logging plain water itself, but each charges for something close to it:**
  - Waterllama: drinks and corrections;
  - WaterMinder: ad-free logging;
  - Plant Nanny: the goal and the motivating content.

  The complaints follow exactly those lines.
- **The Watch separates them.** Waterllama's Watch is praised (13), WaterMinder's draws the most complaints
  (15 plus the bugs), and Plant Nanny's can't log.
- **Recurring requests across all three:** smarter, drink-aware reminders; weather or activity-aware goals;
  backdate, edit and undo; dark mode; more Apple Health data.
- **None sells a weekly plan.** Monthly prices run $0.99–$7.99; yearly plans $7.49–$69.99. Only Waterllama
  offers lifetime today.
