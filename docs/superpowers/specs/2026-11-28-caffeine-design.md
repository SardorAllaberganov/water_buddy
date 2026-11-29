# Caffeine — milligrams from coffee and tea, a daily limit and a cut-off reminder — design

Taken on the owner's *"go next"* of 2026-11-28, after the Live Activity was committed and pushed, and their choice of
*Caffeine* over a fifth language: roadmap item 1.5.4, listed as Premium and medium (`docs/ROADMAP.md` §6). Written whole for
one approval, as the owner prefers: seven rulings asked (§2), the rest recommended (§12).

## 1. What was asked, and what done looks like

**Said:** go next; then, asked whether caffeine or another language comes first, *Caffeine (Recommended)*.

**Taken to mean** (correct anything here):
- The roadmap's three parts (`docs/ROADMAP.md:644-649`): milligrams of caffeine counted from coffee and tea servings, a daily
  limit, and a reminder at a cut-off hour the user chooses — *"a second kind of reminder beside the hydration grid — its own
  identifiers, inside the 64-request cap, and no digit in its copy."*
- Premium. Logging coffee and tea stays free, as 1.5.1 made it: Premium adds the count, the limit and the cut-off, and no way
  of logging (*The Premium line*, `docs/ROADMAP.md` §1).
- It ships in 1.5 (10), with Other drinks and the Live Activity, after 1.4.3 is released.

**Read on 2026-11-28** (`file:line` on `feature/live-activity` at `d0fb112`):
- **The drink is on every serving.** `Drink` is `water, tea, coffee, juice, milk` (`WaterLog.swift:82-83`), stored as
  `WaterLog.drinkCode`, absent for water (`:57`, `:86`); an unknown code reads as water (`:90-103`). Nothing counts by drink:
  today's total sums `amount` alone (`DataManager.swift:1295-1298`). Other drinks left this item its place: *"Caffeine is
  1.5.4's: it will read the coffee and tea rows"* (its spec, line 131), and no per-drink figures in History, Insights or the
  recap, *"that is 1.5.4's, or later"* (its D7).
- **One kind of reminder.** `ReminderPlan.slots(...)` plants a grid of hours a day (`ReminderPlan.swift:230-291`); a slot's
  identifier is `prefix + day + "." + HH` (`:91`). Reaching the goal skips the rest of *today* at the top of the day's loop
  (`:258`). The horizon is `min(3, 64 ÷ hours − 1)` (`:164-166`). `NotificationManager.reconcile` files every slot in one
  wording, `reminderContent(in:)` (`NotificationManager.swift:191-201`, `:280-285`), under the one category, which carries
  *Log a Glass* (`:210`, `:234-247`).
- **Every process that files reads one plan.** The app through `requestReminderReschedule` (`DataManager.swift:2049-2068`),
  the widget extension through `AddWaterIntent`'s inline reconcile of `DataManager.shared.currentReminderSlots()`
  (`AddWaterIntent.swift:136-144`). A setting the plan reads must be readable in both, or a widget tap removes what the app
  filed. `nextReminder` is the first of today's slots (`DataManager.swift:828-836`), drawn on Home's quiet line
  (`HomeView.swift:656-714`) and History's strip (`HistoryView.swift:3007`).
- **Set B is the pattern for a Premium reminder setting.** The schedule and *Only when behind* are stored settings every
  process reads (`DataManager.swift:681-710`). Settings draws them through `PremiumAccess.gate` (`SettingsView.swift:252-265`),
  with a lock and the paywall for a free user, and *Use the standard schedule* for a lapsed one (`:856-858`, `:875-916`).
- **Premium's sets** are `understand`, `coached`, `portable` and `personal`, all on sale (`PremiumSet.swift:22-32`,
  `:139-149`); the paywall draws one row per feature (`PaywallView.swift:279`, `:296-315`).
- **Home's status** is the figure, set B's pace line for Premium, and the quiet line that *Undo* replaces
  (`HomeView.swift:557-597`). **History's heading** draws the day's total over the goal and speaks it
  (`HistoryView.swift:825-905`); a serving row names a drink that is not water (`:3177-3201`).
