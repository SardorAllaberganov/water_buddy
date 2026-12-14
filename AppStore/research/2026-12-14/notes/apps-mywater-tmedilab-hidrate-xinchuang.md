# Competitor notes: My Water, Drink water (TMEDILAB), HidrateSpark, Water Tracker (Xinchuang)

Researched on 2026-12-14. US App Store is the primary market; nine other English-language storefronts add reviews only.

Apps covered:

| Slug | App (US name) | Developer | App ID |
|---|---|---|---|
| mywater | My Water: Daily Drink Tracker | My Water Drink Tracker Oy | 964748094 |
| tmedilab | Drink water: Drinking reminder | TMEDILAB SOFTWARE JOINT STOCK COMPANY | 1478980974 |
| hidrate | HidrateSpark Water Tracker | Hidrate Inc. | 1056269374 |
| xinchuang | Water Tracker - Drink Reminder | Shenzhen Xinchuang Information Technology Co., Ltd. | 1404193468 |

Sources for every app:
- Listing: Apple's lookup API, `https://itunes.apple.com/lookup?id=<ID>&country=us`
- Product page: `https://apps.apple.com/us/app/id<ID>` (In-App Purchases, ratings, App Privacy, version history)
- Reviews: the public "See all reviews" page, `https://apps.apple.com/<cc>/app/id<ID>?see-all=reviews`, for us, gb, ca, au, nz, ie, in, sg, za, ph. This was the only review source used.

Reviews are cited as `[storefront date stars]`. Reviewer names are not recorded. Every review and description is paraphrased, and these notes contain no verbatim quotes.

---

## 0. At a glance: answers to the key questions

### Ratings and snapshot

| | My Water | Drink water (TMEDILAB) | HidrateSpark | Water Tracker (Xinchuang) |
|---|---|---|---|---|
| US ratings (lifetime) | 24,297 | 22,635 | 19,813 | 3,699 |
| US average | 4.65 (page shows 4.6) | 4.60 (4.6) | 4.55 (4.5) | 4.72 (4.7) |
| 5/4/3/2/1 star % | 80.4 / 11.0 / 4.2 / 1.7 / 2.7 | 75.6 / 15.7 / 4.6 / 1.7 / 2.4 | 81.1 / 6.8 / 3.6 / 2.4 / 6.0 | 85.4 / 7.7 / 2.9 / 1.5 / 2.5 |
| 1–2 star share | 4.4% | 4.1% | 8.4% | 4.1% |
| First release | 2015-02-26 | 2019-10-23 | 2015-12-14 | 2018-08-06 |
| Latest version (date) | 5.3.6 (2026-12-11) | 2.11 (2026-07-27) | 4.9.1 (2026-09-30) | 5.11.6 (2026-11-27) |
| Languages | 21 | 33 | 18 | 17 |
| Minimum iOS | 18.0 | 15.0 | 16.6 | 16.0 |
| Apple Watch app | yes (watchOS 10+) | yes, since July 2026 (watchOS 10+) | yes (watchOS 7+) | yes (watchOS 9+) |
| Widgets | yes (per developer replies; not in the description) | yes (since May 2020) | yes | yes |
| Family Sharing | yes | not shown | yes | yes |
| Age rating on the page | 13+, lists Advertising | 9+, lists Advertising | 4+ | 9+ |
| App Privacy: used to track you | Device ID | Product interaction | Email address | nothing |

### Business model (US prices; the page lists at most 10 IAP items)

| | My Water | TMEDILAB | HidrateSpark | Xinchuang |
|---|---|---|---|---|
| Upfront | Free | Free | Free (the smart bottle is sold separately) | Free |
| Weekly | $1.99, $4.99 | $2.99, $3.99 (offers $1.99, $2.39) | none | none |
| Monthly | $4.99, $7.99, $9.99 | $7.99 (offers $5.49, $6.39) | $1.99 (period per Hidrate) | $2.99 |
| Quarterly | none | none | none | $9.99 |
| Yearly | $39.99 (three listings), $49.99 | $29.99 (offers $20.99, $23.99) | $14.99 (period per Hidrate) | $14.99, $19.99 |
| One-time | "Full version" $59.99, no period shown (current availability unclear) | none | Glow Studio $4.99 (a bottle feature) | Permanent Version $19.99 and $29.99; Remove Ads $0.99; three characters at $0.99 each |
| Trial | "Free Trial" label on the $49.99 yearly and $9.99 monthly; length not shown (a 2020 review mentions 3 days) | none shown | 1 month (description) | the description says offers appear in the app; length not stated |
| Ads | yes, in the free tier | yes, in the free tier; Pro removes them | no third-party ads; in-app promotions for Premium and new bottles | a Remove Ads IAP exists; ads were reported 2019–2021; current status unknown |

### Takeaways
- All four keep basic water logging free. They differ in what else is free:
  - TMEDILAB gives about 20 drink types, charts, reminders and achievements for free, and pays for it with heavy ads.
  - My Water locks every drink except water, tea and coffee, plus custom volumes and backdating, behind a subscription.
  - HidrateSpark locks other drinks, its Hydration Score, wallpapers and custom bottle glows behind a subscription sold on top of a bottle.
  - Xinchuang sold a cheap one-time unlock for years. By 2026 the one-time price had risen to $19.99–$29.99, and in 2026 some basics moved behind the paywall.
- What reviewers resent most is paying to log what they actually drank (other drink types, custom amounts) and paying to correct a log (backdating, changing a time). They pay more readily for extras such as icons, statistics and glow colours, though some still judge those poor value.
  - Across the four samples: 24 complaints that basics are paywalled, 20 about drink limits, 17 about price, and 5 about a free feature being moved behind the paywall.
