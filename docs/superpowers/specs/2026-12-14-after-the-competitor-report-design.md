# After the competitor report: releases 1.6 and 1.7 — design

*2026-12-14. On the owner's "according to this report, let's generate the plan to improve it and make the changes for
people paying for it", after [the competitor report](../../../AppStore/research/2026-12-14/report.md). This file says what
to build, for whom and in what order. Each large item still gets its own spec when its turn comes (`docs/ROADMAP.md`,
*What this is*). Every choice the owner has not made is a numbered decision in §9, with the recommended option taken;
reviewing this file once is the approval gate. Nothing here is built yet.*

## 1. Where things stand

Read on 2026-12-14:
- **1.5 (10) has been live since 2026-11-30 at 07:44 UTC** (the US lookup), with **0 ratings**. The repo's records still
  say *Waiting for Review*; the first item's records correct them. `release/1.5` is not merged into `main`, which holds
  1.4.3's records and is an ancestor of `release/1.5`, so it can fast-forward.
- **Revenue is $0.** The owner's Growth Journal records one Premium Yearly free week, started on 23 November, that ended
  without a paid renewal on 30 November. No purchase has been made on a device (#156).
- **The report's verdict.** WaterBuddy already gives away what rivals charge for (other drinks, fixing past entries, the
  Watch, every way of logging) and sells history, coaching, export, looks and caffeine. Its revenue is limited by
  downloads long before it is limited by what Premium holds: at RevenueCat's 2.1 % of freemium downloads paying by day 35,
  1,000 downloads make about 21 payers. Downloads follow ratings, and WaterBuddy has none.

## 2. What "for people paying for it" means here

A plan aimed at payers has three jobs, in this order:
1. **Bring in people who could pay.** The rating request fires only after a pour on Home reaches the goal, so people who
   log from the widget, the Watch, Control Center or a reminder are never asked. The listing leads with a claim that
   rivals now share.
2. **Never break a payer's trust.** A purchase or restore that fails, or a Watch or Live Activity showing old figures, is
   the fastest route from payer to one-star review in this market (report, *Money and the Watch fill the one-star
   reviews*).
3. **Sell what people pay for, and stop charging for what rivals give away.** Choosing reminder hours is free at eight of
   the nine rivals whose tier is known, and Premium here. Looks and caffeine are the extras people accept paying for, yet
   the paywall leads with history and insights, which reviewers mention least.

**Now is the cheapest moment to move the line.** With no paying users, nobody loses anything they paid for. Nothing free
moves behind Premium (*The Premium line*, `docs/ROADMAP.md` §1).

## 3. The plan at a glance

### Phase 0 — the owner's, no build, this week

