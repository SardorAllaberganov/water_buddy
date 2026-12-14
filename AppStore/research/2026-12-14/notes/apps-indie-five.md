# Indie water trackers on the App Store: five profiles (r4)

Drink Water Aquarium (id 1315396498, Andreas Budde) · Waterlogged — Drink More Water (id 352199775, Day Logger, Inc.) ·
Watercat: drink reminder (id 1579056677, Orange dog d.o.o.) · Water Tracker: Log & Reminder (id 1114617196, Ellisapps Inc.) ·
Hydro Coach - Drink Water App (id 1459692731, Wired Betterment)

**How this was gathered (2026-12-14, shared method).** For each app: Apple's lookup API (`country=us`), the public US
product page `apps.apple.com/us/app/id<ID>`, and the public "See all reviews" page in ten storefronts (us, gb, ca, au, nz,
ie, in, sg, za, ph). 60 requests, spaced ≥3 s, all returned HTTP 200 on the first attempt; none failed. Reviews were taken
only from the `{"$kind":"Review",…}` objects on those pages (decoded with `json.JSONDecoder().raw_decode`), deduped by id;
reviewer names were dropped and are not recorded here. No other review route was used. Every review was read and coded by
hand against the shared codebook (keyword seeds were hints only). The US product page's own 8 featured reviews were in
each app's US see-all set every time, so they add nothing.

**Coding conventions.** Each tag is praise (p), complaint (c) or request (r); a review can carry several tags, but a theme is
counted at most once per polarity per review. Two codebook themes need a stated reading: `wants_lifetime` p = praises the
app's one-time / no-subscription pricing, c = complains about a subscription model, r = asks for a one-time or lifetime
option; `reminders_annoying` p = praised as gentle or not nagging. `other:` labels used: `helps_drink_more` (says the app
made them drink more), `free` (praises that the app or its core is usable without paying), `no_guilt` (praises the absence
of punishment or pressure), `icon_badge` (app-icon badge showing water left), `third_party_sync` (MyFitnessPal / Fitbit),
`churned` (says they deleted it or left for another app), `purchase_restore` (purchase not recognised or lost on a new
device), `upsell_nag` (repeated upgrade prompts), `unclear_premium`, `good_value`, `custom_day_start` (day resets at a chosen
hour), `log_from_notification`, `pay_to_remove_ads`, `abandoned` (no updates for years), `accessibility`, `education` (fun
facts).

**Read every review sample with this caveat.** Apple's "featured" reviews are selected, not random, and skew old: four of
the five samples were written before each app's 2026 relaunch or redesign, so they describe features, prices and ads
that have since changed. Dates are given everywhere.

---

## 1. Drink Water Aquarium (id 1315396498, Andreas Budde)

### Takeaway
A free, ad-supported tracker in which every drink fills an aquarium and earns fish. It has the second-best rating in
this set (4.74★ from 3,614 US ratings, 1.2% 1–2★), and the reviews praise its rewards that never punish. It makes money
from ads, a $2.99 ad removal and a Pro subscription ($3.99/mo, $35.99/yr, 7-day trial) that includes the Watch app and
iCloud sync. No reviewer in the 24-review sample says they paid.