- One-time pricing is the monetization reviewers praise most. Fourteen Xinchuang reviews praise it, and the other three apps draw 10 requests for a one-time option.
- No sample contains a single complaint about trial billing or surprise charges. The featured-review pages may not surface them.
- Outside money, reliability drives the low ratings: 63 bug complaints across the samples (36 of them HidrateSpark's), and 16 complaints about the Watch apps.
- Privacy almost never comes up in reviews (2 complaints in 345 reviews), but both are concrete: one account showed a stranger's data, and one app requires an account.
  - On App Privacy labels only Xinchuang declares no tracking and no data linked to the user. The other three track by device ID, product interaction or email.

---

## 1. My Water: Daily Drink Tracker (id 964748094)

Sources: [lookup](https://itunes.apple.com/lookup?id=964748094&country=us) · [US product page](https://apps.apple.com/us/app/id964748094) · [US reviews](https://apps.apple.com/us/app/id964748094?see-all=reviews) (same pattern for the other nine storefronts).

### 1.1 Snapshot
- **Ratings:** 24,297 US ratings, average 4.65 (the page shows 4.6).
  - Histogram: 5★ 19,534 (80.4%), 4★ 2,675 (11.0%), 3★ 1,012 (4.2%), 2★ 418 (1.7%), 1★ 658 (2.7%). 1–2★ share 4.4%.
- **Release history:** first released 2015-02-26. Latest is 5.3.6 on 2026-12-11.
  - 20 releases between 5.0 (2026-06-13) and 5.3.6. All of them carry the same generic note about reliability and a more convenient interface.
- **Platforms:** 21 languages, iOS 18.0 or later, 213.9 MB. Also runs on iPad, Mac (M1 or later) and Vision Pro.
- **Apple Watch:** yes, watchOS 10 or later, with Watch screenshots on the page.
- **Widgets:** yes. The developer mentioned them in 2021 and 2025. Neither the description nor the version notes mention them.
- **Family Sharing:** yes. There is no iMessage app.
- **Age rating:** 13+ on the page; the lookup API still reports the older 12+. The page lists advertising, user-generated content and health topics, plus infrequent medical information, alcohol references and contests.
- **App Privacy** ([page](https://apps.apple.com/us/app/id964748094)):
  - Data used to track you: identifiers (device ID).
  - Data linked to you:
    - third-party advertising (device ID, advertising data)
    - the developer's own advertising (device ID)
    - analytics (purchase history, product interaction)
    - app functionality (health; purchase history; email address and name; user ID and device ID; crash and performance data)
- **Accessibility:** not declared.
- **Latest What's New (5.3.6):** a generic note promising better reliability and a more convenient interface.

### 1.2 Business model
- Free download. A "Full version" unlock is sold as weekly, monthly and yearly subscriptions, plus one "Full version" item with no period.
- The In-App Purchases list on the US page shows the top 10:

  | Item | US price |
  |---|---|
  | Full version (no period) | $59.99 |
  | Full version – 1 year (two listings) | $39.99 |
  | Full version 1 Year | $39.99 |
  | Full version 1 Year | $49.99 |
  | Full version – 1 month | $4.99, $7.99, $9.99 |
  | Full version – 1 week | $1.99, $4.99 |

- The Subscriptions shelf promotes the $49.99 yearly and the $9.99 monthly. Each carries a "Free Trial" offer label, but the page does not show the length.
  - A 2020 reviewer describes a 3-day trial on the yearly plan [US 2020-01-23 2★].
  - Inference: several prices for the same period point to price testing or legacy price tiers.
- **One-time option is unclear.**
  - In 2024-09 the developer said a one-time payment would come soon.
  - A paying reviewer in 2026-06 says a one-time purchase used to be possible but no longer is [PH 2026-06-14 5★].
  - So the $59.99 item exists, but whether today's paywall offers it is not visible.
- **Ads:** in the free tier. The age rating lists advertising, and reviews complain about frequent ads [IN 2025-11-26 3★].
  - One subscriber still saw ads after paying; the developer suggested force-quitting the app [IN 2024-06-02 4★].
- **Prices reviewers mention:**
  - £3.99 for the full version [GB 2019-12-07]
  - about $20 a year [US 2020-12-18]
  - about $13.5 a year [PH 2025-12-09], likely local pricing
- **Where the paywall appears (reviews):** when you pick a drink other than water, tea or coffee; when you want a custom volume; when you add an entry for an earlier day [PH 2025-12-09 1★, US 2022-06-12 4★].

| Feature | Free | Full version |
|---|---|---|
| Log water, tea, coffee | yes | yes |
| Other drinks (water-content factors; alcohol counted as negative hydration) | no | yes |
| Custom volumes | no (preset amounts only) | yes |
| Favourite drinks added in one step | no | yes |
| Reminders | yes | plus a custom notification sound |
| Statistics | basic graphs | advanced statistics; CSV export (a paying user, 2022) |
| Add entries for past days | no | yes |
| Widgets | basic | advanced widgets |
| Extra app icons | no | yes |
| Ads | shown | removed |
| Apple Watch app, Apple Health | yes (inferred; the description lists them outside Premium) | yes |

Sources for this table:
- The description names different beverages, detailed statistics and custom volumes as Premium.
- Developer replies:
  - The free version has water, tea, coffee and notifications [US 2024-11-14] [NZ 2026-09-18].
  - The full version means no ads, extra icons, advanced statistics, favourites, advanced widgets and a custom sound [IN 2025-09-22].
- Reviews as cited.

### 1.3 Features (grouped, own words)
- **Logging:** pick a drink and a volume on the iPhone or the Watch. Custom volumes, favourites and backdating are paid.
- **Drinks:**
  - Water, tea and coffee are free.
  - A long paid list counts each drink's water content: soup, kefir, smoothies, herbal tea, and alcohol counted as negative hydration [US 2020-12-18] [AU 2022-04-07].
  - A 2026 paying reviewer mentions new coffee and sugar tracking [PH 2026-06-14].
- **Goal:** a water-requirement calculator from body measurements, which can come from Apple Health; weight tracking is included. The description tells users to adjust for activity and climate themselves.
- **Reminders:** scheduled reminders, as often as every 15 minutes [NZ 2026-09-16].
  - The developer explained two smart rules in 2021:
    - a reminder is skipped if you drank within half the interval;
    - reminders stop after two days without opening the app.
  - The developer added that logging only from the widget counts as not opening the app, so it can silence reminders [NZ 2021-09-02, reply].
  - A custom sound is paid.
- **Widgets, Watch, Siri, Live Activity:**
  - The Watch app is long-standing; the description calls it one of the first.
  - Drinks can be added from the widget (developer, 2021). Advanced widgets are paid.
  - No evidence of Siri/Shortcuts, Control Center or a Live Activity.
- **Apple Health and sync:**
  - Writes water to Health and reads body measurements.
  - Optional account sign-in; Sign in with Apple arrived in 2019.
  - A 2019 update briefly showed a stranger's account data to one user; this was fixed [AU 2019-11-05 5★].
  - Data carried over to a new iPad [US 2021-09-27].
  - One reviewer used the app while not logged in [IE 2022-12-27].
- **History and insights:** daily, weekly and monthly graphs. Advanced statistics are paid; so is CSV export, per a paying user [AU 2022-04-07].
- **Gamification and social:**
  - Motivational awards and achievements, plus tips about water.
  - One 2023 reviewer describes adding family and friends; this is unverified, and the description does not mention it.
  - Sharing the app sends an image instead of a link [PH 2024-06-06].
- **Personalization:** dark mode (present since 2019, per reviews), extra app icons (paid), metric and fl oz units.

### 1.4 Reviews
- **Sample:** 100 unique reviews, 10 from each of the ten storefronts, dated 2017-07-10 to 2026-09-16.
  - By year: 2017 4, 2018 12, 2019 19, 2020 5, 2021 12, 2022 14, 2023 8, 2024 10, 2025 8, 2026 8.
  - 84% predate 2025, so many describe older prices and features.
- **Rating mix (5..1 stars):** 58 / 22 / 10 / 4 / 6%. The 1–2★ share is 10% against 4.4% lifetime. The sample averages 4.22 against 4.65 lifetime.
- **Developer replies:** 50 of 100, including 15 of the 16 reviews from 2025–2026, usually within one or two days.

Theme counts are numbers of reviews; one review can carry several tags.

| Theme | Praise | Complaint | Request |
|---|---|---|---|
| simplicity | 21 | 0 | 0 |
| reminders_reliability | 18 | 3 | 0 |
| drinks | 10 | 8 | 6 |
| paywall_basic | 2 | 12 | 3 |
| bugs | 0 | 17 | 0 |
| watch | 7 | 7 | 0 |
| design | 9 | 0 | 0 |
| support | 8 | 0 | 0 |
| history_stats | 7 | 0 | 1 |
| price_high | 0 | 8 | 0 |
| reminders_control | 6 | 0 | 0 |
| wants_lifetime | 1 | 0 | 5 |
| health_sync | 3 | 3 | 0 |
| gamification | 4 | 0 | 2 |
| edit_logs | 1 | 2 | 2 |
| sync_backup | 1 | 3 | 0 |
| cups | 2 | 1 | 1 |
| ads | 0 | 3 | 0 |
| goal | 1 | 1 | 1 |
| social | 1 | 1 | 0 |
| reminders_annoying | 0 | 1 | 0 |
| privacy | 0 | 1 | 0 |
| other:tips (water tips; one says a tip could feed disordered eating) | 3 | 1 | 0 |
| other:age_rating / day_start / scan_label / trial_access | 0 | 1 / 0 / 0 / 0 | 0 / 1 / 1 / 1 |

Zero mentions: trial_billing, bait_switch, widget, siri_shortcuts, units, onboarding.

**Top complaints**
1. **Bugs (17).**
   - The app crashed or froze on launch after an update (2021–2024) or crashed on the Statistics screen (2022).
   - The Watch app froze or would not open, and in 2018 it drained a Watch's battery.
   - The developer usually fixed these within days, and several reviewers raised their stars afterwards [US 2022-06-12] [GB 2021-01-05] [AU 2022-12-08].
2. **Basics behind the paywall (12) and limited drinks (8).**
   - Only water, tea and coffee are free.
   - Logging an exact amount from your own cup needs the paid tier [US 2024-05-29 2★].
   - A 2026 reviewer still notes that coffee and other drinks cost extra [NZ 2026-09-16 4★]. The developer replied that coffee is free.
3. **Price and subscription (8).** Reviewers call it too expensive for a water tracker and object to paying again and again [NZ 2021-07-14] [US 2024-11-13] [PH 2025-12-09].
4. **Watch (7).** Entries differ between the Watch and the iPhone, Watch entries do not reach Health, and the Watch app is slow or unstable. All seven reviews date from 2017–2019.
5. **Ads (3), Health (3), sync (3).**
   - Frequent ads, and ads that appeared after subscribing.
   - Weight sync with Health failed.
   - The 2019 account mix-up showed one user another person's profile.

**Top requests**
- More drinks, or free access to them (6 drink requests plus 3 asking for them free): soda, diet soda, custom drinks.
- A one-time purchase (5).
- Backdating or editing amounts (2).
- More achievements or challenges (2).
- One each:
  - a configurable start of day, so drinks after midnight count for the previous day [NZ 2020-08-22];
  - scanning a drink's nutrition label or barcode [US 2022-04-15];
  - a way to try the paid drinks [US 2020-01-23].

**What paying users say (10 reviews mention paying)**
- **Worth it (4):**
  - backdating was essential [US 2022-06-12 4★];
  - no regrets, and the data moved to a new iPad [US 2021-09-27 5★];
  - tracking every liquid, plus statistics, CSV export and support [AU 2022-04-07 5★];
  - a one-time purchase from earlier years [PH 2026-06-14 5★].
- **Not worth it or resented (4):**
  - the £3.99 full version was not worth it over the lite version [GB 2019-12-07 4★];
  - ads continued after subscribing [IN 2024-06-02 4★];
  - Premium is mostly ad removal and icons [IN 2025-09-18 4★, probably a subscriber];
  - the app was unresponsive and the reviewer demanded a refund [SG 2024-09-23 1★].
- **Neutral (2):**
  - a yearly subscriber at about $20 values the hydration factors but hit a Health weight bug [US 2020-12-18 3★];
  - a yearly subscriber's crash was fixed the same day [IN 2022-06-13 5★].

**Notable developer replies (paraphrased)**
- The free version includes the three most popular drinks and notifications (2024, 2026).
- The subscription exists because the company has no investors and must pay its staff. This was said twice in 2024 and twice in 2025.
- Listed full-version benefits: no ads, extra icons, advanced statistics, one-step favourites, advanced widgets, custom sound (2025-09).
- Plans and promises:
  - a one-time payment soon (2024-09);
  - custom drinks and a lower price for new and existing users (2019-12);
  - barcode reading would be considered (2022).
- Explained the smart reminder suppression (2021).

### 1.5 Signals for a small, privacy-first, one-tap tracker
- The free/paid line sits at *which drinks you may log* and *whether you can fix a missed log*, and it produces the most resentment in this sample: 12 paywall and 8 drink-limit complaints, plus 9 requests.
  - Paywalled backdating turned a liked app into a 1★: a reviewer who missed a log just after midnight could not add it to the previous day [PH 2025-12-09].
  - People accept paying for extras, not for logging what they drank or fixing the record. Free editing and a forgiving day boundary are cheap goodwill.
- A recurring subscription for a simple tracker keeps drawing one-time-purchase requests (5), even though fast replies and same-day crash fixes won back several reviewers. The developer's own 2024 promise of a one-time option shows the pressure.
- Its reminder logic treats a user who logs only from the widget as inactive and can stop reminding them (developer, 2021). A tracker whose whole point is one-tap logging from widgets, the Watch or Siri should count those logs as activity.
- Its App Privacy label tracks by device ID and links advertising data. Nobody in the sample complains about this, so a privacy-first tracker gains from privacy only if it shows it.

---

## 2. Drink water: Drinking reminder, TMEDILAB (id 1478980974)

Sources: [lookup](https://itunes.apple.com/lookup?id=1478980974&country=us) · [US product page](https://apps.apple.com/us/app/id1478980974) · [US reviews](https://apps.apple.com/us/app/id1478980974?see-all=reviews) (same pattern for the other storefronts).

### 2.1 Snapshot
- **Ratings:** 22,635 US ratings, average 4.60.
  - Histogram: 5★ 17,121 (75.6%), 4★ 3,543 (15.7%), 3★ 1,050 (4.6%), 2★ 374 (1.7%), 1★ 547 (2.4%). 1–2★ share 4.1%.
- **Release history:** first released 2019-10-23. Latest is 2.11 on 2026-07-27; there has been no update since.
- **Platforms:** 33 languages, iOS 15 or later, 69.2 MB. Also runs on iPad, iPod touch, Mac (M1) and Vision Pro.
- **Apple Watch:** yes, since 2.10 on 2026-07-02 (watchOS 10 or later).
- **Widgets:** yes, since 1.4 in May 2020, updated often.
- **Family Sharing:** not shown. There is no iMessage app.
- **Age rating:** 9+ on the page (the lookup API reports the older 4+). It lists advertising and health topics.
- **App Privacy:**
  - Data used to track you: usage data (product interaction).
  - Data not linked to you: third-party advertising (product interaction).
  - Nothing else is declared.
- **Accessibility:** not declared.
- **What's New 2.11:** smarter reminders fitted to the user's routine, personalised goals, Home Screen widgets, visual progress, and fixes.

### 2.2 Business model
- Free and ad-supported. A Premium/Pro subscription removes all ads and unlocks unnamed premium features (developer replies, 2026). Neither the listing, the replies nor a web search name those features (see Gaps).
- In-App Purchases on the US page:
  - Weekly Premium $3.99 and $2.99
  - Monthly Premium $7.99
  - Yearly Premium $29.99
  - Offers: Yearly $23.99 and $20.99; Monthly $6.39 and $5.49; Weekly $2.39 and $1.99
- No lifetime or one-time ad removal is listed, and the page shows no trial.
- **History:**
  - Reviewers from 2019 to 2026 praise it as free: 15 reviews, 4 of them from 2025–2026.
  - A 2021 reviewer had already subscribed [US 2021-08-23].
  - A 2023 reviewer said it does not nag to buy Premium [IN 2023-01-28].
- **Where ads appear:** at startup (2021), sometimes freezing the app while an ad loads [AU 2021-02-07].
  - Scam-style ads claiming the phone is infected (2024) [US 2024-04-29 2★].
  - Back-to-back ads blocking use on day two (2025) [NZ 2025-01-21 1★].

| Feature | Free | Premium/Pro |
|---|---|---|
| Logging, about 20 drink types, choice of amount | yes (per reviews up to 2025) | yes |
| Reminders, bedtime mode | yes | yes |
| Charts by week, month and year | yes | yes |
| Achievements | yes | yes |
| Widgets, Watch app, smart reminders (2026) | yes; tier unknown | unknown |
| Ads | shown | removed |
| Other premium features | unknown | unknown (not documented) |

### 2.3 Features (grouped, own words)
- **Logging:**
  - Pick a drink and an amount.
  - Quick amount adjustment, favourites on the Home screen and drink search arrived in 2.6 (2025-05). Recent drinks arrived in 2.2 (2022).
  - The description says past amounts can be adjusted.
- **Drinks:** nearly 20 drinks, each with its water content; reviewers praise the variety.
- **Goal:** from gender and weight; personalised goals arrived in 2.11.
- **Reminders:**
  - Interval reminders and a bedtime window, smart reminders (2.11), and sleep-time information (2.8).
  - Until 2.11, each reminder had to be edited one by one [CA 2026-05-04]. The developer says this improved in 2.11.
- **Widgets, Watch, Siri:** Home Screen widgets (2020) and the Watch app (2026-07). No evidence of Siri, Live Activity or Lock Screen widgets.
- **Apple Health and sync:** writes drink history to Health's Nutrition section. Data does not sync to the Mac version [CA 2025-06-27].
- **History:** charts by week, month and year, and an option to delete old data (2.8).
- **Gamification:** achievement badges and a human-body graphic that fills as you drink.
- **Personalization:** a well-liked UI, though one 2025 redesign confused a long-time user [AU 2025-05-06].

### 2.4 Reviews
- **Sample:** 80 unique reviews: US 10, GB 10, CA 10, AU 10, NZ 3, IE 5, IN 10, SG 9, ZA 10, PH 3. Dated 2019-12-10 to 2026-05-04.
  - By year: 2019 1, 2020 17, 2021 13, 2022 10, 2023 14, 2024 7, 2025 11, 2026 7.
- **Rating mix (5..1 stars):** 65.0 / 21.2 / 7.5 / 2.5 / 3.8%. The 1–2★ share is 6.2% against 4.1% lifetime. The sample averages 4.41 against 4.60.
- **Developer replies:** 4 of 80. All are dated July–September 2026 and answer reviews from 2025–2026.

| Theme | Praise | Complaint | Request |
|---|---|---|---|
| drinks | 20 | 1 | 5 |
| simplicity | 20 | 0 | 0 |
| reminders_reliability | 19 | 1 | 0 |
| design | 17 | 1 | 1 |
| ads | 7 (ads tolerable) | 13 | 0 |
| paywall_basic (praise = being free) | 15 | 0 | 0 |
| goal | 8 | 1 | 1 |
| reminders_control | 5 | 2 | 2 |
| history_stats | 7 | 0 | 0 |
| gamification | 5 | 0 | 2 |
| cups | 6 | 0 | 0 |
| edit_logs | 1 | 0 | 3 |
| wants_lifetime | 0 | 0 | 3 |
| widget | 0 | 0 | 2 |
| watch | 1 | 1 | 0 |
| sync_backup | 0 | 2 | 0 |
| units | 1 | 0 | 1 |
| health_sync / bugs / support | 1 / 0 / 1 | 0 / 1 / 0 | 0 |
| other:tips | 2 | 0 | 0 |
| other:tone (discouraging warning-style messages) | 0 | 1 | 1 |
| other:review_nag / phone_dependence / remaining_display / scan_label | 0 | 1 / 1 / 0 / 0 | 0 / 0 / 1 / 1 |

Zero mentions: price_high, trial_billing, bait_switch, reminders_annoying, siri_shortcuts, social, privacy, onboarding.

**Top complaints**
1. **Ads (13; 4 of them from 2025–2026).**
   - The ad load grew over time [US 2024-04-29].
   - Scam-style ads claiming the phone was infected appeared (2024).
   - Back-to-back ads blocked logging [NZ 2025-01-21].
   - The app freezes while loading an ad [AU 2021-02-07].
   - One reviewer found no way to remove the ads [CA 2025-07-10].
2. **Reminder setup (2):**
   - In 2020 a user could not set reminder times [SG 2020-01-12].
   - Each reminder had to be edited separately [CA 2026-05-04].
3. **Singles:**
   - notifications that never arrived [AU 2026-04-01];
   - no sync with the Mac version [CA 2025-06-27];
   - a review prompt that kept returning after the user declined [US 2021-02-27];
   - warning-style messages that discourage instead of motivate [AU 2020-09-21];
   - no Watch app before July 2026 [CA 2026-05-04].

**Top requests**
- More drink types (5).
- Backdating with a time (3).
- A small one-time fee to remove ads (3) [IN 2022-02-27] [AU 2023-02-26] [CA 2025-06-27].
- Home Screen widgets (2). One is from April 2020, before widgets shipped. The other is from 2023, after they existed, which suggests users could not find them (inference) [IN 2023-01-28].
- More badges (2) and more reminder control (2).
- Showing how much is left to drink (1).

**What paying users say (1 review)**
- A US subscriber in 2021 found the subscription worth it, but only for someone who uses all its features daily. They still wanted better goal options and sync [US 2021-08-23 4★].

**Notable developer replies (all 2026)**
- A new version brings smarter reminders, a better ad experience, more reliable notifications and Apple Watch support.
- Pro removes all ads and unlocks every premium feature. This was pitched in replies to ad complaints [CA 2025-07-10] [NZ 2025-01-21].
- Troubleshooting steps for notifications.

### 2.5 Signals for a small, privacy-first, one-tap tracker
- A genuinely free core earns the strongest praise here: 15 reviews celebrate it being free and 20 praise the drink variety. That core is roughly 20 drinks, charts, reminders and achievements, so free breadth drives goodwill.
- Ads cost it the most: 13 of 80 reviews complain, recent ones about scam ads and blocked logging. An ad-free tracker has a clear contrast story.
- Ad-weary users ask for a small one-time fee (3), but TMEDILAB sells only weekly, monthly and yearly plans. A modest one-time unlock answers what these users ask for.
- The Watch app and an editable reminder schedule arrived only in mid-2026, after users asked. Reminders and the Watch remain table stakes.
- The developer answered 4 reviews in 80, all in 2026 and all with an upsell. Compare My Water's 50 replies.

---

## 3. HidrateSpark Water Tracker (id 1056269374)

Sources:
- [lookup](https://itunes.apple.com/lookup?id=1056269374&country=us) · [US product page](https://apps.apple.com/us/app/id1056269374) · [US reviews](https://apps.apple.com/us/app/id1056269374?see-all=reviews) (same pattern for the other storefronts)
- Hidrate's blog, [4 exclusive features of the new premium HidrateSpark app](https://hidratespark.com/blogs/hidrate-spark/4-exclusive-features-of-the-new-premium-hidratespark-app) (July 11, 2023)
- Hidrate's page [Meet the HidrateSpark App](https://hidratespark.com/pages/app)

### 3.1 Snapshot
- **Ratings:** 19,813 US ratings, average 4.55 (the page shows 4.5).
  - Histogram: 5★ 16,075 (81.1%), 4★ 1,356 (6.8%), 3★ 712 (3.6%), 2★ 482 (2.4%), 1★ 1,188 (6.0%).
  - The 1–2★ share is 8.4%, the highest of the four apps.
- **Release history:** first released 2015-12-14. Latest is 4.9.1 on 2026-09-30.
  - 4.9.1 brings minor fixes and a better firmware-update flow.
  - 4.9.0 (2026-08-31) redesigned the Home screen and added a monthly summary.
  - 4.8.0 (2025-12-29) added 17 languages.
- **Platforms:** 18 languages, iOS 16.6 or later, 327.9 MB. Also runs on iPad and Vision Pro; no Mac is listed.
- **Apple Watch:** yes (watchOS 7 or later).
- **Widgets:** yes (description).
- **Family Sharing:** yes. There is no iMessage app.
- **Age rating:** 4+, with no advertising flag.
- **App Privacy** (the widest collection of the four):
  - Data used to track you: contact info (email address).
  - Data linked to you:
    - analytics (product interaction, crash data)
    - product personalization (health, fitness, precise location, photos or videos, other user content, sensitive info)
    - app functionality (health, fitness, precise location, email address, name, photos or videos, customer support, other user content, user ID, sensitive info)
  - Not linked: the developer's advertising (email address).
- **Accessibility:** no features declared.

### 3.2 Business model
- The app is free. Hidrate earns from smart bottles sold separately, plus a HidrateSpark PREMIUM subscription and Glow Studio.
- **In-App Purchases on the US page:**
  - HidrateSpark PREMIUM $1.99
  - HidrateSpark PREMIUM $14.99
  - Glow Studio $4.99
- The page does not label periods. The description says Premium is monthly or annual with a one-month free trial. Hidrate's 2023 blog gives $1.99 a month or $14.99 a year with a one-month free trial.
- **Premium features** (description marks, Hidrate's app page and the 2023 blog):
  - 40+ extra beverages (Hidrate's app page says 60+)
  - a Hydration Score based on how evenly you drink through the day
  - 30+ wallpapers
  - custom glows (Glow Studio)
  - the blog also presents fitness-watch integration, a leaderboard and a bottle-location finder as Premium-app features
- **Glow Studio** is also a $4.99 item. Reviewers paid A$7.99 [AU 2021-08-31] and about $8 [AU 2022-05-02], and another bought the glow unlock without naming a price [GB 2021-06-15].
  - Inference: it is sold on its own and also bundled into Premium.
- **No lifetime option.** One reviewer says the model changed from a one-time purchase to a subscription for much the same features [NZ 2025-03-01 1★]. Another says features that used to be free now need a subscription [CA 2026-10-30 1★].
- **Ads:** no third-party ads. Reviewers describe in-app promotions for Premium and for new bottle colours [US 2022-06-19] [US 2024-09-22] [NZ 2026-07-14].
- **Where the paywall appears (reviews):** logging other drink types, editing glow colours, the Hydration Score and wallpapers.
- **Bottle prices reviewers mention (unverified):** $65 for 21 oz (2021), $75 (2022), NZ$140 (2022), A$159 (2025), £80 (2026).

**What needs the bottle and what is free**

| Feature | Free, no bottle | Premium | Needs the bottle |
|---|---|---|---|
| Manual logging of water, tea, coffee | yes | yes | no |
| Other beverages (40+ in the listing, 60+ on Hidrate's site) | no | yes | no |
| Daily goal from weight, age, height, sex, activity, weather, elevation | yes* | yes | no |
| Phone reminders, hourly goals, pacing target | yes* | yes | no |
| Hydration Score | no | yes | no |
| Trophies, streaks, friends, challenges | yes* | the leaderboard is listed under Premium (2023 blog) | no |
| Apple Watch app, Home Screen widgets, Apple Health | yes* | — | no |
| Other fitness trackers | unknown | listed under Premium (2023 blog) | no |
| 30+ wallpapers | no | yes | no |
| Dark or light mode | yes | — | no |
| Automatic sip tracking (senses weight change) | — | — | yes |
| Glow reminders and 8 glow colours | — | — | yes (colours on PRO bottles) |
| Glow Studio (design your own two-colour glows) | no | yes, or $4.99 | yes (PRO bottle) |
| Find my bottle (location of last sync) | — | listed under Premium (2023 blog) | yes |
| Bottle battery, calibration, firmware updates | — | — | yes |

\* Not marked as Premium in the App Store description; not checked in the app.

Hidrate's own listing and app page say the bottle is not required ([App page](https://hidratespark.com/pages/app); App Store description). Two reviewers praise using it without a bottle [GB 2018-11-21] [AU 2023-02-02].

### 3.3 Features (grouped, own words)
- **Logging:**
  - Automatic with the bottle: each sip is sensed by weight change. The developer clarified in 2025 that the bottle does not measure how much water is left.
  - Manual entries, and a log of sips you can correct.
  - One 2022 reviewer found corrections took too many steps after a redesign [US 2022-06-19].
- **Drinks:**
  - Water, tea and coffee are free; 40+/60+ more are Premium.
  - Branded flavour drinks appear in the list.
  - No custom drinks: requested in 2022 and 2026.
- **Goal:**
  - Calculated from the body, adjusted with location-based weather, elevation and humidity and with fitness trackers (developer, 2021).
  - Hourly goals and a pacing target.
  - One 2023 reviewer saw the goal saved wrongly on bad network [ZA 2023-04-27]. Another found weather had no visible effect [IE 2026-08-13].
- **Reminders:**
  - Phone notifications plus the bottle's glow.
  - A 2022 reviewer says glow alerts are capped at 12 a day [US 2022-11-12].
  - No custom interval such as every 15 minutes [AU 2024-05-14].
  - One user's notifications had no sound or vibration [US 2021-01-15].
- **Widgets, Watch, Siri, Live Activity:**
  - Watch app with a complication.
  - Home Screen widgets show blank or white when iOS 18 or iOS 26 icons are tinted or clear. The developer confirmed in 2025-11 that only the default icon style is supported [PH 2025-10-21] [CA 2025-06-23] [IE 2025-12-15].
  - A Lock Screen widget has been requested (2023, 2024).
  - No evidence of Siri or a Live Activity.
- **Apple Health and sync:**
  - Apple Health, plus other fitness apps. An account and cloud sync are required [GB 2026-03-11].
  - In one 2022 case Health received only manual entries; the developer blamed a second device (an iPad) doing the syncing [US 2022-11-12].
  - A paying member lost two years of data after an update logged them out [SG 2025-01-05].
  - Sign-in failures [AU 2022-08-17]; VPN connections are blocked [NZ 2025-03-01].
- **History and insights:** history calendar, monthly summary (4.9.0), and the Hydration Score (Premium).
- **Gamification and social:**
  - Friends, challenges, trophies, streaks.
  - A photo of the glowing bottle was called a gimmick in 2023 [NZ 2023-02-14].
  - Social pages were updated in 4.7.0 (2025-09).
- **Personalization:** dark or light mode, wallpapers (Premium), glow colours.

### 3.4 Reviews
- **Sample:** 95 unique reviews: US 10, GB 10, CA 10, AU 10, NZ 10, IE 9, IN 10, SG 10, ZA 6, PH 10. Dated 2018-04-11 to 2026-11-18.
  - By year: 2018 2, 2019 1, 2020 3, 2021 13, 2022 15, 2023 19, 2024 9, 2025 15, 2026 18.
- **Rating mix (5..1 stars):** 25.3 / 9.5 / 15.8 / 9.5 / 40.0%. The 1–2★ share is 49.5% against 8.4% lifetime. The sample averages 2.71 against 4.55.
  - The featured sample is far more negative than the lifetime histogram.
  - The 33 reviews from 2025–2026 average 2.09, with twenty 1★.
- 60 of 95 reviews concern the bottle together with the app.
- **Developer replies:** 20, mostly directing users to support by email.

| Theme | Praise | Complaint | Request |
|---|---|---|---|
| bugs | 0 | 36 | 0 |
| other:bottle_sync (sips not syncing, sync loops, firmware) | 9 | 20 | 0 |
| other:bottle_hw (battery, puck, lid, straw, accuracy) | 8 | 10 | 4 |
| other:glow (glow reminders, Glow Studio) | 4 | 13 | 5 |
| other:bottle_tax (paying for the app on top of the bottle) | 0 | 17 | 0 |
| drinks | 0 | 10 | 4 |
| design | 2 | 9 | 0 |
| widget | 0 | 9 | 2 |
| paywall_basic | 0 | 9 | 0 |
| reminders_reliability | 4 | 5 | 0 |
| support | 3 | 5 | 0 |
| price_high | 0 | 7 | 0 |
| social | 3 | 3 | 0 |
| sync_backup | 0 | 6 | 0 |
| watch | 1 | 3 | 1 |
| health_sync | 3 | 1 | 1 |
| reminders_control | 1 | 3 | 1 |
| goal | 1 | 3 | 1 |
| ads (house promotions) | 0 | 3 | 1 |
| history_stats | 1 | 3 | 0 |
| gamification | 1 | 2 | 1 |
| simplicity | 4 | 0 | 0 |
| units (incl. a Chinese language request) | 0 | 0 | 3 |
| wants_lifetime | 0 | 0 | 2 |
| bait_switch | 0 | 2 | 0 |
| other:no_bottle_use | 2 | 0 | 0 |
| cups / edit_logs / privacy / onboarding / other:vpn_block | 0 | 0 / 1 / 1 / 1 / 1 | 1 / 0 / 0 / 0 / 0 |

Zero mentions: trial_billing, reminders_annoying, siri_shortcuts.

**Top complaints**
1. **App bugs (36) and bottle sync failures (20).**
   - Sips spin and never record; sync gets stuck in a loop that needs reinstalling and a bottle reset.
   - Firmware updates fail; updates break sync (2026); the app will not open (2026-11).
   - The History tab got worse after a 2022 redesign.
2. **Paying for the app on top of an expensive bottle (17), basics behind the paywall (9), price (7).**
   - Logging other drinks needs about £15 or $20 a year [GB 2024-12-11] [CA 2023-06-14].
   - Custom glow colours cost extra [AU 2022-05-02].
   - Features once free now need a subscription, and a one-time purchase turned into a subscription (bait_switch 2, both 2025–2026).
3. **Glow (13).**
   - The bottle only flashes briefly, so it does not remind unless you watch it.
   - Glow Studio is poor value: only two colours, or only one of three glow types customisable.
4. **Hardware (10):**
   - the puck battery stops holding a charge and is costly to replace [US 2024-09-22] [CA 2026-10-30];
   - mould in the lid [CA 2026-11-12];
   - the straw stops working when the bottle is half empty;
   - inaccurate readings; slow pairing.
5. **Widgets (9).**
   - Blank in tinted or clear icon modes on iOS 18 and 26, stale data.
   - Opening from a widget showed the wrong date.
   - No Lock Screen widget.
6. **Account and sync (6) and support (5).**
   - Sign-in failures and data loss.
   - Slow or scripted support (2024–2026). Three older reviews praise quick fixes, including during a 2019 server outage.

**Top requests**
- Glow options (5): more colours and gradients, per-LED patterns, a glow that stays on while you are behind, glow reminders at an interval you choose (for medical reasons).
- Drinks (4): milk, sparkling water, soda, hot chocolate, matcha, custom drinks, favourites.
- Hardware (4): a battery percentage, a better straw, a car mode that ignores a bottle jostled in a cup holder, holiday-themed bottles.
- Language and units (3): Chinese twice, litres once.
- Lock Screen widget (2).
- One-time purchase, or a year included with the bottle (2).
- One each: custom reminder intervals, deeper Watch integration, Health sync without opening the app.

**What paying users say (5 reviews)**
- **Glow Studio:**
  - happy with the custom colours [US 2021-04-17 5★];
  - nice but expensive for what it does [GB 2021-06-15 4★];
  - A$7.99 was not worth it for two colours [AU 2021-08-31 3★].
- **Premium:**
  - disappointed that only one of three glow types can be customised [GB 2025-04-28 1★];
  - a member of a year lost two years of data after a forced logout and resents paying for that [SG 2025-01-05 1★].
- Resentment from non-payers is about paying at all after buying the bottle: 17 complaints, several explicitly calling it greed or a cash grab.

**Notable developer replies (paraphrased)**
- Widgets support only the default icon style for now; tinted support is being worked on (2025-11).
- The bottle tracks each sip by weight; it does not measure the water left (2025-06).
- The goal moves with location-based weather, elevation and humidity and with fitness trackers (2021).
- Apple Health gets data only from the device the bottle syncs with, so a second device such as an iPad can divert it (2022).
- Most other replies point users to support by email.

### 3.5 Signals for a small, privacy-first, one-tap tracker
- The angriest reviews come from charging for drink types after selling hardware (17 bottle_tax complaints). A software-only tracker should never make logging a drink feel held to ransom.
- Widgets that break in tinted or clear Home Screen modes cost reviews for over a year: 5 widget complaints from 2025–2026 alone. Correct rendering in tinted and clear modes is now expected.
- The core promise is that logged water lands reliably (20 sync complaints, 36 bug complaints). Keeping data on the device avoids this sample's account failures: sign-in errors, VPN blocks, and data lost after a forced logout.
- Turning a one-time purchase into a subscription, and moving free features behind it, shows up as bait-and-switch complaints in 2025–2026.
- HidrateSpark collects the most data of the four (precise location, sensitive info, email used to track) and requires an account. One reviewer objects explicitly [GB 2026-03-11]. A privacy-first, account-free tracker sits at the opposite end.

---

## 4. Water Tracker - Drink Reminder, Shenzhen Xinchuang (id 1404193468)

Sources: [lookup](https://itunes.apple.com/lookup?id=1404193468&country=us) · [US product page](https://apps.apple.com/us/app/id1404193468) · [US reviews](https://apps.apple.com/us/app/id1404193468?see-all=reviews) (same pattern for the other storefronts).

### 4.1 Snapshot
- **Ratings:** 3,699 US ratings, average 4.72 (the page shows 4.7).
  - Histogram: 5★ 3,158 (85.4%), 4★ 284 (7.7%), 3★ 107 (2.9%), 2★ 56 (1.5%), 1★ 94 (2.5%). 1–2★ share 4.1%.
- **Release history:** first released 2018-08-06. Latest is 5.11.6 on 2026-11-27. Frequent 2026 releases:
  - 5.7: AI drink recognition and creation, and new characters (May–June).
  - 5.8: UK alcohol units (July).
  - 5.9: AI data analysis, images and names in records, three extra-large widgets (September).
  - 5.10: optimised for iPhone Duo (October).
  - 5.11: photo recognition for logging, and a caffeine-free cola drink (November).
- **Platforms:** 17 languages, iOS 16 or later, 368.9 MB. Also runs on iPad, Mac (M1) and Vision Pro.
- **Apple Watch:** yes (watchOS 9 or later).
- **Widgets:** yes.
- **Family Sharing:** yes. There is no iMessage app.
- **Age rating:** 9+ on the page (the lookup API reports the older 4+). It lists health topics; there is no advertising flag.
- **Accessibility:** declares Dark Interface only.
- **App Privacy** (the leanest label of the four):
  - No tracking.
  - Data not linked to you only: analytics (product interaction, crash and performance data) and app functionality (health; photos or videos).
- **Latest What's New (5.11.6):** fixes and performance.

### 4.2 Business model
- Free. Premium, which the developer calls Plus in a 2026-11 reply, is sold as subscriptions or a lifetime purchase.
- In-App Purchases on the US page:

  | Item | US price |
  |---|---|
  | Permanent Version | $19.99, $29.99 |
  | Yearly Subscription | $14.99, $19.99 |
  | Quarterly Subscription | $9.99 |
  | Monthly Subscription | $2.99 |
  | Remove Ads | $0.99 |
  | Red Panda, Tabby Cat, Sloth (characters) | $0.99 each |

- **Trial:** the description says trial offers are shown in the app; no length is given.
- **Ads:**
  - A Remove Ads item exists.
  - Reviews from 2019 to 2021 mention ads in the free version [US 2019-12-24] [GB 2020-02-26] [SG 2019-12-13] [IN 2021-02-09].
  - Yet the age rating does not list advertising and the privacy label declares no advertising data. Current ad status is unknown.
- **Prices reviewers mention:**
  - about $2 to remove ads [US 2019-12-24]
  - $2–3 one-time [CA 2019-10-31]
  - $2.99 to unlock custom drinks [US 2020-07-24]
  - £4.99 or £5 for the full purchase [GB 2021-04-14] [GB 2021-02-21]
  - a lifetime purchase for under $20 [US 2026-07-28]
- Inference: the one-time price rose from roughly $2–5 to $19.99–$29.99.
- **Where the paywall appears:**
  - Frequent prompts to subscribe [IN 2023-10-11 1★].
  - In 2026 reviewers say changing a log's time, choosing a different cup and some drink types moved behind Premium [CA 2026-04-27 1★] [SG 2026-04-17 1★] [PH 2026-12-06 3★].

| Feature | Free | Premium/Plus |
|---|---|---|
| Logging water and preset drinks with a hydration ratio | yes | yes |
| Full drink list | many presets; one 2026 review says fewer now | yes |
| Custom drinks | no (2020) | yes |
| Custom cups, choosing a different cup | no (2021; 2026) | yes |
| Editing a log's time or past entries | free in 2020; paid per a 2026 review | yes |
| Apple Watch app | no (2023 review) | yes |
| Siri Shortcuts | no (2020 review) | yes |
| Widgets (one-tap logging) | yes; tier unknown | yes |
| Reminders (smart, schedule, quiet hours, weekend mode) | yes* | yes |
| Characters that fill as you drink | some | more, plus $0.99 single characters |
| Alternate app icons | yes (2023 review) | yes |
| Caffeine, alcohol, calories; AI photo recognition; AI analysis | unknown | unknown |
| Ads | shown in 2019–2021 | removed ($0.99 or Premium) |

\* Not documented as Premium; inferred.

### 4.3 Features (grouped, own words)
- **Logging:**
  - Quick-add buttons, each a drink type plus a volume; one-tap logging from widgets and the Watch.
  - AI photo recognition (2026-11); images and names on records (2026-09); past entries.
- **Drinks:**
  - Dozens of presets with water ratios, including soup and porridge, and custom drinks with your own ratio.
  - Caffeine, alcohol and calorie tracking. Alcohol raises the day's goal [GB 2021-04-14]. UK alcohol units arrived in 5.8.
  - The developer added a decaf drink after one request [CA 2026-11-08].
- **Goal:** calculated from weight, age and activity level, or set by hand. Reads weight and sex from Health.
- **Reminders:**
  - Interval and timing modes; smart reminders that shift after you log [CA 2019-10-31].
  - Weekend mode, quiet hours, and custom messages and sounds.
  - One 2025 reviewer saw a reminder arrive off schedule [SG 2025-07-20].
- **Watch, widgets, Siri:**
  - Watch app with complications.
  - Many widgets, including three extra-large ones (2026-09).
  - Siri Shortcuts (Premium per a 2020 review).
  - No evidence of a Live Activity or a Lock Screen widget; the latter was requested in 2023.
- **Apple Health and sync:**
  - Reads weight, sex and water; writes water, caffeine, alcohol and calories.
  - Syncs across devices (2020 reviews).
  - In 2026 a member's purchase did not carry to the Mac until they restored it [CA 2026-03-21].
- **History and insights:** day, week, month and year statistics; AI data analysis (2026-09).
- **Gamification:**
  - Animal and doodle characters fill with colour as you drink; dozens were added in 2026, three are sold at $0.99, and there is an AI buddy character.
  - Check-in days.
  - No social features; friends were requested in 2026.
- **Personalization:** alternate app icons, two drink-icon styles (2024), a 2026 redesign some disliked, dark interface, ml or oz.

### 4.4 Reviews
- **Sample:** 70 unique reviews: US 10, GB 10, CA 10, AU 10, NZ 4, IE 0, IN 10, SG 10, ZA 3, PH 3. Dated 2019-06-13 to 2026-12-06.
  - By year: 2019 6, 2020 8, 2021 12, 2022 9, 2023 5, 2024 7, 2025 7, 2026 16.
- **Rating mix (5..1 stars):** 72.9 / 11.4 / 5.7 / 1.4 / 8.6%. The 1–2★ share is 10.0% against 4.1% lifetime. The sample averages 4.39 against 4.72.
- **Developer replies:** 27 of 70.

| Theme | Praise | Complaint | Request |
|---|---|---|---|
| drinks | 17 | 1 | 3 |
| design | 16 | 2 | 0 |
| simplicity | 15 | 0 | 0 |
| wants_lifetime (praise = has a one-time purchase) | 14 | 0 | 0 |
| watch | 8 | 5 | 1 |
| cups | 8 | 3 | 2 |
| reminders_reliability | 6 | 3 | 0 |
| gamification | 6 | 1 | 2 |
| bugs | 0 | 9 | 0 |
| reminders_control | 6 | 0 | 1 |
| widget | 5 | 0 | 2 |
| support | 7 | 0 | 0 |
| paywall_basic | 3 | 3 | 1 |
| edit_logs | 2 | 2 | 1 |
| health_sync | 2 | 0 | 2 |
| bait_switch | 0 | 3 | 0 |
| ads | 2 | 1 | 0 |
| goal | 2 | 0 | 1 |
| sync_backup | 2 | 1 | 0 |
| units | 2 | 1 | 0 |
| price_high | 0 | 2 | 0 |
| reminders_annoying | 0 | 2 | 0 |
| history_stats | 2 | 0 | 0 |
| social | 1 | 0 | 1 |
| siri_shortcuts | 1 | 0 | 0 |
| other:tone (playful reminder copy) / other:upsell_nag | 1 / 0 | 0 / 1 | 0 |

Zero mentions: trial_billing, privacy, onboarding.

**Top complaints**
1. **Bugs (9):**
   - crashes that needed reinstalling (2022);
   - a crash on launch in December 2025, fixed in 5.2.1;
   - the Watch day not rolling over (2019);
   - reminders at the wrong time (2021);
   - refresh problems after an update (2025).
2. **Watch (5):**
   - the Watch app is Premium-only [AU 2023-04-18];
   - the complication stopped refreshing (2024);
   - custom cups were missing on the Watch (2021);
   - no vibration on the Watch (2024).
3. **Bait-and-switch (3) and basics behind the paywall (3).** All but one are from 2026:
   - features keep moving behind the paywall;
   - you can no longer change a log's time or pick a cup;
   - drink types were limited.
4. **Cups (3):** custom cup names were not shown when picking (2021), cup naming was cramped (2023), and choosing a different cup became paid (2026).
5. **Annoying reminders (2):** a red badge counter, and too many notifications.

**Top requests**
- Drinks (3): hot cocoa, warm water, and counting coffee as needing extra water the way alcohol does (the developer promised a fix).
- Cups (2): pick a custom cup by its name, including on the Watch; add your own bottle size (the developer pointed to the existing setting).
- Widgets (2): a Lock Screen widget (2023), and widgets for iOS 16.1 (2022).
- Gamification (2): an aquarium complication, a pet as AI buddy.
- Health (2): a goal from activity data in Health, and Fitbit sync.
- One each: reminders only when behind [US 2026-06-24], friends.

**What paying users say (15 reviews mention paying)**
- **Positive (12).** Most stress the low one-time price and the absence of a subscription:
  - removing ads for about $2 [US 2019-12-24];
  - $2–3 [CA 2019-10-31];
  - £4.99, which the reviewer judged a fair price [GB 2021-04-14];
  - a small one-time fee worth it [GB 2021-08-04];
  - a lifetime purchase under $20, so worth it, enjoying the characters [US 2026-07-28];
  - a one-time unlock for custom drinks and cups and the one-tap widget [US 2026-06-24];
  - the full version for caffeine and alcohol data [CA 2026-01-17];
  - Premium for Siri Shortcuts (2020);
  - and others [GB 2020-02-26] [AU 2023-06-21] [AU 2025-09-10] [AU 2020-06-12].
- **Negative (3):**
  - paid for named custom cups, but the names were not shown and the Watch lacked them [GB 2021-01-28 2★];
  - the purchase did not sync to the Mac [CA 2026-03-21 1★];
  - regrets the membership because of the nagging upsell and cramped cup naming [IN 2023-10-11 1★].

**Notable developer replies (paraphrased)**
- Practical help:
  - pointed users to settings for timing mode, creating drinks, adding cups and switching to millilitres (2021–2026);
  - told a member to restore purchases on a new device (2026).
- Fixes and changelogs: a Watch rollover fix (2019); a December 2025 crash fix in 5.2.1; a complication-refresh fix with re-adding steps (2024).
- Explained the new Minimalist and Classic icon styles (2024).
- Plans: Fitbit sync was being planned (2020); iPad landscape was promised (2025).
- Took a 2026 child-style wish list (birthday Plus trial, friends, pet AI buddy) graciously.

### 4.5 Signals for a small, privacy-first, one-tap tracker
- This is the clearest evidence for one-time pricing. Fourteen reviews praise the one-time purchase, often against subscription rivals, and 12 of 15 payers are happy.
- By 2026 its permanent price was $19.99–$29.99 (roughly $2–5 in 2019–2021; when it rose is not known), and in 2026 log-time edits, cup choice and some drinks moved behind the paywall. This produced 3 bait-and-switch complaints in 2026, two of them 1★, in a sample where 1★ is otherwise rare (6 of 70 in all). Users punish removing a free feature even in a well-liked app.
- Characters that fill with water as the day goes on are a motivation people cite and pay for (6 praise). Playful progress art earns goodwill.
- Making the Watch app paid annoyed a free user [AU 2023-04-18]. People expect the Watch app to be free.
- Its privacy label shows that a feature-rich tracker can avoid tracking and avoid linking data to the user. Its reviewers never mention privacy.

---

## 5. Cross-app

### 5.1 Feature matrix
Legend:
- **free**: usable without paying
- **paid**: needs the paid tier
- **no**: evidence says it is absent
- **unknown**: no evidence either way
- **\***: inferred (not marked paid in the listing, or one review says so)
- **bottle**: needs the HidrateSpark bottle

The year after an entry is the date of the evidence.

| Feature | My Water | TMEDILAB | HidrateSpark | Xinchuang |
|---|---|---|---|---|
| Water logging (core) | free | free | free manual; bottle automatic | free |
| Ads in the free tier | yes | yes | no (house promotions) | Remove Ads IAP; ads 2019–21; now unknown |
| One-time / lifetime purchase | $59.99 item, offer status unclear | no | no (Glow Studio $4.99 only) | yes ($19.99 / $29.99) |
| Free trial | yes (length not shown; 3 days in 2020) | none shown | 1 month | unknown length |
| drinks: other drink types | paid (free = water, tea, coffee) | free (about 20) | paid (free = water, tea, coffee) | free presets (fewer in 2026, per one review) |
| drinks: custom drinks | unknown (planned 2019) | unknown | no | paid (2020); AI creation 2026, tier unknown |
| drinks: caffeine | unknown (new in 2026, per a paying user) | unknown | no evidence | yes, tier unknown |
| drinks: alcohol | paid (negative hydration) | unknown | no evidence | yes, tier unknown |
| drinks: sugar / calories | unknown (sugar new 2026, per a review) | no evidence | no evidence | calories yes, tier unknown |
| cups: custom sizes | paid | free (choose amount) | unknown | paid (2021, 2026) |
| cups: quick add / favourites | paid (one-step favourites) | free* (favourites on Home, 2025) | unknown | free* (quick buttons) |
| edit_logs: edit or delete | unknown | free* (adjust past amounts) | free* | free 2020; time edits paid 2026* |
| edit_logs: backdate | paid | unknown | unknown | paid 2026* (free earlier) |
| goal: from weight / body | free | free | free* | free* |
| goal: weather / activity / workouts | no (manual adjustment) | no evidence | free* (weather, elevation); fitness trackers Premium (2023 blog) | unknown (requested 2021) |
| reminders: basic | free | free | free (phone + bottle glow) | free |
| reminders_control: schedule / interval | free | free (editing improved 2026) | limited (no custom interval, 2024) | free* |
| reminders_control: smart | free (skips after a recent drink) | free* (2026) | pacing target; glow when behind (bottle) | free* (shifts after logging) |
| reminders_control: quiet hours / bedtime | unknown | free* (bedtime) | free* (wake/sleep times, 2025) | free* (quiet hours, weekend mode) |
| widget: Home Screen | free basic, paid advanced | yes, tier unknown | free* (breaks with tinted/clear icons) | yes, tier unknown |
| widget: Lock Screen | unknown | unknown | no (requested 2023, 2024) | unknown (requested 2023) |
| watch: app | free* | yes since 2026-07, tier unknown | free* | paid (2023)* |
| watch: complications | yes* (a 2022 review mentions a Watch widget) | unknown | yes | yes |
| siri_shortcuts: Siri / Shortcuts | unknown | unknown | unknown | paid (2020)* |
| siri_shortcuts: Live Activity / Control Center | unknown | unknown | unknown | unknown |
| health_sync: write to Apple Health | free* | free* (Nutrition) | free* | yes, tier unknown |
| health_sync: read (weight etc.) | yes (body measurements) | no evidence | unknown | yes (weight, sex, water) |
| sync_backup: cross-device / account | optional account (Sign in with Apple) | no (Mac not synced, 2025) | account required | syncs across devices (2020), tier unknown |
| history_stats: charts | free (basic) | free | free (calendar, month summary) | free* |
| history_stats: advanced / insights | paid | no evidence | paid (Hydration Score) | AI analysis (2026), tier unknown |
| history_stats: export | paid* (CSV) | no evidence | unknown | unknown |
| gamification: achievements / streaks | free* (awards) | free (badges) | free* (trophies, streaks, challenges) | free* (check-in days) |
| gamification: characters / pets | no | no (body graphic) | no | free set plus $0.99 characters |
| social: friends / challenges | unknown (one 2023 review) | no | free* (leaderboard Premium, 2023 blog) | no (requested 2026) |
| design: dark mode / themes | dark mode (2019), tier unknown | unknown | free dark mode; paid wallpapers | dark interface; two icon styles |
| design: app icons | paid | unknown | no evidence | free (2023)* |
| units: oz / ml | free | free* | free | free |
| privacy: account required | no (optional) | no evidence of one | yes | no evidence of one |
| privacy: tracking (App Privacy label) | device ID | product interaction | email address | none |
| AI features | no | no | no | photo recognition, drink creation, analysis (2026) |

### 5.2 Combined theme table (reviews, praise / complaint / request)

| Theme | My Water (n=100) | TMEDILAB (n=80) | HidrateSpark (n=95) | Xinchuang (n=70) |
|---|---|---|---|---|
| paywall_basic | 2 / 12 / 3 | 15 / 0 / 0 | 0 / 9 / 0 | 3 / 3 / 1 |
| price_high | 0 / 8 / 0 | 0 / 0 / 0 | 0 / 7 / 0 | 0 / 2 / 0 |
| wants_lifetime | 1 / 0 / 5 | 0 / 0 / 3 | 0 / 0 / 2 | 14 / 0 / 0 |
| trial_billing | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| bait_switch | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 2 / 0 | 0 / 3 / 0 |
| ads | 0 / 3 / 0 | 7 / 13 / 0 | 0 / 3 / 1 | 2 / 1 / 0 |
| reminders_reliability | 18 / 3 / 0 | 19 / 1 / 0 | 4 / 5 / 0 | 6 / 3 / 0 |
| reminders_control | 6 / 0 / 0 | 5 / 2 / 2 | 1 / 3 / 1 | 6 / 0 / 1 |
| reminders_annoying | 0 / 1 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 2 / 0 |
| widget | 0 / 0 / 0 | 0 / 0 / 2 | 0 / 9 / 2 | 5 / 0 / 2 |
| watch | 7 / 7 / 0 | 1 / 1 / 0 | 1 / 3 / 1 | 8 / 5 / 1 |
| health_sync | 3 / 3 / 0 | 1 / 0 / 0 | 3 / 1 / 1 | 2 / 0 / 2 |
| siri_shortcuts | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 1 / 0 / 0 |
| drinks | 10 / 8 / 6 | 20 / 1 / 5 | 0 / 10 / 4 | 17 / 1 / 3 |
| cups | 2 / 1 / 1 | 6 / 0 / 0 | 0 / 0 / 1 | 8 / 3 / 2 |
| goal | 1 / 1 / 1 | 8 / 1 / 1 | 1 / 3 / 1 | 2 / 0 / 1 |
| history_stats | 7 / 0 / 1 | 7 / 0 / 0 | 1 / 3 / 0 | 2 / 0 / 0 |
| edit_logs | 1 / 2 / 2 | 1 / 0 / 3 | 0 / 1 / 0 | 2 / 2 / 1 |
| gamification | 4 / 0 / 2 | 5 / 0 / 2 | 1 / 2 / 1 | 6 / 1 / 2 |
| social | 1 / 1 / 0 | 0 / 0 / 0 | 3 / 3 / 0 | 1 / 0 / 1 |
| design | 9 / 0 / 0 | 17 / 1 / 1 | 2 / 9 / 0 | 16 / 2 / 0 |
| sync_backup | 1 / 3 / 0 | 0 / 2 / 0 | 0 / 6 / 0 | 2 / 1 / 0 |
| bugs | 0 / 17 / 0 | 0 / 1 / 0 | 0 / 36 / 0 | 0 / 9 / 0 |
| units | 0 / 0 / 0 | 1 / 0 / 1 | 0 / 0 / 3 | 2 / 1 / 0 |
| privacy | 0 / 1 / 0 | 0 / 0 / 0 | 0 / 1 / 0 | 0 / 0 / 0 |
| support | 8 / 0 / 0 | 1 / 0 / 0 | 3 / 5 / 0 | 7 / 0 / 0 |
| onboarding | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 1 / 0 | 0 / 0 / 0 |
| simplicity | 21 / 0 / 0 | 20 / 0 / 0 | 4 / 0 / 0 | 15 / 0 / 0 |
| other:tips | 3 / 1 / 0 | 2 / 0 / 0 | — | — |
| other:tone | — | 0 / 1 / 1 | — | 1 / 0 / 0 |
| other:scan_label | 0 / 0 / 1 | 0 / 0 / 1 | — | — |
| other:day_start | 0 / 0 / 1 | — | — | — |
| other:trial_access | 0 / 0 / 1 | — | — | — |
| other:age_rating | 0 / 1 / 0 | — | — | — |
| other:review_nag | — | 0 / 1 / 0 | — | — |
| other:phone_dependence | — | 0 / 1 / 0 | — | — |
| other:remaining_display | — | 0 / 0 / 1 | — | — |
| other:upsell_nag | — | — | — | 0 / 1 / 0 |
| other:bottle_sync | — | — | 9 / 20 / 0 | — |
| other:bottle_hw | — | — | 8 / 10 / 4 | — |
| other:glow | — | — | 4 / 13 / 5 | — |
| other:bottle_tax | — | — | 0 / 17 / 0 | — |
| other:no_bottle_use | — | — | 2 / 0 / 0 | — |
| other:vpn_block | — | — | 0 / 1 / 0 | — |

Share of each sample that raises a money point (paywall_basic C/R, price_high C, bait_switch C, wants_lifetime R, bottle_tax C):
- My Water: 22 of 100
- TMEDILAB: 3 of 80, plus 13 ad complaints
- HidrateSpark: 22 of 95
- Xinchuang: 6 of 70, half of them in 2026

### 5.3 Cross-app inferences (for the competitive analysis)
- **Where people draw the line.** They accept paid extras such as icons, advanced statistics and glow colours, though some still find them poor value. They resent paywalls on:
  - what they drink: other drink types and custom amounts, with 20 drinks complaints and 24 paywall_basic complaints across the four;
  - correcting the record: backdating and time edits.
- **One-time beats recurring in sentiment.** Ten requests for a one-time option across three apps, and 14 praise mentions in the fourth.
  - The one app that sold cheap one-time unlocks has the highest average (4.72). It also shows that moving free features behind the paywall (2026) brings 1★ reviews even there.
- **Ads drive steady complaints.** TMEDILAB's free breadth is praised, and its ads are the top complaint. Users ask for a small one-time fee to remove them.
- **Reliability is the other big driver of low ratings:**
  - crashes after updates (My Water);
  - sync and hardware (HidrateSpark);
  - Watch problems in three of the four apps (16 complaints).
- **Widgets now draw scrutiny.** Complaints include tinted or clear modes (HidrateSpark), Lock Screen requests (HidrateSpark, Xinchuang) and discoverability (TMEDILAB, 2023).
  - No app shows evidence of a Live Activity or Control Center control.
  - Only Xinchuang shows Siri Shortcuts, and that was paid in 2020.
- **Privacy rarely comes up in reviews, but the labels differ sharply:**
  - three of the four track (device ID, product interaction, email);
  - one requires an account;
  - one had an account mix-up (2019).
  - Inference: a privacy-first tracker has to state its stance in its own words, because reviewers will not raise it for it.

---

## 6. Method notes, deviations and gaps

**Fetching**
- 2026-12-14: 48 requests to Apple, spaced at least 3 seconds apart. All succeeded on the first try (4 lookups, 4 US product pages, 40 see-all review pages); no retries were needed.
- Raw files and scripts are in the session scratchpad:
  - raw files: `/private/tmp/claude-501/s/359955732704/scratchpad/raw/r3/<slug>/`
  - scripts: `/private/tmp/claude-501/s/359955732704/scratchpad/scripts/r3/`
  - codes: `/private/tmp/claude-501/s/359955732704/scratchpad/work/r3/codes/`

**Review samples**
- Only the featured reviews each see-all page carries: up to 10 per storefront, decoded from the page and deduplicated by id. There are 345 reviews in all.
- Some storefronts returned fewer:
  - Xinchuang: Ireland 0, New Zealand 4, South Africa 3, Philippines 3.
  - TMEDILAB: New Zealand 3, Ireland 5, Singapore 9, Philippines 3.
  - HidrateSpark: Ireland 9, South Africa 6.
- The samples are not random:
  - They lean old: 84% of My Water's reviews predate 2025.
  - HidrateSpark's sample is far more negative than its lifetime histogram (49.5% vs 8.4% at 1–2★).
  - The counts describe these samples, not the apps' users. Treat them as directional.

**Coding**
- One reader. Keywords seeded the tags, then every review was read in full. Each tag and polarity counts once per review.
- Judgement calls:
  - A complaint about locked drink types is coded as both drinks and paywall_basic.
  - Praise for being free is paywall_basic:P.
  - Praise for an existing one-time purchase is wants_lifetime:P.
  - Saying the ads are tolerable is ads:P.
  - HidrateSpark's house promotions count as ads.
- Custom HidrateSpark labels:
  - bottle_sync, bottle_hw, glow;
  - bottle_tax: paying for the app on top of the bottle;
  - no_bottle_use: praise for app-only use.
- The permission system refused one coding edit, and it was not made. It would have added paywall_basic:C to a My Water review [NZ 2026-09-16 4★]. That review stays coded drinks:C, reminders_control:P, design:P; the reviewer called the paid drinks worth it overall.

**Listing data**
- The App Store page lists at most 10 IAP items, so more may exist.
- HidrateSpark's IAP periods are not on the page. They come from its App Store description and its 2023 blog.
- Age ratings are as shown on the page (13+, 9+, 4+, 9+). The lookup API still reports older values (12+, 4+, 4+, 4+).

**Web**
- A few public web searches were run for thin themes: My Water's ads, HidrateSpark without a bottle, and the premium contents of Xinchuang, TMEDILAB and HidrateSpark.
- Only Hidrate's own blog and app page are cited. Independent articles seen while searching agreed that HidrateSpark works without a bottle, but are not cited. Search-engine snippets of older store listings showing other Xinchuang prices were not verified and are not used.

**Gaps**
1. **TMEDILAB:** what Premium/Pro unlocks besides removing ads. It is not on the page, not in its replies, and no public source was found.
2. **Xinchuang:** the exact free/paid split today, known only from reviews; whether ads still run; the trial length; and whether widgets, Health, caffeine and the AI features are paid.
3. **My Water:** whether the $59.99 "Full version" can be bought today; the current trial length; whether the Watch app and Health sync are free (inferred, not confirmed).
4. **HidrateSpark:** whether Glow Studio is still sold separately as well as in Premium; the current Premium list (the blog is from 2023); whether Apple Health and social features are free (inferred).
5. **Every app:**
   - no confirmation of Siri/Shortcuts, Control Center, a Live Activity or a Lock Screen widget, except as noted;
   - where the paywall first appears (onboarding or later) was not observed, because no app was installed.