- **The export** has four columns, the fourth the drink (`ServingsExport.swift:72`, `:94-103`). **Apple Health** gets every
  serving as Water.

**What the references say** (read on 2026-11-28; sources at the end):
- USDA FoodData Central, caffeine per 100 g: brewed coffee 40 mg, brewed black tea 20 mg, brewed green tea 12 mg, espresso
  212 mg.
- The FDA cites 400 mg a day for most adults, and asks anyone pregnant, trying to be or breastfeeding to talk to their
  provider.
- EFSA: up to 400 mg a day raises no concern for healthy adults other than pregnant women; up to 200 mg a day from all sources
  in pregnancy and breastfeeding; single doses up to 200 mg; a single 100 mg close to bedtime may affect sleep in some adults.

**Done looks like:**
- A Premium user who logs coffee or tea sees today's caffeine against their limit on Home, each day's in History, and each
  coffee's and tea's milligrams on its row.
- They set the limit, how strong their coffee and tea are, and a cut-off hour, in one sheet from Settings.
- On every reminder day, one digit-free reminder arrives at the cut-off, telling them to switch to water.
- A free user sees one locked card in Settings and one more row in the paywall. A lapsed user keeps what they set and can turn
  the cut-off off.
- Nothing about caffeine reaches a notification's text, a widget, the Live Activity, the watch, Siri, Apple Health, the
  export, the recap or Insights.
- The gate green, the walk done, the policy and the records staged for the owner's `/commit`.

## 2. Rulings

- **R1 — how much caffeine a serving carries.** Recommended: **by its drink, at USDA's averages, each the user's to change**:
  coffee 40 mg and tea 20 mg in every 100 ml; water, juice and milk none. The sheet (§6) sets coffee from 0 to 250 mg per
  100 ml and tea from 0 to 100, in steps of 5, so an espresso drinker (212) or a green-tea drinker (12) can make the count
  theirs. A serving's caffeine is never stored: it is worked out from its amount and its drink when drawn, so a change of
  strength reads every day again. The alternative is fixed averages: simpler, and wrong for espresso and green tea.
- **R2 — the daily limit.** Recommended: **400 mg, the FDA's and EFSA's figure for healthy adults, the user's to set from 50 to
  600 mg in steps of 50.** The sheet's footnote names EFSA's 200 mg in pregnancy and says the figures are a guide, not medical
  advice. The limit is drawn, never notified: going over it changes the line's words (§7), and no reminder says so. The
  alternative is a count with no limit.
- **R3 — where it is drawn.** Recommended: **in the app, on three surfaces:**
  - Home: a line in the status, under the pace line, on a day with caffeine: *Caffeine 140 of 400 mg*, or past the limit
    *Caffeine 460 mg, 60 over*.
  - History: the same line under the heading, for the shown day, against the current limit, as every day's total is judged
    against the current goal; and each coffee's and tea's milligrams on its row, *Coffee · 100 mg*.
  - The caffeine sheet's own figures (§6).

  Not the week card, the month's figures, Insights or the recap. The alternative is History alone, leaving Home as it is.
- **R4 — the cut-off reminder.** Recommended: **off until the user turns it on, at a whole hour from 10:00 to 20:00, 14:00
  suggested; one reminder on every day that keeps its reminders, telling them to switch to water, while *Smart reminders* is
  on.**
  - It rides on the reminders' permission, so it asks for nothing new. With *Smart reminders* off, the sheet says to turn them
    on: rule `70-privacy` keeps the two taps that ask for notifications.
  - It carries *Log a Glass*, the reminder's one button. At an hour where the schedule also has a water reminder, the cut-off
    takes that hour's place: the water slot is dropped, never moved.
  - Nothing else drops it: not the goal, a drink in the hour before, or *Only when behind*. Those answer water, and the cut-off
    is about caffeine. A quiet weekday plants neither kind.

  The alternative is a cut-off with its own permission, usable with reminders off: a third tap that asks for notifications.