### 1) Snapshot
- **Ratings (US, lifetime):** 3,614 ratings, average 4.7 (lookup: 4.744) — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us); [page](https://apps.apple.com/us/app/id1315396498)
- **Histogram:** 5★ 2,867 (79.3%) · 4★ 629 (17.4%) · 3★ 74 (2.0%) · 2★ 29 (0.8%) · 1★ 15 (0.4%) → **1–2★ share 1.2%** — [page](https://apps.apple.com/us/app/id1315396498)
- **First release:** 2017-11-26. **Last update:** 2.1.3 on 2026-10-30, which adds iPhone Duo support — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us)
- **Languages:** 30 (English plus 29, incl. Arabic, Hindi, Japanese, Korean, Russian, Thai, Vietnamese, both Chinese) — [page](https://apps.apple.com/us/app/id1315396498)
- **Platforms:** iPhone and iPad (iOS/iPadOS 17+), Mac (M1+), Vision, **Apple Watch (watchOS 10+)**; 131.3 MB; Health & Fitness, Lifestyle — [page](https://apps.apple.com/us/app/id1315396498)
- **Watch app: yes** (compatibility lists Apple Watch; watch screenshots on the page). **Widgets: yes** — v1.8.5 (2023-05-20) added one. No iMessage, Family Sharing or Editors' Choice shown on the page — [page](https://apps.apple.com/us/app/id1315396498)
- **Age rating:** the page shows **18+**, its Contains list naming Advertising and Health or Wellness Topics; the lookup API still reports 17+ — [page](https://apps.apple.com/us/app/id1315396498); [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us)
- **App Privacy:** *Data Used to Track You* — Identifiers (Device ID), Usage Data (Product Interaction, Advertising Data). *Data Not Linked to You* — Device ID and Advertising Data for third-party and developer advertising; Product Interaction and Crash Data for analytics; Crash Data for app functionality. No *Data Linked to You* section — [page](https://apps.apple.com/us/app/id1315396498)
- **Update history:** version 2.0.0 (2026-09-30) was a large redesign: refreshed graphics and sounds, 129 new fish, 42 new backgrounds, better tablet support, dark/light themes and a hidden game. Fixes followed in October 2026 for a slow app and for fish animations. Before 2.0, the 1.8.x releases (December 2021 to April 2024) were mostly bug fixes and a few new fish, plus better iCloud sync (December 2022, May 2023) and the widget (May 2023). Nothing shipped between April 2024 and September 2026. The last version before that gap, 1.8.9, also carries Apple's standard note that Apple rebuilt the app to prepare for watchOS 27. Water Tracker's last version before its own gap carries the same note, so Apple appears to attach it to whichever version is current when it rebuilds an app (inference) — [page](https://apps.apple.com/us/app/id1315396498)

### 2) Business model
- **Upfront price:** Free — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us)
- **In-App Purchases (US):** Monthly Pro Subscription **$3.99** · Yearly Pro Subscription **$35.99** · Remove Ads **$2.99** — [page](https://apps.apple.com/us/app/id1315396498). Twelve monthly payments come to $47.88, so the yearly plan is about 25% cheaper (derived).
- **Trial:** the description says the subscription comes with a 7-day free trial — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us)
- **Ads:** yes. Shown by the age rating's Advertising entry, the advertising purposes in the privacy labels, and v1.8.7 (2024), which fixed ad-related bugs — [page](https://apps.apple.com/us/app/id1315396498). A 2018 review describes having to watch videos to earn new fish and backgrounds (rewarded video ads) — [us, 2018-12-27](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Where the paywall appears:** the evidence doesn't show it.

| Feature | Free | Pro ($3.99/mo or $35.99/yr) |
|---|---|---|
| Logging, aquarium, fish and background rewards, reminders, water diary | yes (reviews 2018–2026 describe these at no cost) | — |
| Ads | shown | removed (also via Remove Ads $2.99) |
| Apple Watch integration | — | yes |
| iCloud backup & sync across devices | — | yes |
| Name drink types; extra drink-type images | — | yes |
| Choose which fish swim; 15+ fish at once; all fish look like the main fish; choose when presents arrive | — | yes |
| Unlock all fish / all backgrounds immediately | earned over time | yes |
| Extra notification sounds | — | yes |
| Widget (v1.8.5) | tier not stated | tier not stated |

Pro contents come from the description — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us).

### 3) Features
- **Logging:** pick a preset or enter a custom amount; edit the volumes of your glass and bottle; each entry records its time; you can go back and add water you forgot — [us 2018-08-27, gb 2020-07-26, ca 2020-08-15](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Drinks:** drink types exist (Pro names them and adds images) — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us). Reviewers asked for juice, tea and coffee (2019) and for drinks counted by how much water they really give (2020); the current state can't be checked — [au 2019-06-04](https://apps.apple.com/au/app/id1315396498?see-all=reviews), [us 2020-12-27](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Goal:** set by the user, and the description tells users to ask a doctor. A 2025 reviewer complains the goal doesn't change when their weight does — [us 2025-06-16](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Reminders:** you choose the hours they run and how often; hourly alerts are praised — [us 2018-10-01, us 2021-01-16](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Widgets / Watch / Siri / Live Activity:** a widget (2023) and a Watch app (Pro). Nothing shows Siri, Shortcuts, complications or a Live Activity — [page](https://apps.apple.com/us/app/id1315396498)
- **Apple Health and sync:** the description doesn't mention Apple Health (a 2021 reviewer asked for it); iCloud backup and sync are Pro — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us); [us 2021-02-28](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **History:** a water diary of past days — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us)
- **Gamification and social:** the fish react to every sip, new fish arrive as gifts and presents, plus backgrounds and trophies. Fish don't die when you miss your goal (reviewers praise this). Version 2.0 added many more fish and backgrounds and a hidden game. No social features found — [lookup](https://itunes.apple.com/lookup?id=1315396498&country=us); [page](https://apps.apple.com/us/app/id1315396498)
- **Personalization:** backgrounds, the main fish, dark/light theme (2.0) and sounds; 30 languages — [page](https://apps.apple.com/us/app/id1315396498)

### 4) Reviews
- **Sample:** us 10 · gb 8 · ca 4 · au 2 · nz 0 · ie 0 · in 0 · sg 0 · za 0 · ph 0 → **24 unique** — [us](https://apps.apple.com/us/app/id1315396498?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1315396498?see-all=reviews), [ca](https://apps.apple.com/ca/app/id1315396498?see-all=reviews), [au](https://apps.apple.com/au/app/id1315396498?see-all=reviews). The sample is thin outside the US.
- **Date span:** 2017-12-07 → 2026-07-11 (2017: 2, 2018: 4, 2019: 1, 2020: 4, 2021: 4, 2023: 2, 2025: 4, 2026: 3). 7 are from the last 24 months. **Every one predates the 2.0.0 redesign (2026-09-30).**

| | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ | mean |
|---|---|---|---|---|---|---|---|
| Sample (n=24) | 16 (67%) | 4 (17%) | 1 (4%) | 2 (8%) | 1 (4%) | 12% | 4.33 |
| Lifetime US (n=3,614) | 79.3% | 17.4% | 2.0% | 0.8% | 0.4% | 1.2% | 4.74 |

| Theme | Praise | Complaint | Request | Reviews touching |
|---|---|---|---|---|
| price_high | 0 | 1 | 0 | 1 |
| ads | 0 | 2 | 0 | 2 |
| reminders_reliability | 2 | 0 | 0 | 2 |
| reminders_control | 2 | 0 | 0 | 2 |
| widget | 0 | 0 | 1 | 1 |
| watch | 0 | 0 | 2 | 2 |
| health_sync | 0 | 0 | 1 | 1 |
| drinks | 0 | 0 | 2 | 2 |
| cups | 3 | 0 | 2 | 5 |
| goal | 0 | 0 | 1 | 1 |
| history_stats | 1 | 0 | 0 | 1 |
| edit_logs | 1 | 0 | 0 | 1 |
| gamification | 13 | 0 | 3 | 14 |
| design | 8 | 1 | 0 | 9 |
| bugs | 0 | 0 | 1 | 1 |
| simplicity | 5 | 0 | 0 | 5 |
| other:free | 1 | 0 | 0 | 1 |
| other:helps_drink_more | 8 | 0 | 0 | 8 |
| other:no_guilt | 2 | 0 | 0 | 2 |

Not mentioned at all: paywall_basic, wants_lifetime, trial_billing, bait_switch, reminders_annoying, siri_shortcuts, social, sync_backup, units, privacy, support, onboarding. One review had no theme (a two-word compliment).

- **Top complaints:** (1) **ads, 2**: in 2018, an ad led to porn-type sites, and the videos watched to earn fish and backgrounds once ran long clips of a man talking about what sounded like a cult, which made one user delete the app — [ca 2018-03-02](https://apps.apple.com/ca/app/id1315396498?see-all=reviews), [us 2018-12-27](https://apps.apple.com/us/app/id1315396498?see-all=reviews). (2) **price, 1**: wants Pro but it is out of their price range — [gb 2025-03-06](https://apps.apple.com/gb/app/id1315396498?see-all=reviews). (3) **design, 1**: the fish flip like cardboard cut-outs — [us 2021-09-19](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Top requests:** (1) **more from the fish, 3**: customise and name each fish, add toys or treats (2023); give fish only when the day's goal is reached (2025); feed the fish and make them move like real fish, with fish that suffer if you don't drink (2021). (2) **Apple Watch, 2** (2021, 2023). (3) **cup sizes, 2**: custom amounts (2019); help working out what a bottle holds (2021). (4) **drink types, 2** (2019, 2020). (5) **one each:** the aquarium on the Home Screen or watch face (2023), writing to Apple Health (2021), a goal that follows weight (2025), clearing cached data for speed (2020) — same pages as above
- **Praise:** gamification 13 of 24, design (sounds, confetti, a calming water noise) 8, made them drink more 8, simplicity 5, cups 3, no punishment 2
- **Paying users:** none in the sample says they paid. One wants Pro but can't afford it (gb 2025), and a 2018 US reviewer celebrates that the app is free — [gb](https://apps.apple.com/gb/app/id1315396498?see-all=reviews), [us](https://apps.apple.com/us/app/id1315396498?see-all=reviews)
- **Developer replies:** 1 of 24. In 2018 the developer answered the porn-ad report: they take it seriously, asked for the incident to be sent to them, and said this should never happen with their Google ads — [ca](https://apps.apple.com/ca/app/id1315396498?see-all=reviews)
- **Quotes:** "so far the fish don’t die if you’re under your goal" (gb 2017); "I don’t need my phone telling me I failed on top of that" (us 2021); "I’d like the pro version but it’s out of my price range" (gb 2025)

### 5) Signals
- Rewards that never punish are what reviewers love: fish arrive as gifts, nothing dies, and two reviewers name the absence of guilt outright. Only one reviewer (2021) wants consequences, and the lifetime histogram is 96.7% 4–5★.
- Ads damage the reputation. Both ad complaints are about ad content (porn-type links, cult-like videos), not ad volume. An app with no ads avoids the risk entirely.
- Putting the Watch and sync behind a $35.99/yr Pro leaves no trace of paying users in the sample, and Watch was requested twice. The evidence doesn't show whether Pro sells.
- Reviewers want the delight where they glance, asking for the aquarium on the Home Screen, the watch face and widgets (2023). A character or level that lives in widgets and complications is the natural extension.
- The 2.0 relaunch (more content, dark mode, iPad) is too recent for the featured reviews to show its effect.

### Gaps
- Whether the widget, reminder options and basic drink types are free or Pro isn't stated. Apple Health support is unconfirmed: the description doesn't mention it, a web search found nothing, and the developer site lists no features — [drinkwateraquarium.com](https://drinkwateraquarium.com)
- No featured review was written after the 2.0 redesign.

---

## 2. Waterlogged — Drink More Water (id 352199775, Day Logger, Inc.)

### Takeaway
The oldest app here (2010) sells **one Premium unlock, $3.99 one-time, no subscription**, which adds smart and interval
reminders and sharing to Apple Health and Fitbit. Its 100-review sample shows loyal users who value logging with photos of
their own bottles and cups, and who explicitly praise the one-time price. It also shows years of broken paid integrations,
ads in the free tier, unanswered support and no Watch app. It has the lowest rating of the five (4.40★ from 3,360) and the
largest 1–2★ share (7.9%).

### 1) Snapshot
- **Ratings (US, lifetime):** 3,360 ratings, average 4.4 (lookup: 4.398) — [lookup](https://itunes.apple.com/lookup?id=352199775&country=us); [page](https://apps.apple.com/us/app/id352199775)
- **Histogram:** 5★ 2,225 (66.2%) · 4★ 691 (20.6%) · 3★ 177 (5.3%) · 2★ 89 (2.6%) · 1★ 178 (5.3%) → **1–2★ share 7.9%** — [page](https://apps.apple.com/us/app/id352199775)
- **First release:** 2010-01-28. **Last update:** 2.21 on 2026-05-13 — [lookup](https://itunes.apple.com/lookup?id=352199775&country=us)
- **Languages:** 14 (English, Dutch, French, Frisian, German, Italian, Japanese, Korean, Portuguese, Russian, Spanish, Swedish, Simplified and Traditional Chinese) — [page](https://apps.apple.com/us/app/id352199775)
- **Platforms:** iPhone and iPad (iOS 16+), Mac, Vision; **no Apple Watch**; 17.6 MB; Health & Fitness, Medical; the page's age rating is 9+ (Health or Wellness Topics) and the lookup's 4+ — [page](https://apps.apple.com/us/app/id352199775)
- **Watch app: no. Widgets: no evidence.** The description doesn't mention widgets, and a December 2024 review asks for one — [page](https://apps.apple.com/us/app/id352199775); [in 2024-12-20](https://apps.apple.com/in/app/id352199775?see-all=reviews)
- **App Privacy:** no tracking. *Linked to You*: Health & Fitness (Health), for App Functionality. *Not Linked*: Purchase History, Coarse Location, Device ID, Product Interaction and Other Diagnostic Data (Analytics); Crash Data and Other Diagnostic Data (App Functionality) — [page](https://apps.apple.com/us/app/id352199775)
- **Update history:** nothing between 2.18 (2021-12-22) and 2.19 (2026-05-06), a gap of about 4½ years. Releases 2.19–2.21 then came within a week. They repaired purchase and restore, steadied the smart reminders, and rewrote the store text to list only the integrations still supported (MyFitnessPal is no longer listed). Then they fixed Apple Health dates for entries logged on a past day, brought back the date arrows and missing labels in several languages, and made reminders more reliable — [page](https://apps.apple.com/us/app/id352199775)

### 2) Business model
- **Upfront price:** Free — [lookup](https://itunes.apple.com/lookup?id=352199775&country=us)
- **In-App Purchases (US):** Unlock Reminders **$3.99** · Lifetime Subscription **$3.99** · Unlock Reminders Sale **$2.99** · Unlock Reminders Discount **$0.99** · Unlock Reminders Gift **$0.00** — [page](https://apps.apple.com/us/app/id352199775)
- **Model:** the description calls Premium a one-time purchase with no subscription — [lookup](https://itunes.apple.com/lookup?id=352199775&country=us). No trial is stated.
- **Ads:** the current page discloses none: the age rating's Contains list names only Health or Wellness Topics, and no privacy label has an advertising purpose — [page](https://apps.apple.com/us/app/id352199775). Historically the free tier did show ads. Reviews from 2018–2022 describe pop-up and video ads after each entry, and v2.16 (2020) says the upgrade removes ads — [page](https://apps.apple.com/us/app/id352199775); [au 2018-05-21](https://apps.apple.com/au/app/id352199775?see-all=reviews). Whether any ads remain today can't be confirmed.
- **Where the paywall appears:** at reminders. The purchase is named Unlock Reminders, and reviewers from 2017, 2020 and 2025 say reminders (smart reminders in 2025) need the purchase. A 2023 UK reviewer says nothing could be used until they paid £3.99 — [ie 2017-08-21](https://apps.apple.com/ie/app/id352199775?see-all=reviews), [ie 2020-04-17](https://apps.apple.com/ie/app/id352199775?see-all=reviews), [gb 2025-01-09](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [gb 2023-08-04](https://apps.apple.com/gb/app/id352199775?see-all=reviews)
- **MyFitnessPal:** reviews from 2017 to 2026 say it was sold as part of the upgrade and stopped working, and the 2026 description no longer lists it — [us 2017-12-10](https://apps.apple.com/us/app/id352199775?see-all=reviews), [au 2024-03-23](https://apps.apple.com/au/app/id352199775?see-all=reviews), [lookup](https://itunes.apple.com/lookup?id=352199775&country=us)

| Feature | Free | Premium ($3.99 once) |
|---|---|---|
| Log with saved bottles, cups and photos; other drinks; oz/mL/L; goal and progress; simple history charts; celebrations | yes | yes |
| Daily reminder | made free in v2.1.3 (February 2016); not re-confirmed | yes |
| Smart reminders: nudges only when behind pace, quiet when on track | — | yes |
| Interval reminders | — | yes |
| Share to Apple Health and Fitbit | — | yes |
| No ads (historically) | ads (2016–2022 evidence) | removed |

Free and Premium contents are from the description and release notes — [lookup](https://itunes.apple.com/lookup?id=352199775&country=us); [page](https://apps.apple.com/us/app/id352199775). The developer site describes smart, daily and interval reminders, streaks, weather and location, and one-tap favourites, but no tiers or prices — [waterlogged.com](https://www.waterlogged.com)

### 3) Features
- **Logging:** saved containers with your own photos, one-tap logging, partial servings (half a bottle), any custom volume — [gb 2018-10-08](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [au 2024-06-30](https://apps.apple.com/au/app/id352199775?see-all=reviews)
- **Drinks:** other drinks (alcohol, tea, soda, juice) — [sg 2016-09-29](https://apps.apple.com/sg/app/id352199775?see-all=reviews). Reviews disagree on whether drinks are converted into the water they actually give: yes in 2018, no in 2022 — [gb 2018-10-08](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [us 2022-05-20](https://apps.apple.com/us/app/id352199775?see-all=reviews)
- **Goal:** set by hand, with no calculator. One reviewer prefers that (2019), another asks for one (2020) — [us 2019-03-14](https://apps.apple.com/us/app/id352199775?see-all=reviews), [za 2020-08-17](https://apps.apple.com/za/app/id352199775?see-all=reviews)
- **Reminders:** a sound of rushing water; reminders spread over a window you choose (for example 2 L between 9 and 6); smart reminders show how much is left; an app-icon badge shows the water still to drink — [gb 2024-08-02](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [sg 2020-06-16](https://apps.apple.com/sg/app/id352199775?see-all=reviews), [ie 2018-06-09](https://apps.apple.com/ie/app/id352199775?see-all=reviews)
- **Widgets / Watch / Siri / Live Activity:** none found. Apple Watch is the most requested missing feature (below)
- **Apple Health and sync:** Apple Health and Fitbit (Premium). Premium used to be tied to an account: in 2018–19 logins failed and no data was shared between iPhone and iPad — [us 2018-09-28](https://apps.apple.com/us/app/id352199775?see-all=reviews), [gb 2019-03-23](https://apps.apple.com/gb/app/id352199775?see-all=reviews)
- **History:** move between days with the date arrows, add to a past day, delete in history. Changing a logged amount or drink type isn't possible (2025) — [us 2020-06-10](https://apps.apple.com/us/app/id352199775?see-all=reviews), [in 2025-07-15](https://apps.apple.com/in/app/id352199775?see-all=reviews)
- **Gamification and social:** confetti when the goal is met; streaks, per the site — [us 2022-01-21](https://apps.apple.com/us/app/id352199775?see-all=reviews); [waterlogged.com](https://www.waterlogged.com). No social features.
- **Personalization:** the main display can be a bottle, a glass or a snowflake; dark mode since 2019; oz/mL/L. A blind reviewer praises how well it works with VoiceOver — [ph 2015-08-20](https://apps.apple.com/ph/app/id352199775?see-all=reviews), [gb 2025-01-09](https://apps.apple.com/gb/app/id352199775?see-all=reviews)

### 4) Reviews
- **Sample:** 10 distinct reviews in each of the 10 storefronts, none shared between storefronts → **100 unique** — e.g. [us](https://apps.apple.com/us/app/id352199775?see-all=reviews), [gb](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [in](https://apps.apple.com/in/app/id352199775?see-all=reviews), [ph](https://apps.apple.com/ph/app/id352199775?see-all=reviews)
- **Date span:** 2011-07-10 → 2026-03-22 (2011: 1, 2015: 2, 2016: 4, 2017: 4, 2018: 18, 2019: 16, 2020: 15, 2021: 5, 2022: 4, 2023: 10, 2024: 10, 2025: 8, 2026: 3). 12 are from the last 24 months. **All predate the May 2026 repair releases.**

| | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ | mean |
|---|---|---|---|---|---|---|---|
| Sample (n=100) | 52% | 18% | 14% | 5% | 11% | 16% | 3.95 |
| Lifetime US (n=3,360) | 66.2% | 20.6% | 5.3% | 2.6% | 5.3% | 7.9% | 4.40 |

| Theme | Praise | Complaint | Request | Reviews touching |
|---|---|---|---|---|
| paywall_basic | 0 | 5 | 0 | 5 |
| price_high | 0 | 1 | 0 | 1 |
| wants_lifetime | 5 | 0 | 0 | 5 |
| ads | 1 | 9 | 0 | 10 |
| reminders_reliability | 14 | 1 | 0 | 15 |
| reminders_control | 3 | 0 | 3 | 6 |
| reminders_annoying | 1 | 1 | 0 | 2 |
| widget | 0 | 0 | 1 | 1 |
| watch | 0 | 1 | 6 | 7 |
| health_sync | 6 | 3 | 0 | 9 |
| drinks | 6 | 0 | 5 | 9 |
| cups | 19 | 0 | 2 | 21 |
| goal | 9 | 0 | 2 | 11 |
| history_stats | 4 | 0 | 2 | 6 |
| edit_logs | 4 | 2 | 0 | 6 |
| gamification | 2 | 0 | 0 | 2 |
| design | 12 | 0 | 2 | 14 |
| sync_backup | 0 | 4 | 0 | 4 |
| bugs | 0 | 10 | 0 | 10 |
| units | 1 | 0 | 0 | 1 |
| privacy | 1 | 0 | 0 | 1 |
| support | 0 | 8 | 0 | 8 |
| onboarding | 0 | 0 | 1 | 1 |
| simplicity | 31 | 0 | 0 | 31 |
| other:third_party_sync | 2 | 9 | 0 | 11 |
| other:helps_drink_more | 27 | 0 | 0 | 27 |
| other:free | 5 | 0 | 0 | 5 |
| other:icon_badge | 4 | 0 | 0 | 4 |
| other:good_value | 3 | 0 | 0 | 3 |
| other:churned | 0 | 2 | 0 | 2 |
| other:purchase_restore | 0 | 2 | 0 | 2 |
| other:no_guilt | 1 | 0 | 0 | 1 |
| other:accessibility | 1 | 0 | 0 | 1 |
| other:abandoned | 0 | 1 | 0 | 1 |
| other:custom_day_start | 0 | 0 | 1 | 1 |
| other:log_from_notification | 0 | 0 | 1 | 1 |

Not mentioned at all: trial_billing, bait_switch, siri_shortcuts, social. One review had no theme.

- **Top complaints:**
  - **Bugs, 10:** constant crashes (2011, 2018, 2023), the app stopping working after an iOS update (2022), wrong goal maths (2019), and a badge that wouldn't stay off (2023).
  - **Ads, 9:** frequent pop-up and video ads, ads with no close button (2018), ads that play sound on silent (2020), diet-culture ads (2020).
  - **MyFitnessPal and Fitbit sync broken, 9** (2017–2026), five of them from people who had paid for it.
  - **Support never answers, 8.**
  - **Reminders behind the paywall, 5.**
  - **Account, login and multi-device sync failures, 4.**
  - **Apple Health sync wrong or broken, 3:** a past-day entry landed two days earlier in Health (2020); the 2025 and 2026 reviews say Health no longer syncs.
  - **Two each** for edits impossible, purchases lost on a new phone, and churn; **one each** for the price, reminders failing in silent mode, and no updates in four years.
  - Pages: [us](https://apps.apple.com/us/app/id352199775?see-all=reviews), [au](https://apps.apple.com/au/app/id352199775?see-all=reviews), [ca](https://apps.apple.com/ca/app/id352199775?see-all=reviews), [gb](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [ph](https://apps.apple.com/ph/app/id352199775?see-all=reviews)
- **Top requests:**
  - **An Apple Watch app, 6** (2019–2024). One more person demanded a refund over it (2021), and one long-time user left for another app because of it (2020).
  - **Drinks, 5:** favourites for other drinks, almond milk, a colour per drink, separate goals for water and for all fluids, the hydration value of each drink.
  - **Reminders, 3:** a reminder saying how much to drink by a given hour to stay on pace (2016; today's Premium smart reminders nudge only when you fall behind), set intervals, better schemes.
  - **Two each:** quick custom amounts, a goal calculator or pacing, a calendar of days the goal was met or a progress graph, more bottle pictures.
  - **One each:** a Home Screen widget (2024), logging straight from the reminder (2023), a custom time for the day to reset (2020), a tutorial (2017).
- **Praise:** simplicity 31, made them drink more 27, cups and containers with photos 19, reminders that work 14, design 12, goal 9, Health sync 6, drinks 6, one-time price 5, free 5, icon badge 4, editing logs 4, history 4, good value 3.
- **Paying users (19 explicit; 7 positive, 12 negative):**
  - *Worth it:* a 2011 top-up for graphs, called a bargain (ie). Reminders, Health and MyFitnessPal sync and no ads were worth the extra money (us 2019). A 5★ review titled as a Premium user's (ca 2020). Paid only to support the developer (us 2020). Paid to stop diet-culture ads (au 2020). A great lifetime price (au 2023). The lifetime price called a steal (gb 2025).
  - *Resented:* paid for MyFitnessPal or Fitbit integration that never worked or broke (us 2017, ph 2018, ca 2018, au 2024, ca 2026, all 1–3★). The upgrade wasn't applied or the account locked them out (sg 2018, us 2018). The purchase was lost on a new phone and they won't pay again (gb 2018). Paid £3.99 mainly to remove ads, found the Premium features weak and the multi-device sync missing (gb 2019). Wants a refund because there is no Watch app (ie 2021). Wasted money because reminders fail in silent mode (sg 2021). Resents an app that looks free and isn't (gb 2023).
  - *Implied but not stated:* one calls the app inexpensive (ph 2021); one is glad Premium needs no monthly subscription (za 2025); one complains the developer still charges for Premium features that no longer work (ca 2025).
  - Pages: [us](https://apps.apple.com/us/app/id352199775?see-all=reviews), [gb](https://apps.apple.com/gb/app/id352199775?see-all=reviews), [au](https://apps.apple.com/au/app/id352199775?see-all=reviews), [ca](https://apps.apple.com/ca/app/id352199775?see-all=reviews), [ie](https://apps.apple.com/ie/app/id352199775?see-all=reviews), [sg](https://apps.apple.com/sg/app/id352199775?see-all=reviews), [ph](https://apps.apple.com/ph/app/id352199775?see-all=reviews)
- **Developer replies:** 1 of 100. In 2020 the developer explained that the date arrows let you add to past days, and the reviewer raised the rating — [us 2020-06-10](https://apps.apple.com/us/app/id352199775?see-all=reviews)
- **Quotes:** "I have to pay for a reminder? Ridiculous." (au 2017); "I paid the £3.99 basically to get rid of the intrusive adverts" (gb 2019); "One button tracking should be added at reminder screen only" (in 2023); "The lifetime sub cost is a steal for what I use it for" (gb 2025); "No updates in 4yrs and no apple health support" (ca 2025, review title)

### 5) Signals
- A one-time price is the most praised business model in the whole set: 5 reviewers praise it (no subscription, a lifetime price called a steal). It is also why some buyers forgive the rough edges.
- Paywalling reminders in an app whose name promises reminders draws resentment that makes people leave. An app that keeps reminders free avoids the most common pricing complaint here.
- Paid integrations with outside services (MyFitnessPal, Fitbit) became the heaviest source of 1★ reviews once they broke and support went quiet. For a tiny team, Apple-only integrations and no accounts cut both the support load and the anger.
- Glanceable progress is loved even when it's crude. The icon badge with the water left earned 4 praises, and the requests for logging from the notification (2023) and for a widget (2024) point the same way: one-tap logging from wherever the user already is.
- The missing Watch app is the top request and a named reason for leaving or wanting a refund. A companion Watch app is expected, not a bonus.

### Gaps
- The free/Premium split for the daily reminder and the badge today, and whether any ads remain, can't be checked without the app.
- It's unclear whether the May 2026 fixes (Health dates, purchases, reminders) brought complainers back: no featured review postdates them.
- Web search found no Reddit or forum threads about the app. The developer's site lists features but no tiers or prices — [waterlogged.com](https://www.waterlogged.com)

---

## 3. Watercat: drink reminder (id 1579056677, Orange dog d.o.o.)

### Takeaway
A free tracker built around a cute cat. Its only purchase is **Disable ads for $0.99**, and it has the best rating of the
five (4.89★ from 1,381 US ratings, 93.6% 5★, 1.4% 1–2★). Reviewers praise the cat, the free features, the drink options and
the reminders, and ask for widgets and Siri. Ads arrived in late 2025 in what had been an ad-free app, and the label now
declares tracking identifiers. It is iPhone-only: no iPad, Watch, widget or Apple Health evidence.

### 1) Snapshot
- **Ratings (US, lifetime):** 1,381 ratings, average 4.9 (lookup: 4.891) — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us); [page](https://apps.apple.com/us/app/id1579056677)
- **Histogram:** 5★ 1,293 (93.6%) · 4★ 57 (4.1%) · 3★ 12 (0.9%) · 2★ 6 (0.4%) · 1★ 13 (0.9%) → **1–2★ share 1.4%**. Two of the raw counts carry floating-point noise (57.00000000000001 and 13.000000000000002), rounded here — [page](https://apps.apple.com/us/app/id1579056677)
- **First release:** 2021-08-31. **Last update:** 0.3.69 on 2026-11-13; version numbers are still 0.x — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us)
- **Languages:** 37 — [page](https://apps.apple.com/us/app/id1579056677)
- **Platforms:** iPhone and iPod touch (iOS 15+), Mac, Vision; **no iPad, no Apple Watch**; 92.4 MB; Lifestyle first, then Health & Fitness; 4+, with Advertising in its Contains list — [page](https://apps.apple.com/us/app/id1579056677); [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us)
- **Watch app: no. Widgets: no.** Reviewers asked for widgets in 2022 and twice in 2025, and no release note mentions one — [page](https://apps.apple.com/us/app/id1579056677)
- **App Privacy:** *Data Used to Track You* — Identifiers (User ID, Device ID). *Linked to You* — Analytics: User ID, Device ID, Other Diagnostic Data; App Functionality: Email Address, Name, Customer Support, User ID, Other Diagnostic Data. *Not Linked* — Analytics: Product Interaction, Other Usage Data, Crash Data — [page](https://apps.apple.com/us/app/id1579056677)
- **Update history:** the page shows 25 versions since January 2024, roughly monthly, nearly all noted only as general improvements and bug fixes. Version 0.3.64 (2026-04-08) added statistics by week, month and year — [page](https://apps.apple.com/us/app/id1579056677)

### 2) Business model
- **Upfront price:** Free. **In-App Purchases (US):** Disable ads **$0.99**, nothing else. **No subscription and no trial** — [page](https://apps.apple.com/us/app/id1579056677)
- **Ads:** yes (the Advertising age-rating entry, tracking identifiers). Reviews from August and December 2024 praise the absence of ads and paywalls. An October 2025 reviewer says ads quietly appeared the day before. The developer replied that the app is completely free, so some ads are needed, and that they can be turned off in Settings › Disable Ads — [us 2024-08-03, us 2024-12-15, us 2025-10-22](https://apps.apple.com/us/app/id1579056677?see-all=reviews)
- **Where the paywall appears:** none for features. The single purchase sits in Settings, according to the developer's reply above.

| Feature | Free | Paid ($0.99) |
|---|---|---|
| Every feature (logging, other and custom drinks, personalised goal, reminders, statistics, the cat) | yes | yes |
| Ads | shown (since about Oct 2025) | removed |

### 3) Features
- **Logging:** a short tap saves a glass; a long press changes the volume — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us)
- **Drinks:** drinks besides water, and your own custom ones — [us 2024-08-03, us 2025-07-14](https://apps.apple.com/us/app/id1579056677?see-all=reviews)
- **Goal:** worked out from gender and weight, then adjusted for the weather and for exercise. A reviewer asks for an adjustment when you're sick — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us); [us 2024-12-19](https://apps.apple.com/us/app/id1579056677?see-all=reviews)
- **Reminders:** you choose the window and how often, so it never wakes you at night. Every-30-minutes reminders are praised. One reviewer says reminders stop if the app isn't opened for a while (2024). The default notification sound is a meow, which can be changed — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us); [us 2026-08-13, us 2024-12-15](https://apps.apple.com/us/app/id1579056677?see-all=reviews); [ca 2025-12-28](https://apps.apple.com/ca/app/id1579056677?see-all=reviews)
- **Widgets / Watch / Siri / Live Activity:** none. Widget and Siri are requested — [gb 2022-07-23](https://apps.apple.com/gb/app/id1579056677?see-all=reviews)
- **Apple Health and sync:** the description doesn't mention Health. A third-party aggregator summary found by web search says Health and Watch aren't available — [chrome-stats summary via search](https://chrome-stats.com/d/id1579056677) (secondhand, not verified, not counted). The privacy label's linked email and name suggest an account or support contact; their purpose is unknown.
- **History:** a simple table and chart, by week, month and year since April 2026 — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us); [page](https://apps.apple.com/us/app/id1579056677)
- **Gamification and social:** the cat celebrates and compliments each glass, looks happy or sad depending on your drinking, and is drawn sitting in more water as you progress. Fun facts appear when the app opens — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us); [us 2022-12-20, us 2025-08-10](https://apps.apple.com/us/app/id1579056677?see-all=reviews). No social features.
- **Personalization:** various units; 37 languages; the notification sound can be changed — [lookup](https://itunes.apple.com/lookup?id=1579056677&country=us)

### 4) Reviews
- **Sample:** us 10 · gb 2 · ca 1 · au 1 · ph 1 · nz/ie/in/sg/za 0 → **15 unique**, including one French review (ca) and one Russian (au) — [us](https://apps.apple.com/us/app/id1579056677?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1579056677?see-all=reviews), [ca](https://apps.apple.com/ca/app/id1579056677?see-all=reviews), [au](https://apps.apple.com/au/app/id1579056677?see-all=reviews), [ph](https://apps.apple.com/ph/app/id1579056677?see-all=reviews). **Thin**: one review below 5★ apart from two 4★.
- **Date span:** 2022-07-23 → 2026-08-13 (2022: 2, 2024: 4, 2025: 7, 2026: 2). 11 are from the last 24 months, the most recent sample in this set.

| | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ | mean |
|---|---|---|---|---|---|---|---|
| Sample (n=15) | 13 (87%) | 2 (13%) | 0 | 0 | 0 | 0% | 4.87 |
| Lifetime US (n=1,381) | 93.6% | 4.1% | 0.9% | 0.4% | 0.9% | 1.4% | 4.89 |

| Theme | Praise | Complaint | Request | Reviews touching |
|---|---|---|---|---|
| bait_switch | 0 | 1 | 0 | 1 |
| ads | 2 | 1 | 0 | 3 |
| reminders_reliability | 4 | 1 | 0 | 5 |
| reminders_control | 1 | 0 | 0 | 1 |
| reminders_annoying | 0 | 1 | 0 | 1 |
| widget | 0 | 0 | 3 | 3 |
| siri_shortcuts | 0 | 0 | 1 | 1 |
| drinks | 2 | 0 | 0 | 2 |
| goal | 1 | 0 | 1 | 1 |
| gamification | 5 | 0 | 1 | 5 |
| design | 6 | 1 | 0 | 7 |
| simplicity | 2 | 0 | 0 | 2 |
| other:free | 3 | 0 | 0 | 3 |
| other:helps_drink_more | 8 | 0 | 0 | 8 |
| other:education | 1 | 0 | 0 | 1 |

Not mentioned at all: paywall_basic, price_high, wants_lifetime, trial_billing, watch, health_sync, cups, history_stats, edit_logs, social, sync_backup, bugs, units, privacy, support, onboarding. One review had no theme (Russian, 2026: a friend lost weight).

- **Top complaints (one each):** ads suddenly appearing after years without them (2025), coded both ads and bait_switch. Reminders stop when the app isn't opened (2024). A meow notification is embarrassing in public (French, 2025). The waving-cat intro slows down quick logging (2022). Pages as above.
- **Top requests:** a **widget, 3** (2022, Aug 2025, Sep 2025). **One each:** Siri logging (2022), a goal adjustment for illness (2024), a cat with more personality that talks, jokes and plays (2026).
- **Praise:** made them drink more 8, design and cuteness 6, the cat 5, reliable reminders 4, free with no paywall 3, drinks 2, simplicity 2, fun facts 1.
- **Paying users:** none in the sample. The 2025 reviewer who noticed the ads asks for a small fee to remove them, and that purchase already exists at $0.99 — [us 2025-10-22](https://apps.apple.com/us/app/id1579056677?see-all=reviews)
- **Developer replies:** 8 of 15, mostly a template that promises to try in future updates and points to the in-app contact form. There are three exceptions. In 2025 the developer explained the ads and how to disable them. In French, they explained how to change the notification sound (2025). And in 2024 they answered a 5★ review by asking the reviewer to raise their rating. Pages as above.
- **Quotes:** "No ads/paywalls and it feels so good!" (us 2024); "I’m confused why I’m suddenly getting ads in the app" (us 2025); "something oddly motivating about making sure the cat is sitting in water" (us 2026)

### 5) Signals
- Free everything, a cute character and dependable reminders earn a near-perfect 4.89★ with almost no 1–2★ ratings. Reviewers name the absence of ads and paywalls as the reason they chose it over other trackers.
- Bringing ads into an app that had none is noticed within a day, and reviewers frame it as a change of deal. An app that promises never to charge for logging should make that promise public and keep it.
- The requests are exactly the surfaces a one-tap tracker needs: a widget (3) and Siri (1). A character-led app that is missing from the Home Screen leaves value on the table.
- Sound is both how people discover the app (a coworker's meow) and an embarrassment in public. Ship a choice of sounds and a discreet default.
- Even this popular app declares tracking identifiers and a linked email and name. A tracker with no data collected would beat it on the privacy label alone.

### Gaps
- No Watch, iPad or Health. Health is unconfirmed: the description says nothing, and the only statement that it is missing comes from a secondhand aggregator.
- The reason for the linked email and name (an account? support only?) is unknown.
- Web search found no Reddit or forum discussion; it returned store listings and aggregator pages only.

---

## 4. Water Tracker: Log & Reminder (id 1114617196, Ellisapps Inc.; called Water Log in the app)

### Takeaway
An ad-supported tracker from 2016 that **relaunched on 2026-09-19**. The new free tier includes widgets (Home and Lock
Screen, one-tap), a rebuilt Watch app with complications, Siri and Shortcuts and Apple Health, and ads were removed for
all users. Pro ($2.99/mo, $19.99/yr with a 3-day trial, $29.99 lifetime) now holds all drink types, custom drinks and cup
sizes, past-day logging and the Live Activity. The rating is 4.76★ from 2,306, yet its 26-review featured sample, all
from before the relaunch, is dominated by ads and by watch/phone day-attribution bugs.

### 1) Snapshot
- **Ratings (US, lifetime):** 2,306 ratings, average 4.8 (lookup: 4.761) — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [page](https://apps.apple.com/us/app/id1114617196)
- **Histogram:** 5★ 1,969 (85.4%) · 4★ 218 (9.5%) · 3★ 63 (2.7%) · 2★ 18 (0.8%) · 1★ 38 (1.6%) → **1–2★ share 2.4%** — [page](https://apps.apple.com/us/app/id1114617196)
- **First release:** 2016-06-04. **Last update:** 1.8.1 on 2026-10-17, which fixed onboarding looping back to its first question — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [page](https://apps.apple.com/us/app/id1114617196)
- **Languages:** 16 — [page](https://apps.apple.com/us/app/id1114617196)
- **Platforms:** iPhone and iPad (iOS 17+), Mac, Vision, **Apple Watch (watchOS 10+)**; 53 MB; Health & Fitness, Lifestyle; 4+ — [page](https://apps.apple.com/us/app/id1114617196)
- **Watch app: yes**, with complications. **Widgets: yes**, Home Screen in three sizes with quick-add buttons plus Lock Screen. A **Live Activity** (Pro), **Siri, Shortcuts** and the **Action Button** too — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **App Privacy:** *Data Not Linked to You* — Identifiers (Device ID), for Analytics. Nothing else: no tracking, nothing linked — [page](https://apps.apple.com/us/app/id1114617196)
- **Update history:** busy in 2022 (several drinks per day, custom drinks, Watch fixes, 17 languages, and a purchase to remove ads in January 2022). Then nothing from 1.7.4 (2023-10-11) to 1.8.0 (2026-09-19), almost three years; 1.7.4 also carries Apple's standard note about a rebuild for watchOS 27. A 2022 developer reply calls the app's iOS Settings entry Thirsty, an older name — [page](https://apps.apple.com/us/app/id1114617196); [us 2022-03-19](https://apps.apple.com/us/app/id1114617196?see-all=reviews)

### 2) Business model
- **Upfront price:** Free — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **In-App Purchases (US):** Pro Monthly **$2.99** · Pro Yearly **$19.99** · Pro Lifetime **$29.99** · *Water Log & Reminder Plan 1yr* **$39.99** · *Water Reminder Pro* **$2.99** — [page](https://apps.apple.com/us/app/id1114617196). The last two look like older products, possibly the 2022 ad removal and an earlier yearly plan; that's an inference.
- **Trial:** 3 days free on the yearly plan. Twelve monthly payments come to $35.88, so the yearly plan is about 44% cheaper, and lifetime costs 1.5 years of the yearly plan (derived) — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **Ads:** none since 1.8.0, whose notes say ads are gone for all users. Before that, the reviews from 2016–2021 complain about ads, and paying to remove them arrived in January 2022 — [page](https://apps.apple.com/us/app/id1114617196)
- **Where the paywall appears:** not shown. A 2024 reviewer in the Canadian store was charged 13.64 dollars the moment they started a free trial — [ca 2024-07-22](https://apps.apple.com/ca/app/id1114617196?see-all=reviews)

| Feature | Free | Pro ($2.99/mo · $19.99/yr · $29.99 once) |
|---|---|---|
| Water tracking, reminders, widgets, Watch app | yes | yes |
| Siri & Shortcuts, Action Button, Apple Health writing, goal from your body and Health, achievements and streaks, charts | not listed under Pro | yes |
| All drink types; custom drinks; custom cup sizes | — | yes |
| Logging on past days | — | yes |
| Live Activity (Lock Screen, Dynamic Island) | — | yes |
| Ads | none since Sep 2026 | none |

Tiers are from the description and the 1.8.0 notes — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [page](https://apps.apple.com/us/app/id1114617196)

### 3) Features
- **Logging:** one tap from the widgets, quick-add buttons for favourite cup sizes, the Watch, a Siri phrase that names the app and the Action Button — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **Drinks:** water, coffee, tea, juice, smoothies, sports drinks, milk and more, each counted by how much water it really gives; custom drinks (Pro) — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **Goal:** from weight, height, age, activity and Apple Health data. A reviewer calls the setup questions a quiz — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [us 2022-06-02](https://apps.apple.com/us/app/id1114617196?see-all=reviews)
- **Reminders:** choose the hours, the interval and the days; they go quiet once the goal is reached. A gurgling or bubbling sound is praised — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [ca 2021-10-20](https://apps.apple.com/ca/app/id1114617196?see-all=reviews)
- **Widgets / Watch / Siri / Live Activity:** all four, as above; the Live Activity is Pro.
- **Apple Health and sync:** every drink is written to Health. No iCloud or account is mentioned — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **History:** daily, weekly and yearly charts; logging and editing on past days is Pro — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us)
- **Gamification and social:** achievements and badges for streaks, milestones and first goals; daily streaks; kind messages even on a missed day (2021) — [lookup](https://itunes.apple.com/lookup?id=1114617196&country=us); [ca 2021-10-20](https://apps.apple.com/ca/app/id1114617196?see-all=reviews). No social features.
- **Personalization:** ml, L or fl oz; an icon badge (reviews 2021–22) — [ca 2021-06-06](https://apps.apple.com/ca/app/id1114617196?see-all=reviews)

### 4) Reviews
- **Sample:** us 10 · ca 10 · gb 2 · au 2 · in 1 · za 1 · nz/ie/sg/ph 0 → **26 unique** — [us](https://apps.apple.com/us/app/id1114617196?see-all=reviews), [ca](https://apps.apple.com/ca/app/id1114617196?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1114617196?see-all=reviews), [au](https://apps.apple.com/au/app/id1114617196?see-all=reviews), [in](https://apps.apple.com/in/app/id1114617196?see-all=reviews), [za](https://apps.apple.com/za/app/id1114617196?see-all=reviews)
- **Date span:** 2016-06-10 → 2025-03-01 (2016: 3, 2018: 1, 2019: 4, 2020: 3, 2021: 6, 2022: 7, 2024: 1, 2025: 1). Only 1 is from the last 24 months, and **none follows the September 2026 relaunch**, so this sample describes the old app with ads.

| | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ | mean |
|---|---|---|---|---|---|---|---|
| Sample (n=26) | 11 (42%) | 4 (15%) | 3 (12%) | 3 (12%) | 5 (19%) | 31% | 3.50 |
| Lifetime US (n=2,306) | 85.4% | 9.5% | 2.7% | 0.8% | 1.6% | 2.4% | 4.76 |

| Theme | Praise | Complaint | Request | Reviews touching |
|---|---|---|---|---|
| wants_lifetime | 1 | 0 | 1 | 2 |
| trial_billing | 0 | 1 | 0 | 1 |
| ads | 0 | 5 | 0 | 5 |
| reminders_reliability | 3 | 1 | 0 | 4 |
| reminders_control | 1 | 1 | 1 | 3 |
| watch | 1 | 4 | 1 | 6 |
| health_sync | 1 | 0 | 0 | 1 |
| cups | 0 | 1 | 2 | 3 |
| goal | 2 | 0 | 0 | 2 |
| design | 5 | 0 | 0 | 5 |
| bugs | 0 | 8 | 0 | 8 |
| units | 0 | 1 | 0 | 1 |
| privacy | 0 | 2 | 0 | 2 |
| support | 2 | 0 | 0 | 2 |
| onboarding | 2 | 1 | 0 | 3 |
| simplicity | 4 | 0 | 0 | 4 |
| other:churned | 0 | 3 | 0 | 3 |
| other:free | 3 | 0 | 0 | 3 |
| other:helps_drink_more | 4 | 0 | 0 | 4 |
| other:icon_badge | 1 | 0 | 0 | 1 |
| other:no_guilt | 1 | 0 | 0 | 1 |
| other:pay_to_remove_ads | 0 | 0 | 1 | 1 |

Not mentioned at all: paywall_basic, price_high, bait_switch, reminders_annoying, widget, siri_shortcuts, drinks, history_stats, edit_logs, gamification, social, sync_backup. One review had no theme.

- **Top complaints:**
  - **Bugs, 8:** entries moved to the wrong day, half a day's entries vanished, 0% one day and 171% the day before, wrong totals and percentages (72 oz shown as 76 oz), general glitches (2019–2022).
  - **Ads, 5** (2016–2022), one of them deleting the app at once after an ad played on the first glass.
  - **Watch, 4:** watch and phone figures don't match; the watch resets only after the phone app is opened; the watch offers only metric-converted presets (17 or 34 oz).
  - **Churn, 3.**
  - **Privacy, 2:** iOS 14 showed the app reading the clipboard at launch, so the reviewer uninstalled (2020); a paying user disliked how much data the label linked to them (2022).
  - **One each:** reminder intervals of whole hours only, 1–8 h (2016); reminders not firing (2021); oddball ounce presets; setup failing; a charge at the start of a free trial.
  - Pages as above.
- **Top requests:** **cup presets, 2:** editable presets in settings, the Digital Crown to choose an amount on the Watch. **One each:** reminders in minutes; a way to pay to remove ads (2021, delivered January 2022); a perpetual licence rather than a subscription if the sync were fixed (2022).
- **Praise:** design, including the notification sound, 5; simplicity 4; made them drink more 4; reliable reminders 3; free 3; the goal quiz 2; onboarding 2; developer support 2 (the badge fix, the ad-removal request answered).
- **Paying users (4 explicit):**
  - Asked for a one-time ad removal, got it, and upgraded happily (ca 2022).
  - The paid features seemed broken until the developer's email fixed a badge permission; raised to 5★ (us 2022).
  - Upgraded to no ads at once; uneasy about the data the privacy label linked to them (us 2022).
  - **Resented:** charged 13.64 dollars the moment they started a free trial; cancelled and wants a refund (ca 2024).
  - Pages: [ca](https://apps.apple.com/ca/app/id1114617196?see-all=reviews), [us](https://apps.apple.com/us/app/id1114617196?see-all=reviews)
- **Developer replies:** 2 of 26, both 2022. One walked a user through turning on badge permission (fixed, review raised to 5★). The other said a bug in refreshing on a new day was fixed in 1.6.7; the reviewer still saw it when the app was closed — [us](https://apps.apple.com/us/app/id1114617196?see-all=reviews)
- **Quotes:** "storing all the data on the device there shouldn’t be any need for subscription" (ca 2022); "apps which wanted to charge me to remind me to drink free water" (ca 2021); "this app instantly accesses the clipboard for no reason" (gb 2020); "Charged during “free trial”" (ca 2024, review title)

### 5) Signals
- The 2026 relaunch shows where the market is going: widgets, Watch, Siri and Shortcuts, Health and reminders free; drink variety, custom cups, logging on past days and the Live Activity paid; ads gone. A free app competing with it must match the free surfaces, which are now table stakes.
- Users explicitly link data kept on the device with not needing a subscription. That argument supports any local-only tracker that refuses to charge for its core.
- Errors in which day an entry counts on, especially between the watch and the phone, are the most punished failure in this sample, mostly 1★ and leaving. Day rollover and watch sync must be right before anything else.
- Privacy-minded users notice: a clipboard read at launch and a crowded privacy label each cost a reviewer. A minimal label is part of the product.
- A charge the moment a free trial starts reads as a trick. Trial terms need to be unmistakable, or absent.

### Gaps
- Nothing in the featured sample covers the relaunched app, so whether the September 2026 changes moved sentiment is unknown.
- Whether achievements, charts and the goal calculator are free isn't stated directly; they are simply not listed under Pro.
- When and why the legacy $39.99 plan and the $2.99 Water Reminder Pro were sold is unknown.

---

## 5. Hydro Coach - Drink Water App (id 1459692731, Wired Betterment)

### Takeaway
A solo developer's app (2020) with the cleanest privacy label of the five, **Data Not Collected**. It sells Premium by
subscription and for life: $2.99/mo; $9.99 or $19.99/yr; $24.99 or $8.99 lifetime; a 3-day trial. A Watch app with themed
complications and an interactive widget came in 2026, and Spanish and Portuguese with an in-app language switch in October
2026. It has 4.67★ from 996 US ratings, but its sample carries the set's strongest anti-subscription and upgrade-nag
complaints, and the free tier allowed only 3 of 26 drinks (2023).

### 1) Snapshot
- **Ratings (US, lifetime):** 996 ratings, average 4.7 (lookup: 4.672) — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [page](https://apps.apple.com/us/app/id1459692731)
- **Histogram:** 5★ 811 (81.4%) · 4★ 107 (10.7%) · 3★ 40 (4.0%) · 2★ 12 (1.2%) · 1★ 26 (2.6%) → **1–2★ share 3.8%** — [page](https://apps.apple.com/us/app/id1459692731)
- **First release:** 2020-04-26. **Last update:** 1.4.9 on 2026-10-02 (full Spanish and Brazilian Portuguese, language switch inside the app, more reliable Watch complications) — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [page](https://apps.apple.com/us/app/id1459692731)
- **Languages:** 3 (English, Portuguese, Spanish) — [page](https://apps.apple.com/us/app/id1459692731)
- **Platforms:** iPhone (iOS 17+), Mac, Vision, **Apple Watch (watchOS 11+)**; **no iPad**; 33.4 MB; Health & Fitness, Food & Drink; the page's age rating is 9+ (Health or Wellness Topics) and the lookup's 4+ — [page](https://apps.apple.com/us/app/id1459692731)
- **Watch app: yes**, since 1.4.8 (2026-07-22), with complications that follow the chosen theme. **Widgets: yes**, since 1.2.0 (2020-08-25), which already showed stats and logged favourite drinks; 1.4.6 (2026-06-01) rebuilt it for current iOS, logging included — [page](https://apps.apple.com/us/app/id1459692731)
- **App Privacy:** **Data Not Collected** — [page](https://apps.apple.com/us/app/id1459692731)
- **Claims and history:** the description claims over 100,000 users. 23 versions; quiet from January 2023 to September 2024; active in 2026 with the widget, new drinks (sports drinks, non-alcoholic beer, apple juice, electrolytes, vitamin water), the Watch app and the languages — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [page](https://apps.apple.com/us/app/id1459692731)

### 2) Business model
- **Upfront price:** Free — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us)
- **In-App Purchases (US), as listed:** Premium (Monthly) **$2.99** (two entries) · Premium (Yearly) **$9.99** (three) and **$19.99** (two) · Premium (Lifetime) **$24.99** and **$8.99** — [page](https://apps.apple.com/us/app/id1459692731). The page doesn't explain the duplicate names (presumably offer, price-test or older products).
- **Trial:** 3 days of Premium free, added in 1.1.0 (2020-07-08); a 2025 reviewer confirms 3 days — [page](https://apps.apple.com/us/app/id1459692731); [gb 2025-07-31](https://apps.apple.com/gb/app/id1459692731?see-all=reviews)
- **Price history:** a May 2020 review quotes $30/yr or $4.50/mo; 1.3.1 (2020-10-01) lowered the subscription price — [us 2020-05-11](https://apps.apple.com/us/app/id1459692731?see-all=reviews); [page](https://apps.apple.com/us/app/id1459692731)
- **Ads:** none disclosed (no Advertising in the age rating; Data Not Collected) — [page](https://apps.apple.com/us/app/id1459692731)
- **Where the paywall appears:**
  - At onboarding. The developer says a free version is reached through a try-the-free-version option there (reply of 2026-06-01). A 2025 reviewer believed there was no free version at all.
  - In the free tier, an upgrade page had to be dismissed every time a glass was added (2024), and premium prompts came constantly (2025).
  - Sources: [gb 2025-07-31](https://apps.apple.com/gb/app/id1459692731?see-all=reviews), [za 2024-11-15](https://apps.apple.com/za/app/id1459692731?see-all=reviews), [gb 2025-06-13](https://apps.apple.com/gb/app/id1459692731?see-all=reviews)

| Feature | Free | Premium |
|---|---|---|
| Logging, personalised goal, reminders | yes (a 2024 reviewer says the core isn't paywalled) | yes |
| Drink types | 3 of 26: water, coffee, milk (gb 2023) | all |
| Apple Health | likely free: a free-tier reviewer keeps the app only for its Health link (za 2024) | yes |
| Widget, Watch app, Quick Drinks, statistics, themes, sea-creature ranks | tier not stated | tier not stated |
| Upgrade prompts | frequent (2024–25) | none |

Sources: [us 2024-08-18](https://apps.apple.com/us/app/id1459692731?see-all=reviews), [gb 2023-02-05](https://apps.apple.com/gb/app/id1459692731?see-all=reviews), [za 2024-11-15](https://apps.apple.com/za/app/id1459692731?see-all=reviews). Neither the developer's site nor web search gave an official list of what Premium includes — [wiredbetterment.com](https://www.wiredbetterment.com)

### 3) Features
- **Logging:** pick an amount and a drink. Quick Drinks learn your favourites for one tap and can be reset (since 1.3.5, August 2022); you can also log from the widget and the Watch — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [page](https://apps.apple.com/us/app/id1459692731)
- **Drinks:** 26 or more types, each counted by the water it contains; alcohol counts as dehydrating; Health receives the water share. Kombucha, hiding unused drinks and alcohol strength are requested — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [ca 2022-01-27](https://apps.apple.com/ca/app/id1459692731?see-all=reviews), [us 2021-11-11](https://apps.apple.com/us/app/id1459692731?see-all=reviews)
- **Goal:** from weight, sex and lifestyle. Onboarding asks health questions, including symptoms; a none-of-these option sits at the bottom of that list, per the developer — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [gb 2025-12-11](https://apps.apple.com/gb/app/id1459692731?see-all=reviews)
- **Reminders:** smart, so none if you're on track and more if you're behind; they can be turned off. A paying reviewer credits the app's sense of humour — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us); [us 2022-04-03](https://apps.apple.com/us/app/id1459692731?see-all=reviews)
- **Widgets / Watch / Siri / Live Activity:** a widget and the Watch app with complications; no evidence of Siri, Shortcuts or a Live Activity — [page](https://apps.apple.com/us/app/id1459692731)
- **Apple Health and sync:** writes to Health's Water since 1.3.0/1.3.1 (2020); no account or iCloud evidence, consistent with Data Not Collected — [page](https://apps.apple.com/us/app/id1459692731)
- **History:** streaks, weekly performance, lifetime water, a 2-week graph — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us)
- **Gamification and social:** your rank rises from a bubble to sea creatures up to the Giant Squid, and each day the goal is met brings a celebration message. No social features — [lookup](https://itunes.apple.com/lookup?id=1459692731&country=us)
- **Personalization:** themes (pink, blue and others, followed by the complications); three languages with an in-app switch; an in-app feedback button — [page](https://apps.apple.com/us/app/id1459692731)

### 4) Reviews
- **Sample:** us 10 · gb 10 · ca 2 · nz 2 · za 2 · au 1 · in 1 · ie/sg/ph 0 → **28 unique** — [us](https://apps.apple.com/us/app/id1459692731?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1459692731?see-all=reviews), [ca](https://apps.apple.com/ca/app/id1459692731?see-all=reviews), [nz](https://apps.apple.com/nz/app/id1459692731?see-all=reviews), [za](https://apps.apple.com/za/app/id1459692731?see-all=reviews), [au](https://apps.apple.com/au/app/id1459692731?see-all=reviews), [in](https://apps.apple.com/in/app/id1459692731?see-all=reviews)
- **Date span:** 2020-04-28 → 2026-08-07 (2020: 6, 2021: 3, 2022: 5, 2023: 6, 2024: 2, 2025: 4, 2026: 2). 6 are from the last 24 months; most predate the 2026 Watch and widget work.

| | 5★ | 4★ | 3★ | 2★ | 1★ | 1–2★ | mean |
|---|---|---|---|---|---|---|---|
| Sample (n=28) | 13 (46%) | 3 (11%) | 3 (11%) | 4 (14%) | 5 (18%) | 32% | 3.54 |
| Lifetime US (n=996) | 81.4% | 10.7% | 4.0% | 1.2% | 2.6% | 3.8% | 4.67 |

| Theme | Praise | Complaint | Request | Reviews touching |
|---|---|---|---|---|
| paywall_basic | 0 | 2 | 0 | 2 |
| price_high | 0 | 2 | 0 | 2 |
| wants_lifetime | 0 | 3 | 0 | 3 |
| trial_billing | 0 | 1 | 0 | 1 |
| reminders_reliability | 3 | 0 | 0 | 3 |
| reminders_control | 2 | 0 | 0 | 2 |
| reminders_annoying | 4 | 0 | 0 | 4 |
| watch | 0 | 0 | 1 | 1 |
| health_sync | 1 | 0 | 0 | 1 |
| drinks | 5 | 2 | 3 | 9 |
| cups | 1 | 0 | 0 | 1 |
| goal | 1 | 0 | 0 | 1 |
| design | 7 | 0 | 0 | 7 |
| bugs | 0 | 1 | 0 | 1 |
| support | 0 | 2 | 0 | 2 |
| onboarding | 1 | 3 | 0 | 4 |
| simplicity | 5 | 0 | 0 | 5 |
| other:helps_drink_more | 8 | 0 | 0 | 8 |
| other:free | 2 | 0 | 0 | 2 |
| other:good_value | 1 | 0 | 0 | 1 |
| other:upsell_nag | 0 | 2 | 0 | 2 |
| other:purchase_restore | 0 | 1 | 0 | 1 |
| other:unclear_premium | 0 | 1 | 0 | 1 |

Not mentioned at all: bait_switch, ads, widget, siri_shortcuts, history_stats, edit_logs, gamification, social, sync_backup, units, privacy. One review had no theme.

- **Top complaints:**
  - **The subscription model itself, 3:** called absurd for a small app; not a fan; the $30/yr price compared with Netflix (2020).
  - **Onboarding, 3:** a long health questionnaire for healthy users; reaching the free version isn't obvious; setup took longer than logging.
  - **Two each:** too much behind Premium, with only 3 of 26 drinks free (2023) and a reviewer who found no free version (2025); price, from the 2020 price and a 2023 renewal at £19.99 with cheaper tiers visible; too few drinks; no support or refund route; upgrade nags.
  - **One each:** no refund option (2025), a renewal the app didn't recognise (2023), unclear tiers (2022), crashes (2020, fixed in 1.3.1).
  - Pages as above.
- **Top requests:** **drinks, 3:** hide drinks never used; kombucha; alcohol strength. **Apple Watch, 1:** 2022; the developer answered in 2026 that it had shipped.
- **Praise:** made them drink more 8, design 7 (one praises a small water-drop animation on swipe), simplicity 5, drinks with water content 5, reminders that aren't nagging 4, reliable reminders 3, smart timing 2.
- **Paying users (3 explicit):**
  - *Worth it:* well worth the money, for gentle reminders with a sense of humour and a much higher intake (us 2022).
  - *Resented:* an annual £19.99 renewal the app didn't recognise, lower prices on offer, no way to contact anyone, so a refund was sought from Apple (gb 2023). Premium kept with no refund option or help centre (au 2025).
  - *Implied:* calls the price fair (us 2022).
  - Pages: [us](https://apps.apple.com/us/app/id1459692731?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1459692731?see-all=reviews), [au](https://apps.apple.com/au/app/id1459692731?see-all=reviews)
- **Developer replies:** 7 of 28.
  - 2020: thanks; to a 1★ anti-subscription review, a question about what price the user would pay for Premium; the crash fixed in 1.3.1.
  - 2026: the Watch app has shipped in 1.4.8 (answering a 2022 review); a free version is available through an onboarding option; a none-of-these choice sits at the bottom of the symptom list.
  - Pages: [us](https://apps.apple.com/us/app/id1459692731?see-all=reviews), [ca](https://apps.apple.com/ca/app/id1459692731?see-all=reviews), [gb](https://apps.apple.com/gb/app/id1459692731?see-all=reviews)
- **Quotes:** "$30/year or $4.50/month to track how much water I drink." (us 2020); "It feels encouraging verses nagging. This really matters!" (us 2021); "you have to click on discarding the upgrade page every time" (za 2024); "I can’t stand apps that make you subscribe or pay for the core function" (us 2024)

### 5) Signals
- Even with a spotless Data Not Collected label, a subscription for counting water is called absurd and compared with Netflix. Privacy doesn't buy forgiveness for subscription pricing in this category.
- A paywall at onboarding and upgrade screens after each logged drink turn evaluators away (one says the nagging could make them drop the app). An app that never charges for logging can say so at the first screen.
- The tone of reminders is a feature: encouraging rather than nagging, with humour, is praised by 4 reviewers, including the one paying user who called it worth the money.
- Health questionnaires at setup alienate fit users who just want a nudge. Keep the goal setup optional and quick.
- An active solo developer who answers reviews (7 of 28, including 2026 follow-ups) can turn old complaints around, as with the reply announcing the Watch app.

### Gaps
- Exactly what Premium includes today (widget, Watch, stats, themes, Quick Drinks) is unconfirmed. Web results mix this app with an unrelated Android Hydro Coach PRO (package com.codium.hydrocoach.pro, a 2019 deal) and with other App Store listings carrying Hydro Coach titles, so they weren't used — [ozbargain](https://www.ozbargain.com.au/node/487834); [search result listing](https://apps.apple.com/us/app/drink-tracker-by-hydro-coach/id1497879249)
- A third-party review article returned HTTP 403 — [digitalcitizen.life](https://www.digitalcitizen.life/review-hydro-coach/)
- The duplicate IAP names at different prices aren't explained.

---

## Cross-app comparison (five apps, 193 coded reviews)

### Takeaway
All five monetise optional extras, not logging. The best-rated, Watercat (4.89) and Drink Water Aquarium (4.74), keep
logging and reminders free and charge little or nothing (a $0.99 ad removal; an optional Pro). Waterlogged, which once put
reminders behind its paywall and sold integrations that broke, has the lowest score (4.40) and the most 1–2★ ratings (7.9%).
Across 193 reviews, reviewers mostly praise that the app made them drink more (55), simplicity (47), design (38), reminders
that work (26) and easy cups (23). They complain about bugs (19), ads (17) and absent support (10), and about pricing
(paywalls 7, price 4, subscriptions 3, upgrade nags 2, trial or refund 2, lost purchases 3). They ask most for an Apple Watch
app (10), drink types (10), cup presets (6) and widgets (5).

### Snapshot table
| | Drink Water Aquarium | Waterlogged | Watercat | Water Tracker (Ellisapps) | Hydro Coach |
|---|---|---|---|---|---|
| US ratings / average | 3,614 / 4.74 | 3,360 / 4.40 | 1,381 / 4.89 | 2,306 / 4.76 | 996 / 4.67 |
| 5★ / 1–2★ share | 79.3% / 1.2% | 66.2% / 7.9% | 93.6% / 1.4% | 85.4% / 2.4% | 81.4% / 3.8% |
| First release / last update | 2017-11-26 / 2026-10-30 | 2010-01-28 / 2026-05-13 | 2021-08-31 / 2026-11-13 | 2016-06-04 / 2026-10-17 | 2020-04-26 / 2026-10-02 |
| Languages | 30 | 14 | 37 | 16 | 3 |
| Watch app / widgets | yes (Pro) / yes | no / no evidence | no / no | yes / yes | yes / yes |
| Privacy label | tracking: Device ID, usage, ad data | not tracking; Health linked | tracking: User ID, Device ID; email and name linked | Device ID, not linked | **Data Not Collected** |
| Ads | yes | none disclosed now (yes 2016–22) | yes (since about Oct 2025) | none since Sep 2026 | none |
| IAPs (US) | $3.99/mo, $35.99/yr, Remove Ads $2.99 | $3.99 once (+$2.99/$0.99/$0 variants) | Disable ads $0.99 | $2.99/mo, $19.99/yr, $29.99 lifetime (+$39.99/yr, $2.99 legacy) | $2.99/mo; $9.99 or $19.99/yr; $24.99 or $8.99 lifetime |
| Trial | 7 days | none stated | n/a | 3 days (yearly) | 3 days |
| Featured reviews / span | 24 / 2017–2026 | 100 / 2011–2026 | 15 / 2022–2026 | 26 / 2016–2025 | 28 / 2020–2026 |

Sources: each app's lookup and US product page linked in its section above. None of the five product pages shows an iMessage app or Family Sharing.

### Feature matrix (current listing; free / paid / no / unknown, with notes)
| Feature (codebook) | Drink Water Aquarium | Waterlogged | Watercat | Water Tracker (Ellisapps) | Hydro Coach |
|---|---|---|---|---|---|
| Basic logging | free | free | free | free | free |
| Reminders, basic | free | free daily reminder (2016 note; unverified now) | free | free | free (2024 review) |
| reminders_control (schedule, interval, smart) | free (times and frequency, 2018 reviews) | **paid** (behind-pace smart nudges, intervals) | free (interval and frequency) | free (hours, interval, days, quiet after goal) | smart reminders; tier unknown |
| widget | yes, tier unknown (2023) | no evidence | **no** (requested) | free (Home + Lock Screen, one-tap) | yes, tier unknown (2020; logging 2026) |
| watch (app, complications) | **paid** (Pro) | **no** (top request) | **no** | free (app + complications) | yes, tier unknown (2026, complications) |
| health_sync (Apple Health) | unknown (not in description) | **paid** (with Fitbit) | unknown (no evidence) | free (writes every drink) | likely free (since 2020) |
| siri_shortcuts / Live Activity | no evidence | no evidence | no (Siri requested) | free Siri, Shortcuts, Action Button; **paid** Live Activity | no evidence |
| drinks (types, custom, water content) | types exist; naming and images **paid** | free (other drinks; water content unclear) | free (other and custom drinks) | **paid** (all types, custom drinks) | partly **paid** (3 of 26 free, 2023) |
| cups (custom sizes, quick add) | free (editable sizes, custom amount) | free (saved containers with photos) | free (long-press volume) | presets free; custom sizes **paid** | Quick Drinks; tier unknown |
| goal (calculation) | free, set by hand | free, set by hand | free (gender, weight, weather, activity) | free (body + Health) | free (weight, sex, lifestyle; questionnaire) |
| history_stats | free (diary) | free (simple charts) | free (table, chart; week/month/year) | free (daily/weekly/yearly charts) | streaks, weekly, 2-week graph; tier unknown |
| edit_logs (edit, backdate) | free (backdate) | free backdate and delete; amount/type edit no (2025) | unknown | past-day logging **paid** | unknown |
| gamification | free (fish, backgrounds, trophies); **paid** accelerators | free (confetti, streaks) | free (cat reactions, compliments) | free (achievements, streaks) | sea-creature ranks; tier unknown |
| social | no | no | no | no | no |
| design (themes, sounds) | free themes; **paid** extra sounds | free display choices, dark mode | free | unknown | themes; tier unknown |
| sync_backup (iCloud, account) | **paid** iCloud backup and sync | unknown now (account troubles 2018–19) | unknown (email and name linked) | no evidence | no evidence (Data Not Collected) |
| units / languages | unknown units; 30 languages | oz, mL, L; 14 | various units; 37 | ml, L, fl oz; 16 | unknown units; 3, switchable in the app |
| ads | yes; **paid** removal ($2.99 or Pro) | none disclosed now | yes; **paid** removal ($0.99) | none | none |

Evidence: each app's section above (description, release notes, the page's In-App Purchases list, dated reviews).

### Combined theme table (praise / complaint / request, counted in reviews)
| Theme | Drink Water Aquarium (24) | Waterlogged (100) | Watercat (15) | Water Tracker (26) | Hydro Coach (28) | Total p/c/r |
|---|---|---|---|---|---|---|
| paywall_basic | – | 0/5/0 | – | – | 0/2/0 | 0/7/0 |
| price_high | 0/1/0 | 0/1/0 | – | – | 0/2/0 | 0/4/0 |
| wants_lifetime | – | 5/0/0 | – | 1/0/1 | 0/3/0 | 6/3/1 |
| trial_billing | – | – | – | 0/1/0 | 0/1/0 | 0/2/0 |
| bait_switch | – | – | 0/1/0 | – | – | 0/1/0 |
| ads | 0/2/0 | 1/9/0 | 2/1/0 | 0/5/0 | – | 3/17/0 |
| reminders_reliability | 2/0/0 | 14/1/0 | 4/1/0 | 3/1/0 | 3/0/0 | 26/3/0 |
| reminders_control | 2/0/0 | 3/0/3 | 1/0/0 | 1/1/1 | 2/0/0 | 9/1/4 |
| reminders_annoying | – | 1/1/0 | 0/1/0 | – | 4/0/0 | 5/2/0 |
| widget | 0/0/1 | 0/0/1 | 0/0/3 | – | – | 0/0/5 |
| watch | 0/0/2 | 0/1/6 | – | 1/4/1 | 0/0/1 | 1/5/10 |
| health_sync | 0/0/1 | 6/3/0 | – | 1/0/0 | 1/0/0 | 8/3/1 |
| siri_shortcuts | – | – | 0/0/1 | – | – | 0/0/1 |
| drinks | 0/0/2 | 6/0/5 | 2/0/0 | – | 5/2/3 | 13/2/10 |
| cups | 3/0/2 | 19/0/2 | – | 0/1/2 | 1/0/0 | 23/1/6 |
| goal | 0/0/1 | 9/0/2 | 1/0/1 | 2/0/0 | 1/0/0 | 13/0/4 |
| history_stats | 1/0/0 | 4/0/2 | – | – | – | 5/0/2 |
| edit_logs | 1/0/0 | 4/2/0 | – | – | – | 5/2/0 |
| gamification | 13/0/3 | 2/0/0 | 5/0/1 | – | – | 20/0/4 |
| social | – | – | – | – | – | 0/0/0 |
| design | 8/1/0 | 12/0/2 | 6/1/0 | 5/0/0 | 7/0/0 | 38/2/2 |
| sync_backup | – | 0/4/0 | – | – | – | 0/4/0 |
| bugs | 0/0/1 | 0/10/0 | – | 0/8/0 | 0/1/0 | 0/19/1 |
| units | – | 1/0/0 | – | 0/1/0 | – | 1/1/0 |
| privacy | – | 1/0/0 | – | 0/2/0 | – | 1/2/0 |
| support | – | 0/8/0 | – | 2/0/0 | 0/2/0 | 2/10/0 |
| onboarding | – | 0/0/1 | – | 2/1/0 | 1/3/0 | 3/4/1 |
| simplicity | 5/0/0 | 31/0/0 | 2/0/0 | 4/0/0 | 5/0/0 | 47/0/0 |
| other:helps_drink_more | 8/0/0 | 27/0/0 | 8/0/0 | 4/0/0 | 8/0/0 | 55/0/0 |
| other:free | 1/0/0 | 5/0/0 | 3/0/0 | 3/0/0 | 2/0/0 | 14/0/0 |
| other:third_party_sync | – | 2/9/0 | – | – | – | 2/9/0 |
| other:churned | – | 0/2/0 | – | 0/3/0 | – | 0/5/0 |
| other:icon_badge | – | 4/0/0 | – | 1/0/0 | – | 5/0/0 |
| other:no_guilt | 2/0/0 | 1/0/0 | – | 1/0/0 | – | 4/0/0 |
| other:good_value | – | 3/0/0 | – | – | 1/0/0 | 4/0/0 |
| other:purchase_restore | – | 0/2/0 | – | – | 0/1/0 | 0/3/0 |
| other:upsell_nag | – | – | – | – | 0/2/0 | 0/2/0 |
| other:unclear_premium | – | – | – | – | 0/1/0 | 0/1/0 |
| other:pay_to_remove_ads | – | – | – | 0/0/1 | – | 0/0/1 |
| other:log_from_notification | – | 0/0/1 | – | – | – | 0/0/1 |
| other:custom_day_start | – | 0/0/1 | – | – | – | 0/0/1 |
| other:abandoned | – | 0/1/0 | – | – | – | 0/1/0 |
| other:accessibility | – | 1/0/0 | – | – | – | 1/0/0 |
| other:education | – | – | 1/0/0 | – | – | 1/0/0 |

Waterlogged contributes 100 of the 193 reviews, so totals lean towards its themes (third-party sync, support, simplicity).

### Answers to the key questions
- **What each app offers, free vs paid:** see the matrix. Every app keeps logging free.
  - *Paywalled reminders:* Waterlogged (smart and interval).
  - *Paywalled Watch or sync:* Drink Water Aquarium (Pro).
  - *Paywalled drink variety or custom cups:* Water Tracker, Hydro Coach, and partly Drink Water Aquarium.
  - *Live Activity:* Water Tracker (Pro).
  - *Free everything except ads:* Watercat.
- **IAP products and US prices:** as tabulated above.
  - *Weekly:* none of the five sells a weekly plan.
  - *Monthly:* $2.99–$3.99.
  - *Yearly:* $9.99–$35.99.
  - *Lifetime / one-time:* $3.99 (Waterlogged), $8.99–$24.99 (Hydro Coach), $29.99 (Water Tracker).
  - *Ad removal:* $0.99 (Watercat), $2.99 (Drink Water Aquarium).
  - *Trials:* 7 days (Drink Water Aquarium), 3 days (Water Tracker yearly, Hydro Coach).
  - *Ads today:* Drink Water Aquarium and Watercat.
- **Ratings:** see the snapshot table; lifetime averages run from 4.40 to 4.89, and 1–2★ shares from 1.2% to 7.9%.
- **Themes:** see the combined table.
- **What paying users value and resent (26 explicit across the set):**
  - *Counts:* Waterlogged 19 (7 positive, 12 negative); Water Tracker 4 (3 positive, 1 negative); Hydro Coach 3 (1 positive, 2 negative); Drink Water Aquarium and Watercat 0.
  - *What they say was worth paying for:* removing ads (4 reviews); a low one-time or lifetime price (3); integrations and sync while they worked (1); gentle reminders (1); supporting a small developer (1); graphs (1).
  - *What they resent:* paid integrations that broke (5, all Waterlogged); purchases or renewals not recognised or lost on a new phone (4); trials or renewals with no clear refund route (3); no Watch app after paying (1); reminders failing in silent mode (1); an app that looks free but isn't (1).

### Inferences
- In this indie set, keeping logging and reminders free goes with the highest lifetime satisfaction (Watercat, Drink Water Aquarium, Water Tracker at 4.74–4.89). The weakest score belongs to the app that paywalled reminders and sold integrations that broke (Waterlogged). This is a correlation with confounders (age, ads, support), not proof.
- One-time pricing is valued in reviewers' own words (6 praises, 1 request), and subscriptions draw scorn only where they are the main model (Hydro Coach, 3). A local-only app that never charges for logging can make that a headline. A reviewer's argument that data stored on the device needs no subscription is a ready-made line.
- Apple Watch is the most requested missing feature (10 requests). Watch and phone disagreeing about a day's total is the most punished bug (Water Tracker). Day attribution and sync correctness matter more than feature count.
- Glanceable, one-tap surfaces are wanted: the icon badge (5 praises), widgets (5 requests), logging from the notification (1), Siri (1). Two of the five still have no widget.
- Gentle framing earns praise in four apps: no guilt over a missed goal (4), reminders that don't nag (5), kind messages on missed days. Only one reviewer asks for punishment.
- Privacy is rarely a spontaneous review topic (3 mentions in 193). It strengthens positioning (a minimal label, no account) but won't generate reviews by itself. Hydro Coach shows a Data Not Collected label doesn't shield an app from pricing complaints.

### Gaps
- The samples are Apple's featured reviews, not random. Outside the US they are thin for four of five apps (Drink Water Aquarium 14, Watercat 5, Water Tracker 16 and Hydro Coach 18 non-US reviews), and Waterlogged's 100 dominate the totals.
- Four apps changed materially in 2026 after most of their sampled reviews: Drink Water Aquarium 2.0, Waterlogged's fixes, Water Tracker's relaunch, Hydro Coach's Watch and widget. Current sentiment for those versions is unknown.
- No download, revenue or conversion data was gathered. Ratings counts are the only proxy for scale (Hydro Coach's claim of over 100,000 users is the developer's own).
- Several free/paid splits (Hydro Coach's Premium list; Drink Water Aquarium's widget and Health) couldn't be confirmed from public pages. Web searches found no Reddit or forum discussion for any of the five.
- Process note: one shell command in this session (an in-place `sed -i` edit to a scratch script) was refused by the permission system. It was not worked around; the missing printout was read instead from the JSON summary the script had already saved.