| # | Step | Why |
|---|---|---|
| 0.1 | Read App Store Connect's *App Analytics* since 30 November: impressions, product page views, downloads, sessions, crashes | It says whether 0 ratings means few users or a request that rarely fires, and so how much D4 matters |
| 0.2 | Replace the Promotional Text in four languages; it changes without a build (drafted with item 6, §5.6) | The page names what rivals charge for |
| 0.3 | From TestFlight build 10: buy, restore and lapse (#156); the Live Activity (#245); caffeine (#247) | A payer's first failure costs the most |
| 0.4 | Fast-forward `main` to `release/1.5` and push (D12) | New work starts from what is live |

*(2026-12-15: 0.4 went past 1.5 — `main` was fast-forwarded to 1.7's `39144fa` on the owner's "push to main", when 1.7 (12),
which carries 1.6, was submitted for review. 0.2's text for the live 1.5 was not pasted; 1.7 carries its own.)*

### Release 1.6 — small, and soon

| # | Item | Free or Premium | Size | Rules it touches |
|---|---|---|---|---|
| 1 | Reminder hours and interval, free (§5.1) | Free; quiet days stay Premium | Small | `50-views`, `65-accessibility`, `CLAUDE.md`'s set B line |
| 2 | The paywall leads with what people pay for (§5.2) | Premium | Small | none |
| 3 | The rating request reaches people who log elsewhere, and a *Rate WaterBuddy* row (§5.3) | Free | Small | `70-privacy` (*StoreKit*), `65-accessibility` |
| 4 | One-tap pours run in the app, closing #246, #53 and #74 for those doors (§5.4) | Free | Medium; ships only if a device proves it | `40-widget`, `10-architecture`, `15-project`, `85-testing`, `CLAUDE.md` |
| 5 | Hot weather in the goal calculator (§5.5) | Free | Small | `70-privacy` |
| 6 | The listing, What's New and screenshots (§5.6) | — | Small | none (the `aso` checklist) |

### Release 1.7

| # | Item | Free or Premium | Size | Rules it touches |
|---|---|---|---|---|
| 7 | Fluid ounces (§5.7, its own spec) | Free | Large | `10-architecture`, `20-state`, `25-shared-storage`, `40-widget`, `50-views`, `65-accessibility`, `70-privacy` |
| 8 | An *Other* drink (§5.8, its own spec) | Free | Small to medium | `70-privacy` (the export's words), `50-views` |

### Later, on evidence

- Test a $29.99 lifetime once the paywall has traffic (D11).
- The next Premium item, chosen once there are payers (D10).
- Treatment A's product-page test (`AppStore/PPO/`), once the page has visitors.
- A Siri action that logs a named drink: the owner's call, because every one-tap door logs water today (the other-drinks
  spec's R4).

## 4. What a payer gets after this plan

| Set | Today | After 1.6 |
|---|---|---|
| To make it yours | Themes, app icons, your vessels | unchanged, **listed first** |
| Caffeine | Counted from coffee and tea, a limit and a cut-off | unchanged, **listed second** |
| To be coached | Your own schedule (hours, interval, quiet days); the pace line; reminders only when behind | **Quiet days**; the pace line; reminders only when behind. Hours and interval go free |
| To understand | Month view and full history, patterns, insights, the monthly recap | unchanged |
| Export | Every serving as a CSV file | unchanged |

Prices stay $2.99 a month, $19.99 a year with a free week, and $39.99 once, with Family Sharing and the three income tiers
(D11). A lapse keeps working what was set, as now: a lapsed holder's quiet days keep their silence, and a free way to clear
them stays (§5.1).

No new Premium set in 1.6 or 1.7 (D10): the report puts the free reminder window and ounces before any new set, and what
Premium holds starts to matter only once people arrive.

## 5. The items

### 5.1 Reminder hours and interval, free

**What changes.** Settings' *Schedule* row opens the schedule sheet for everyone. The first hour, the last hour and the
interval can be changed by anyone. The quiet days are drawn for everyone and locked for anyone without Premium; a tap on
them opens the paywall, as History's locked month does. The row's value loses *Premium*; the quiet days carry it.

**What stays.** `ReminderPlan.Schedule`, its key and its validation; *Only when behind*, the pace line and the caffeine
cut-off stay Premium. The menus do not change, so the 64-request sweeps hold as they are.

**A lapse.** `SettingsView.offersStandardReset` becomes *Remind me every day*, offered to a locked user whose schedule
has quiet days. It clears the quiet days and keeps their hours.

**Premium's words.** `PremiumSet.Feature.schedule` becomes `quietDays`: *Quiet days*, *No reminders on the days you
choose*, in four languages. The products' review note (`AppStore/in-app-purchases.md`, Step 6) and the coaching spec
gain a dated note.

**Tests first.** The sheet free and held; the locked quiet days opening the paywall; the lapsed path. `CoachingUITests`
move from *the row opens the paywall* to *the sheet's quiet days open the paywall*.

**Rules.** `50-views` (*The schedule is presented … for Premium alone*), `65-accessibility` (*Settings' Schedule … Premium
added while locked*), `CLAUDE.md`'s set B paragraph and the roadmap's 1.4.3 note.

### 5.2 The paywall leads with what people pay for

The paywall lists the sets in `PremiumSet`'s declaration order and leads with *See how you really drink, and what would
help.* The order becomes: make it yours, caffeine, coached, understand, export. The lead line names both kinds of extra,
drafted as *Make WaterBuddy yours, and drink with a plan.* (D3), in four languages. *Logging water is free, always.* stays.
No change to the products, the prices, the StoreKit calls or the Settings card's previews.

This is judgment, not a test: by rule the app measures nothing, so the only measure is App Store Connect's purchases.

**Tests.** `PremiumSetTests`, `PaywallScreenTests`, and any store screenshot that shows the paywall or Settings'
reminders, taken again.

### 5.3 The rating request

Today it is asked once per version, after the user's own pour on Home crosses the day's goal
(`DataManager.mayRequestReview`, `reviewStreak = 1`), and never for a goal reached from another door. Two changes (D4),
each needing rule `70-privacy`'s *StoreKit* section amended first:
- **(a) Asked when Home next appears on a day already on goal**, whichever door reached it: once per version, after Home
  has stood the confetti's pause, never in the welcome, a sheet or the paywall. This replaces the rule's *never at launch*,
  because a user who reached the goal from the widget meets Home as the app opens.
- **(b) A *Rate WaterBuddy* row in Settings**, beside *Privacy Policy*: a `Link` to the App Store's write-a-review page for
  this app's id, opened on the user's tap. The app learns nothing back.

iOS still shows its request at most three times a year per person, and never in TestFlight, so widening the moment cannot
turn into nagging. Never a reward, a wall, or a prompt of our own before iOS's: App Review allows only the provided request.

**Proof.** Unit tests of the widened decision; the request itself by hand with `-WaterBuddyReviewPrompt`, as now.

### 5.4 One-tap pours run in the app

**The problem.** The Home Screen widget's pour button, the Lock Screen rectangle's and the Control Center control run
`AddWaterIntent` in the widget extension. The extension cannot reach the app's Live Activity (#246), most likely cannot
reach the Watch link (#53), and the open app's Home can miss its write (#74).

**The change.** Those three buttons run a `LiveActivityIntent` instead, which iOS performs in the app's process, as the
Live Activity's own button already does (`LiveActivityGlassIntent`, logging through `logTheGlassInTheBackground()`). The
amount still comes from the snapshot the button was drawn from, passed as the intent's parameter (rule `40-widget`'s
*same archive*). The extension's copy never runs, and the intent is not discoverable, so Shortcuts gains no second action.
`AddWaterIntent` stays for Shortcuts, Back Tap and automations, which keep today's limits.

**Why it should work.** The Live Activity's research (spec `2026-11-27-live-activity-design.md`, *What ActivityKit
allows*) found that iOS performs a `LiveActivityIntent` in the app's process from a control and an interactive widget too.
That spec left this out only because it changes `AddWaterIntent`'s role and rule `40-widget` (its §15).

**The condition.** The control's press runs on a simulator (`chronod` performs it), so the control is tried there first.
A widget's button does not run on a simulator here (rule `40-widget`, *Proving it*), so the change ships only if the
owner's TestFlight check shows, with the app closed: a widget pour reaching the Live Activity and the Watch within seconds;
the control doing the same; a press on a locked phone; and nothing worse than today before the first unlock after a
restart. If any of these fails, the buttons keep `AddWaterIntent` and #246 stays a documented limit (D5).

**Rules.** `40-widget` (*The write door*, *The control*, *The Lock Screen widget*), `10-architecture`'s diagram,
`15-project`'s membership (the intent in both targets, as `LiveActivityGlassIntent` is), `85-testing`'s device list, and
`CLAUDE.md`'s *Two front doors*.

### 5.5 Hot weather in the goal calculator

The welcome's *Work it out for me* gains one choice, *Hot weather or heavy sweating*, adding 500 ml (D6) to
`GoalSuggestion.goal`, rounded and clamped as now. Like the weight, it is kept nowhere. It is free, because a goal is how a
day is judged. `GoalSuggestionTests`' table gains its column, the owner ruling the figure as they ruled the table on
2026-10-14. Rule `70-privacy`'s *takes a weight and an activity level and keeps neither* gains the climate.

### 5.6 The listing

Through the `aso` checklist, with release 1.6:
- **The Promotional Text first** (step 0.2): what rivals charge for is free here (other drinks, fixing past entries, the
  Watch, the Live Activity), with no ads and no account. Four languages, counted.
- **Name, subtitle and keywords**: the `aso` skill's `rank.py` on the main searches first, since "water tracker" has not
  been measured since 1.4.1's rename; a word changes only where the numbers say so, as in 1.5.
- **Description and What's New**: free reminder hours lead 1.6's What's New.
- **Screenshots**: the default set changes where a screen changed. Treatment A's *free* shot stays the product-page
  test's until the page has visitors.
- **Replies to every review**, from the first one on: the owner's.

### 5.7 Fluid ounces (release 1.7, its own spec)

A display unit, *Millilitres* or *Fluid ounces*, chosen in Settings. Amounts stay whole millilitres in the store, the
export keeps `amount_ml`, and Apple Health is written as now. Its spec must cover:
- **every surface that draws or speaks a figure**: Home, History, the sheets, the sliders' steps, the vessels, the goal,
  the welcome; the widgets and the Lock Screen widget (the snapshot carries the unit); the Live Activity's content; the
  Watch and its faces (the mirror carries it, as an optional field an older watch app ignores); Siri's answer; VoiceOver's
  plural forms in four languages; the insights' sentences and the model's figure check; the recap's image; the caffeine
  sheet's strengths;
- **one place that converts**, beside `figure(_:_:locale:)`, in whole-number arithmetic as `GoalSuggestion`'s pounds
  already are, so no `Double` holds a volume: whole ounces for display, whole millilitres on the way in, so a value set in
  ounces reads back the same;
- **rounding that agrees with itself**: a day's servings, each rounded to whole ounces, can sum to a different figure from
  the day's rounded total, and the spec decides what the screen shows so the two never visibly disagree;
- **a new key**, absent until the user chooses (D7), on `DataManager.Key`: nineteen keys become twenty.

### 5.8 An *Other* drink (release 1.7, its own spec)

A sixth drink for the long tail the reviews ask for (protein shakes, kombucha, electrolytes, sodas). It counts in full,
carries no caffeine, goes to Apple Health as Water like the others, and is `other` in the export. A stored code an older
build does not know already reads as water, so it needs no migration. Its question is room:
`theFiveDrinksFitHomeOnTheNarrowestPhoneInEveryLanguage` holds five on Home today (D9).

## 6. Rule wording

The amendments each item needs are named with it. Approving this plan approves the direction, not the wording: the
wording for all of a release's items is typed into the rule files unstaged at the release's start, for one look, and
approved by the owner before any of its code (`docs/ROADMAP.md` §8). If item 4's device check fails, its wording is
withdrawn with it.

## 7. How it is proved

- Tests first, red then green; the five-invocation gate, plus the UI suite on iOS 26.5; no new warnings against a clean
  baseline.
- Simulator walks: Settings' reminders free and held, the paywall, the rating row, the welcome's calculator, and every
  widget in the tinted and clear Home Screen modes (the blank widgets HidrateSpark's reviewers report).
- On a device, the owner's: item 4's condition; #156, #245 and #247.
- Every screenshot looked at.

## 8. Order and branches

- After step 0.4, `release/1.6` from `main`. Within it: 1, 2, 3, 5, then 4 (it needs a TestFlight build), then 6.
- The items share the string catalogues, so they run one after another in one session, not in parallel.
- Nothing is committed until the owner's `/commit`, and nothing is uploaded until the owner says so in their own message.

## 9. Decisions — recommended option taken

- **D1. Two releases**: 1.6 small and soon (items 1–6), 1.7 with ounces and *Other*. Each version reopens the
  once-per-version rating request, and ounces alone is days of work. *Instead:* one release with everything.
  *(2026-12-14, after 1.6 was committed and pushed: the owner took the alternative — "Do not upload nothing yet because we
  will do 1.7 futures also together, and we will publish all new features at once." 1.6 (11) is not uploaded; 1.7 is built
  on `release/1.7`, cut from `release/1.6`, and both ship as one version.)*
- **D2. Free the first hour, the last hour and the interval; quiet days stay Premium.** *Instead:* (a) keep the whole
  schedule Premium; (b) free the quiet days too, leaving set B with the pace line and *Only when behind*.
- **D3. The paywall's order**: make it yours, caffeine, coached, understand, export, with the lead line drafted in §5.2.
  *Instead:* keep today's order and line.
- **D4. Both rating changes, (a) and (b).** *Instead:* (b) alone, which changes nothing about when iOS's request appears;
  or neither.
- **D5. Build item 4 in 1.6 and ship it only on the owner's device check.** *Instead:* leave #246 as a documented limit.
- **D6. Hot weather adds 500 ml.** *Instead:* 350 ml, a moderate day's figure.
- **D7. Ounces follow the device's measurement system until the user chooses**, so a US iPhone shows ounces, as the
  welcome's weight unit already starts from it. *Instead:* millilitres for everyone until chosen.
- **D8. US fluid ounces only**; no imperial ounces and no pints.
- **D9. *Other* joins Home's row only if six drinks fit the narrowest iPhone at the default size in every language**;
  otherwise it is offered in the serving sheet's drinks and Home keeps five.
- **D10. No new Premium set in 1.6 or 1.7.** When there are payers, the first candidate is more of *make it yours* (two
  more themes and their icons), the kind of extra the report finds people accept paying for. *Instead:* build one now —
  two more themes, a drinks breakdown in History, or a choice of reminder sounds.
- **D11. Prices unchanged.** The lifetime's $29.99 test waits until the paywall has traffic.
- **D12. Fast-forward `main` to `release/1.5`** and build 1.6 on `release/1.6` from it. *Instead:* branch from
  `release/1.5` and merge later.
- **D13. The principle-level calls stay as the rules have them**: no workout goal until a goal per day is designed, no
  weather, no iCloud, no caffeine in Apple Health, no icon badge, no time-sensitive reminders.

## 10. Not in this work

- **#54.** A complication added mid-day shows what the watch last heard: adding it is not news to the phone, and the
  complication's extension has no link to ask with. It stays a documented limit (spec 2026-10-07 §9).
- **The avoid list**: characters to sell, ads, weekly plans, rating walls, rewards for reviews, countdown offers, a paywall
  during setup, accounts, and moving anything free behind Premium (the report's last section; `docs/ROADMAP.md` §9).
- **D13's calls**: the workout goal (1.4.11), weather, iCloud (2.0.1), caffeine in Apple Health, an icon badge and
  time-sensitive reminders.

## 11. As built (2026-12-14, evening)

Items 1–5 were built test-first on `release/1.6` in the plan's order — 1, 2, 3, 5, then 4 — each run red before its code and
green after, and item 6's text and shot written; staged, not committed. The rulings taken while building, each the
recommended option, for the owner's review:

- **Quiet days on the paywall** wear `moon.zzz.fill`, and a locked day in the schedule sheet opens the paywall over the sheet
  as `PaywallView.Entry.settings`: the sheet is Settings', and the entry is never read.
- **The way back for a locked user with quiet days** is *Remind me every day* in the sheet, which clears the days and keeps
  the hours (`Schedule.everyDay`). Settings' *Use the standard schedule* is gone, and the sheet's own *Standard schedule*
  stays free.
- **The rating request** also considers a goal reached while Home is already shown — another door's pour arriving with the
  app open — beside Home appearing on a day at its goal.
- **The one-tap pour's twin in the extension** logs through `AddWaterIntent(amount:)` should iOS ever run it, where the Live
  Activity's twin does nothing: a press that landed in the extension then still logs. Its title is *Log a Glass*, shown
  nowhere, since it is not discoverable.
- **Hot weather** adds 500 ml before the rounding and the clamp, every worked figure by hand in
  `theHotWeatherColumnHolds`.
- **The UI test does not tap *Rate WaterBuddy*:** it would leave the app for the App Store. The link's address is pinned by a
  unit test, and the walk opens it.
- **The six new strings' translations** are mine, in Russian, Uzbek and Spanish, for the owner to read.
- **The listing:** shot 6 retitled *Quiet days, you choose*, its hour cut-outs dropped, since the shot is tagged *Premium*;
  the descriptions' Premium line *Quiet days*; What's New's second paragraph is item 4's and goes if #248 fails; the review
  notes open with 1.6. The privacy policy and the support page are dated 14 December 2026. The version is **1.6 (11)**,
  because item 4's check needs a TestFlight build and 1.5's version is closed. The keywords were measured in four stores
  and kept (`AppStore/research/2026-12-14/ranks-1.6.md`).

**Walked** on the iOS 27.0 simulator, from the gate's build, between 23:06 and 23:14:

- a free user's schedule sheet opens, an interval change takes, and a tap on a locked day opens the paywall over the sheet
  and leaves the day as it was; the paywall leads with *Make WaterBuddy yours, and drink with a plan.* and the new order;
- a lapsed holder's Saturday stays quiet under the lock until *Remind me every day* clears it and keeps the hours; a
  holder's days answer;
- the calculator: 70 kg and *Moderate* make 2,500 ml, and *Hot weather or heavy sweating* 3,000 ml;
- the rating request: a goal reached through History's *+*, then Home shown, brought *Enjoying WaterBuddy?* after the pause;
- *Rate WaterBuddy* left the app for `apps.apple.com`, which a simulator, having no App Store app, cannot open; the device
  check opens it;
- the control, pressed with the app closed: iOS started WaterBuddy's own process, and the Live Activity went from 208 % to
  220 % at once, the 250 ml Glass. The widgets' buttons, a locked phone and the Watch stay #248's, for the device.