- **R5 — Premium, and a lapse.** Recommended: **a fifth set on sale, `PremiumSet.mindful`, with one feature, *Caffeine***.
  - A free user: Settings' card is locked and opens the paywall; Home and History draw no caffeine; the paywall gains one row.
  - A lapsed user: the lines go, and the card locks and keeps what was set. The cut-off keeps arriving, as set B's schedule
    keeps working, until they turn it off: a locked card with the cut-off on offers *Turn off the cut-off*, as set B's offers
    *Use the standard schedule*.

  The alternative is adding *Caffeine* to set B, `coached`.
- **R6 — what stays in the app.** Recommended: **caffeine stays on the app's own screens.**
  - The cut-off says no figure, in any language (rule `70-privacy`'s digit-free tests).
  - No widget, Lock Screen widget, Live Activity, watch, Siri reply, Control Center, recap or Insights note carries caffeine.
  - Apple Health stays Water only. The export keeps its four columns: the drink is there, and its caffeine follows from it.
  - The privacy policy names the three settings and the cut-off before 1.5 goes on sale.

  The alternative is writing caffeine to Apple Health as its own type, which rule `70-privacy`'s *Write only, Water only*
  would have to allow first.
- **R7 — the version.** Recommended: **1.5 (10), with Other drinks and the Live Activity, after 1.4.3 is released.** The
  alternative is a later 1.5.x.
  *(2026-11-29, superseded on the owner's "marry them and after it send for review": 1.4.3, never submitted, is folded into
  1.5 (10) and the two go to review as one. Release 1.5's spec, `2026-11-29-release-1-5-design.md`, D1.)*

## 3. The count

- **`Caffeine`**, a `nonisolated`, `Sendable` value in `DataManager.swift`, Foundation only, beside `WaterSnapshot` and
  `LiveWaterAttributes`: the limit, coffee's strength and tea's, in milligrams.
  - `Caffeine.standard` is 400, 40 and 20.
  - Its menus are its own, because its validation needs them, as `ReminderPlan.Schedule`'s are: limits 50...600 by 50, coffee
    0...250 by 5, tea 0...100 by 5. The sheet reads them.
  - `milligrams(in amount: Int, of drink: Drink) -> Int`: the amount times the drink's strength over 100, rounded to the
    nearest milligram in `Int` — `(amount × strength + 50) / 100`, saturating. Water, juice and milk give 0.
  - `total(of:)` sums a day's servings with `addingReportingOverflow` and saturates, as the totals do (rule `20-state`).
- **`DataManager.caffeineToday`** and **`caffeine(onDay:)`**: computed on read from today's rows or the shown day's, with
  `access` calls, as `nextReminder` is; stored nowhere. A row's milligrams come from `manager.caffeine.milligrams(in:of:)`,
  the model's arithmetic, never a view's.

## 4. The two keys

| Key | Holds | Absent means | Written by | Read by |
|---|---|---|---|---|
| `Key.caffeine` | `[limit, coffee, tea]`, positional | `Caffeine.standard` | the `caffeine` setter, from the sheet | the app's screens, through `DataManager` |
| `Key.caffeineCutoff` | the hour, `Int` | off | the `caffeineCutoff` setter, from the sheet | the plan, in every process that files: the app and the widget extension |

- Both are validated on the way out and discarded whole on any anomaly, as `Key.reminderSchedule` is: the wrong count, a limit
  off its menu, a strength off its steps, an hour outside 10...20. Choosing the standard values removes `Key.caffeine`;
  turning the cut-off off removes `Key.caffeineCutoff`.
- The `caffeine` setter writes its key and nothing else: no doorbell, no reschedule, no wrist publish, since nothing outside
  the app draws it. The `caffeineCutoff` setter writes its key and reschedules, as set B's setters do. Neither knows Premium
  (set B's D2).
- The phone suite goes from 17 keys to 19, and `Key.all` from 19 to 21, with the tripwire helper.

## 5. The cut-off in the plan

- **A slot of its own kind.** `ReminderPlan.Slot` gains `kind`, `.water` or `.caffeineCutoff`, `.water` unless planted as the
  cut-off. The cut-off's identifier is `prefix + day + ".caffeine"`: a pure function of the day, unique in a plan because a
  water slot's ends in two digits. One prefix, so `reconcile`'s filter, its removals by name and the one queue cover both
  kinds unchanged. *(2026-11-28: the identifier names the hour too — D5's note.)*
- **`slots(...)` gains `caffeineCutoff: Int?`.** On each day it plants, the cut-off takes its place among the day's hours in
  time order, so `nextReminder`'s first slot is still the next one:
  - today's only while its hour is ahead (`fire <= now` excluded, as for water);
  - none on a quiet weekday;
  - the water slot at the same hour dropped;
  - the goal, a drink and *Only when behind* still drop water slots only: the goal's skip moves from the top of today's loop
    to today's water slots;
  - `enabled: false` still returns `[]`, because the cut-off needs *Smart reminders*.
- **The cap.** `Schedule.horizonDays` counts the cut-off while it is on: `min(3, 64 ÷ (hours + 1) − 1)`. The densest
  schedule, 19 a day, keeps a horizon of 2 (20 × 3 = 60). `everyScheduleKeepsThePlanInsideTheCap` sweeps every schedule with
  the cut-off on and off. With it off, nothing changes for anyone.
- **The words.** `reconcile` files each slot in its kind's wording through `reminderContent(for:in:)`; water's words are
  unchanged. It keeps a pending reminder only if it is worded as its kind would be filed now, so a cut-off filed in an older
  language is filed again. Both kinds name the one category: the cut-off carries *Log a Glass*, and `ReminderResponder` logs
  the Glass for it as for any reminder.
- **`nextReminder`** may now be the cut-off. It is the next reminder iOS holds, which is what the line says.

## 6. Settings' card and the caffeine sheet

- **The card**, *Caffeine*, after *Smart reminders*. Its line says what it does. One row, its value the limit and, when on, the
  cut-off: *400 mg a day · cut-off 2 PM*. Drawn where `PremiumAccess.gate` says, as the Export card is: open for Premium;
  locked for a free user, opening the paywall; and while locked with the cut-off on, *Turn off the cut-off* beneath it.
- **`CaffeineSheet`**, presented with `.sheet(item:)` bound to an optional `Caffeine` (rule `50-views`). Each change is saved
  as it is made, as the schedule sheet's are:
  - *Daily limit*, a stepper: *400 mg*.
  - *Coffee* and *Tea*, a stepper each: *40 mg per 100 ml*, and under it what the Glass holds at that strength: *A 250 ml
    serving: 100 mg*.
  - *Cut-off reminder*, a switch and its hour, an hour control like the schedule sheet's, from 10:00 to 20:00 in the phone's
    12- or 24-hour form. Its line: *One reminder at this hour, telling you to switch to water.* With *Smart reminders* off, the
    switch is dimmed and the line says *Turn on Smart reminders in Settings to get it.*
  - The footnote: *The FDA and EFSA name 400 mg a day for most healthy adults, and EFSA 200 mg in pregnancy. Coffee and tea
    vary, so set yours above. A guide, not medical advice.*
  - *Done*, which closes it.

## 7. Home and History

- **Home:** `caffeineLine`, under the pace line, for Premium on a day with caffeine: the bolt glyph (`bolt.fill`) and
  *Caffeine 140 of 400 mg*, or past the limit *Caffeine 460 mg, 60 over*. The words say *over*, never a colour alone (rule
  `65-accessibility`). *Undo* still replaces only the quiet line. `HomeColumn` gives the vessel what is left, as it does for
  the pace line, so the line costs the vessel and never the quick-add row.
- **History:** the same line under the heading, for the shown day when it holds caffeine; and on each coffee's and tea's row,
  *Coffee · 100 mg* where the drink's name stands, spoken *Coffee, 250 millilitres, 100 milligrams of caffeine*. Month mode's
  opened day reads the same.

## 8. What leaves the app

Nothing new.
- The cut-off's title and line carry no digit and no user value: `theReminderCopyCarriesNoUserValues` and its translated twin
  read them in every language.
- The keys stay in the App Group. The watch's mirror, the widgets' snapshot, the Live Activity's content and Apple Health's
  samples are unchanged, and the export keeps its four columns.
- The policy (`PRIVACY.md` and its page) gains: the limit, the strengths and the cut-off hour, stored on the iPhone; caffeine
  worked out on the iPhone and shown only in the app; the cut-off reminder in fixed words.

## 9. The words

In English, then Russian, Uzbek and Latin American Spanish, reviewed as for Other drinks:
- The card and the sheet: *Caffeine*, *Daily limit*, *Coffee*, *Tea*, *Cut-off reminder*, and the lines and footnote above.
  Figures drawn through `%1$@ mg`, spoken through `%1$d milligrams` with plural forms (rule `70-privacy`).
- Home and History: *Caffeine %1$@ of %2$@ mg*, *Caffeine %1$@ mg, %2$@ over*, *%1$@ · %2$@ mg*.
- The paywall's row: the bolt, *Caffeine*, and the line *Counted from coffee and tea, with a limit and a cut-off.*
- The cut-off, in **both** catalogues and in `sharedKeys` (rule `80-notifications`): *Caffeine cut-off*, with the line
  *Switch to water for the rest of the day.*

## 10. How it is proved

- **Unit tests, run RED first:**
  - `CaffeineTests`, a canary that is not `@MainActor`: each drink's milligrams and their rounding, the saturating total, the
    stored form and every anomaly.
  - `ReminderPlanTests` and `ReminderScheduleTests`: the cut-off's day, hour, identifier and place in time order; none on a
    quiet day; kept past the goal, after a drink and ahead of pace; the water slot at its hour dropped; nothing changed with it
    off; the cap with it on, for every schedule.
  - `NotificationManagerTests`: each kind in its words, an older wording filed again, both kinds removed by name.
  - `CaffeineModelTests`: the setters write their keys alone; the cut-off's replans and the limit's does not; today's and a
    past day's caffeine; `Key.all` and the tripwire.
  - `PremiumSetTests` and `LocalizationTests`: the new set and row; every key in four languages, the cut-off's in both bundles.
- **UI:** `CaffeineUITests`, on a DEBUG fresh start with Premium held: the card opens the sheet; a coffee poured on Home draws
  the line; the cut-off's switch says why it is dimmed while reminders are off. A free launch: the card locked, opening the
  paywall.
- **The gate:** the five invocations, and the UI suite again on 18.6; the warnings compared by file and message with
  `d0fb112`'s, whose lists the Live Activity's gate kept.
- **The walk**, on the simulator: Home and History under and over the limit, in four languages and at the largest text size;
  the sheet; a lapse; and a cut-off delivered, set to the coming hour.

## 11. The order of the work

1. The rules' wording (§13), typed for the owner.
2. The tests, run RED.
3. `Caffeine` and the two keys in `DataManager.swift`.
4. The plan's cut-off: `ReminderPlan`, then `NotificationManager`.
5. `PremiumSet.mindful` and the paywall's row.
6. Settings' card and `CaffeineSheet`.
7. Home's and History's lines.
8. The words, in four languages, reviewed.
9. GREEN; the gate; the warnings compared.
10. The walk.
11. The policy, the docs and the records, staged for the owner's `/commit`.

## 12. Decisions

- **D1.** Caffeine is worked out, never stored: from each serving's amount and drink, at the stored strengths, when drawn.
- **D2.** `Caffeine` lives in `DataManager.swift`, Foundation only: no new shared file and no membership edit.
- **D3.** Two keys: the limit and the strengths, read by the app's screens; the cut-off, read by every process that files.
- **D4.** The cut-off is a slot kind in the one plan, under the one prefix, reconciled by the one queue.
- **D5.** Its identifier is `prefix + day + ".caffeine"`; its hour is on the slot.
  *(2026-11-28, superseded during the build, the recommended option taken: the identifier names the hour too,
  `prefix + day + ".caffeine." + HH`. The walk turned the cut-off on at 14:00 and moved it to 11:00, and iOS still held it
  at 14:00 — `reconcile` skips a request pending under its name in its own words, so a name without the hour kept the old
  trigger. Recorded in `docs/AI_CONTEXT.md` and `HISTORY.md`; rule `80-notifications` reads the new shape.)*
- **D6.** The cut-off takes the water slot's place at its hour; nothing else drops it.
- **D7.** The horizon counts it only while it is on.
- **D8.** It needs *Smart reminders*, and asks for no new permission.
- **D9.** `PremiumSet.mindful`, with one feature; a lapse keeps what was set and offers *Turn off the cut-off*.
- **D10.** Home and History draw caffeine for Premium on a day with caffeine; a past day against today's limit.
- **D11.** Over the limit is said in words, not by colour.
- **D12.** The spec is the plan, as for Other drinks and the Live Activity: §11's order, in the main loop, tests first.

## 13. The rules this needs

- **`80-notifications`:** a second kind of reminder, the cut-off: its identifier, its day and hour, what drops it and what does
  not, its words beside water's, the cap's count, and the category it shares.
- **`70-privacy`:** caffeine on the app's own screens alone; the cut-off's copy digit-free in every language and both bundles;
  Apple Health still Water only; the export still four columns.
- **`20-state`:** `caffeine` and `caffeineCutoff` join the mutation surface; caffeine is computed on read.
- **`25-shared-storage`:** the two keys and what their absence means; nineteen in the phone suite.
- **`10-architecture`:** the count of keys; caffeine is worked out by the app.
- **`15-project`:** `CaffeineSheet` app-only; `Caffeine` in `DataManager.swift`; no version check.
- **`43-concurrency`:** `Caffeine` `nonisolated`; `CaffeineTests` among the canaries.
- **`50-views`:** the card, the sheet's presentation, and Home's and History's line.
- **`65-accessibility`:** each line one element, spoken in milligrams; the sheet's controls; the dimmed switch's reason.
- **`85-testing`:** the new suites; `CaffeineUITests` on the fresh start.

## 14. Risks

- **Averages are averages.** One strength per drink cannot tell espresso from filter coffee, or green tea from black. The sheet
  lets the user choose one of each; more drinks are not in this work.
- **A health topic.** The figures are the FDA's and EFSA's, named as such. The copy gives no advice, and says so.
- **The cut-off can arrive late.** An `.active` reminder may wait in the Notification Summary, as Settings already says of
  every reminder.
- **A dense schedule loses a day of horizon** while the cut-off is on.
- **A change of strength changes every past day's caffeine**, by D1.

## 15. Yours, or mine on your word

- Approving this spec, or changing a ruling.
- The rules' wording (§13), staged for your `/commit`.
- The policy's publication, with 1.5.
- 1.5's release steps, each on your word.

## 16. Not in this work

- More drinks: espresso, decaf, energy drinks, cola.
- Caffeine per vessel.
- Caffeine still in the body at bedtime, worked out from its half-life.
- A notification when the limit is passed.
- Caffeine in Apple Health, the export, a widget, the watch, the Live Activity, Siri, the recap or Insights.
- A cut-off without *Smart reminders*.

## Sources

- USDA FoodData Central, SR Legacy, caffeine per 100 g: brewed coffee (fdcId 171890), brewed black tea (173227), brewed green
  tea (171917), espresso (171891). Read through `https://api.nal.usda.gov/fdc/v1/foods/search`.
- FDA, *Spilling the Beans: How Much Caffeine is Too Much?*:
  `https://www.fda.gov/consumers/consumer-updates/spilling-beans-how-much-caffeine-too-much`
- EFSA, caffeine: `https://www.efsa.europa.eu/en/topics/topic/caffeine`
