# Release 1.7: fluid ounces and an *Other* drink, shipped with 1.6 — design

*2026-12-15. Release 1.7's own spec, as `2026-12-14-after-the-competitor-report-design.md` §5.7 and §5.8 ask, inside that
plan's D7–D9, which the owner approved as written. On 2026-12-14 the owner took D1's alternative — "we will do 1.7 futures
also together, and we will publish all new features at once" — so 1.6 and 1.7 ship as one version. For the owner's one look
together with 1.7's rule wording, typed unstaged into the rule files (that plan's §6). Nothing here is built.*

## 1. The release

- **One version, 1.7 (12)** (E1). It carries 1.6's six items — committed on `release/1.6` as `9ad59b3`–`65e8c5b` and never
  uploaded — and 1.7's two. 1.5 (10) is the precedent: it folded in 1.4.3 (9), which was never submitted.
- **Built on `release/1.7`**, cut from `release/1.6`'s `65e8c5b`.
- **Order** (E2): *Other* first, small and self-contained; then fluid ounces, which touches every figure. The two share the
  string catalogues, so they run one after the other in this session.
- **At the end:** the five-invocation gate on the whole; the walks; the version raised to 1.7 (12) in its fourteen build configurations; the
  store page rewritten for both releases — What's New, the descriptions, the review notes and the Promotional Text in four
  listings — and the keywords measured again. The screenshots stay as they are (E12).
- **On a device, from the one TestFlight build, on the owner's word:** 1.6's #248 (the one-tap pour), #156, #245, #247 and
  *Rate WaterBuddy*, and ounces on an iPhone set to the US region. If #248 fails, 1.6.4's buttons go back to
  `AddWaterIntent` and its wording is withdrawn, as planned.

## 2. *Other* (1.7.2)

A sixth drink for the long tail the reviews ask for: protein shakes, kombucha, electrolytes, sodas. The plan's §5.8 holds:
it counts in full, carries no caffeine, goes to Apple Health as Water like the others and is `other` in the export, and an
older build reads its code as water, so no migration.

- **The type.** `Drink.other`, raw value `other` — the stored code and the export's word, fixed English — and its name,
  *Other*: *Другое*, *Boshqa*, *Otra* (E3). No glyph: drinks have none (`DrinkPicker`'s note: iOS has no milk symbol).
- **Where it is offered — D9, measured.** Six capsules need 381 pt in English, 404 in Russian, 401 in Uzbek and 360 in
  Spanish against Home's 327 at the default text size; five need 313, 322, 320 and 302. Measured on 2026-12-15 with the width test's
  own sums on the Mac's SF Pro Rounded, 15 pt bold; the unit test measures the same sums on iOS's font. So Home keeps its five, and *Other* is the serving
  sheet's sixth drink, reached from History's `+` and from any serving's sheet, where `BalancedLines` already wraps the
  drinks. `Drink.home` names Home's five; the sheet takes `Drink.allCases`.
- **Everything else follows from code that is already drink-blind:** caffeine 0 (`Caffeine.strength(of:)` gains the case);
  a row draws and speaks *Other* beside its amount, as tea's does — *Other, 250 millilitres*; totals, the insights, the month
  and the recap count it in full; Apple Health gets Water; the watch knows no drinks; the export writes `other`.
- **Tests:** `DrinkTests` pin six cases; the width test keeps Home's five, by `Drink.home`; the export's sixth word; caffeine
  0; *Other* resolves in the app's four languages; a UI test chooses it in the sheet and hears *Other, 250 millilitres*.

## 3. Fluid ounces (1.7.1)

### 3.1 The choice and its key

- **Units**, in Settings' Language card under *Language* (E10): two segments, *Millilitres* and *Fluid ounces*, drawn as
  the welcome's kilograms-and-pounds switch is, each one string for sight and speech. Free for everyone.
- **Stored as `Key.volumeUnit`, the phone suite's twentieth key:** absent until the user chooses (D7), then `ml` or `floz`;
  an unknown value reads as absent. Absent follows the device's measurement system: a US region shows fluid ounces, a metric
  or British one millilitres (D7, D8). The region decides, not the app's language — `Locale.current.measurementSystem`, as
  the welcome's kilograms and pounds already do.
- **`VolumeUnit`**, a `nonisolated`, `Sendable` enum in `DataManager.swift`, Foundation only. All four targets already
  compile that file, so ounces add no shared file and no membership edit.
- **The setter**, `DataManager.volumeUnit`, writes the key for either choice, rings the widget doorbell and publishes to the
  wrist. It reschedules nothing — no reminder carries a figure — and the Live Activity follows through `LiveWater`'s
  observation, its content carrying the unit.
- **The region is injected, as the clock is.** `DataManager` and `snapshot(…)` take the measurement system, defaulting to the
  device's at the composition root; a test that depends on the unit passes it. The gate's three simulators are set to
  `en_UZ`, a metric region (read on 2026-12-14), so the suite's existing figures stay in millilitres.
- **Views read the unit from the environment**, `\.volumeUnit`, injected at every root beside `\.strings` and `\.locale`
  — the manager's on the phone, the snapshot's in a widget, the mirror's on the watch — as the language is.

### 3.2 One converter, in whole numbers

A US fluid ounce is 231 cubic inches ÷ 128 = 29.5735295625 ml = 473,176,473 ⁄ 16,000,000 ml, exactly. `VolumeUnit` alone
converts, in `Int` arithmetic as `GoalSuggestion`'s pounds already are, saturating rather than overflowing; no `Double`
holds a volume.

- **Shown** — the figure drawn for some millilitres: the nearest whole ounce, half up:
  `(2 · ml · 16,000,000 + 473,176,473) ÷ (2 · 473,176,473)`.
- **Kept** — the millilitres stored for a figure set in ounces: the fewest whole millilitres that hold it,
  `⌈n · 473,176,473 ÷ 16,000,000⌉`. So `shown(kept(n)) = n` for every n, and a value set in ounces reads back the same.
- In millilitres both are the identity.

### 3.3 Rounding that agrees with itself

The plan's question: a day's servings, each rounded to whole ounces, can add up to a different figure from the day's own
rounded total. 250 ml is 8.45 fl oz, so eight standard Glasses would each read 8 while their day of 2,000 ml reads 68. The
answer is to make what is poured in ounces whole ounces:

1. **What the user sets in ounces is whole ounces, kept as `kept(n)`:** a serving in the sheet, the goal in Settings and the
   welcome, a vessel in the editor. Keeping each at the fewest millilitres that hold it makes the sums exact. A day of whole-
   ounce servings shows the sum of their ounces for any day of up to 14 servings, since each keeps less than 1 ml over and
   half an ounce is 14.79 ml. And **a goal set at G ounces is reached exactly when the servings' ounces reach G**, for up
   to 29 servings a day.
2. **A vessel pours whole ounces** (E4). In ounces a vessel shows `shown(its millilitres)` and pours `kept` of that figure.
   The standard Glass, 250 ml, shows 8 fl oz and pours 237 ml; the Cup, 150 ml, shows 5 and pours 148; the Bottle, 500 ml,
   shows 17 and pours 503. What is stored for a vessel does not change, so millilitres show it as before.
   `DataManager.usualServing(in:unit:)`, the one definition every one-tap door logs, answers the Glass poured in the unit:
   the widgets, the control, Siri's *Log a Glass*, a reminder's button and the Live Activity's. The mirror sends the watch
   its vessels as poured.
3. **A total is `shown(its millilitres)`**, in every process: today's, a past day's, a week's average and best day, a
   month's. Beside the goal, a total never reads the goal's figure before the goal is reached: below the goal it reads at
   most one under the goal's figure, and what is left is the goal's figure less it, so never 0 before the goal. This
   matters only where the goal or the servings are kept in millilitres: 2,000 ml shows 68 fl oz, and a day of
   1,997–1,999 ml would otherwise read 68 of 68.
4. **A serving that is not whole ounces** — logged in millilitres before the switch, or by a Shortcut's millilitres — is
   drawn *≈ 8 fl oz* and spoken *about 8 fluid ounces* (E5). Whole-ounce servings carry no mark, so the sign appears only on
   the servings that cannot add up exactly. A row's vessel name, inferred from its amount, matches on the figure shown, so a
   Glass poured in either unit is named.
5. **No litres in ounces.** The month's total, drawn in litres in millilitres, is grouped fluid ounces in ounces. No pints,
   quarts or gallons (D8, E6).

### 3.4 What the user sets in ounces: the menus

| Where | Millilitres | Fluid ounces |
|---|---|---|
| The goal, in Settings and the welcome | 1,000–4,000 by 100 | 36–132 by 4 (E11) |
| A serving, in the sheet | 50–1,000 by 50, widened by `sliderBounds` | 2–33 by 1, widened alike |
| A vessel, in Settings, the welcome and the editor | 50–2,000 by 50; a new one starts at 500 | 2–67 by 1; a new one starts at 17 |
| The calculator | its millilitres rounded once to the nearest 100 | the same millilitres rounded once to the nearest 4 fl oz |

Each ounce menu is the whole steps whose millilitres, kept, lie inside its millilitre menu, so switching back never shows
a value outside it: the goal's keeps 1,065–3,904 ml, a serving's 60–976 and a vessel's 60–1,982. 4 fl oz is half a cup,
so 64, 68 (the standard 2,000 ml), 80, 96 and 128 (a gallon) all lie on the goal's menu. The calculator's figures in ounces: 70 kg and *Moderate* make 84 fl oz, and with hot weather 100. A slider seeded from
millilitres starts at `shown(…)`, writes `kept(…)`, and writes only when moved. Its value speaks in the unit it shows.

### 3.5 Every surface

- **Home:** the figure against the goal, *to go*, the pace line's *behind*, *Undo*'s *Added*, the three vessels' captions and
  labels, and VoiceOver's sentence.
- **History:** the heading; the rows, with *≈* where 3.3.4 says; the serving sheet's readout, slider and vessel shortcuts,
  which pour as poured; the week card's average, best day and days; the month card's days and its opened day; the month's
  figures — the total, the average and the change; the patterns' *a day*; the insights; the recap.
- **Settings:** the goal card; the vessels' card, library and editor; the caffeine sheet's Glass line; *Units*.
- **The welcome:** the goal, the calculator's suggestion and the vessels.
- **The insights:** `InsightCopy` writes its findings and suggestions in the unit. `InsightWriter.accepts` counts both
  units' words among the stated words — *oz* and *ounces* since set A, and *ml* and *millilitres* since 1.7's review (§6),
  before which this line claimed the first alone was enough — so a note keeps the facts' unit either way.
- **The recap's image:** in the unit.
- **The widgets:** `WaterSnapshot.unit`. The small and medium widgets' figure, goal and pour button; the week widget's spoken
  average and best day; the Lock Screen widget's three shapes.
- **The Live Activity:** `ContentState.unitCode`, optional, so an activity started before 1.7 still decodes.
- **The watch:** `WristMirror.unitCode`, optional, carrying the phone's resolved unit; an older watch app ignores it. The
  screen's line, its pour buttons' amounts and labels, and the three faces. Before its first mirror the watch follows its own
  region.
- **Siri:** *Today's Water* answers in the unit.
- **Unchanged:** the store (whole millilitres, no migration); Apple Health (millilitres); the export (`amount_ml`, its note in
  millilitres); Shortcuts' *Log Water* amount (millilitres, its parameter's documented unit); the reminders, Siri's *Log a
  Glass* reply and the control, which carry no figure; caffeine's milligrams, and its strengths per 100 ml (E7).

### 3.6 Words

- **Every key that draws or speaks a volume gets a fluid-ounce twin** in every catalogue that holds it: about 46 in the app's,
  6 in the widget's, and 4 and 2 in the watch's two. `VolumeUnit` chooses between them in one place. The twins' plural forms
  follow the millilitre keys': *one* and *other* in English and Spanish; *one*, *few*, *many* and *other* in Russian; one
  form in Uzbek. New keys: *Units*, *Millilitres*, *Fluid ounces*, *fl oz*, the four *about* forms and *Other*.
- **Drawn:** *fl oz* in English, Spanish and Uzbek; *жидк. унц.* in Russian. **Spoken:** *fluid ounce(s)*; *жидкая унция*,
  *жидкие унции*, *жидких унций*; *suyuq unsiya*; *onza(s) líquida(s)*. These are Apple's own forms, read from Foundation on
  this Mac on 2026-12-14, with Russian's *ам.* ("American") left off (E8).
- **The translations are mine**, for the owner to read, as 1.6's six were.
- **The watch's two catalogues carry Xcode's re-save from before this session:** its spacing, plus three empty keys it
  extracted, `+%lld`, `1,450 ml` and `Today`. Parsing them on 2026-12-15 showed no other content change. Ounces must edit
  both files (E9).

### 3.7 Tests, red first

- **`VolumeUnitTests`**, not `@MainActor`, a compile-time canary:
  - the constant;
  - `shown` and `kept` at worked figures: 250 → 8, 2,000 → 68, 8 → 237, 68 → 2,012;
  - `shown(kept(n)) = n` for every n up to the daily cap;
  - a day of whole-ounce servings adds up (a sweep);
  - a goal set in ounces is reached exactly when its ounces are (a sweep);
  - the goal clamp and what is left;
  - whether a serving is whole ounces;
  - the resolver: absent under each measurement system, each code, an unknown code;
  - saturation.
- **`DataManager`:**
  - the setter writes the key, rings the doorbell, publishes to the wrist and reschedules nothing;
  - `usualServing` returns the Glass poured in the unit;
  - the key joins `Key.all` and the writers' roster (`everyKeyTheProductWritesIsOnTheRoster`);
  - a snapshot reads it and writes nothing (`readingLeavesTheStoreUntouched`, `readingAnEmptySuiteDoesNotCreateKeys`).
- **The mirror and the Live Activity's content** both decode without the new field, and a change of unit is news to the
  watch.
- **The keys:** every twin resolves in every bundle that holds its millilitre key, with its plural forms, and its figures
  group.
- **Each surface's helper in ounces, at worked figures:** Home's lines; History's heading and rows, *≈* included; the week and
  the month; the insights' sentences; the recap; the widgets' lines; the watch's line and faces; Siri's answer.
- **The menus' ends and steps,** and the calculator in ounces: 84 fl oz, and 100 with hot weather.
- **UI**, in a new `UnitsUITests`:
  - Settings' *Units* is two buttons, each one element, the chosen one selected.
  - A fresh start in ounces draws Home, a pour, *Undo*, History's row and the sheet in fluid ounces. The test launches with
    `-WaterBuddyUnit floz`, a DEBUG argument that acts only beside `-WaterBuddyFreshStart`.

### 3.8 Proved by hand

On the simulator, in ounces and back:
- Home;
- History, including a day logged before the switch, which shows *≈*;
- the sheets, Settings, the welcome and the recap's image;
- every widget, in the tinted and clear modes, and the Lock Screen;
- the Live Activity;
- the watch and its three faces.

Every screenshot is looked at. Siri's answer, and an iPhone set to the US region, are the owner's to check from the
TestFlight build.

### 3.9 The privacy policy

`PRIVACY.md` and its page name the unit setting and *Other*'s word in the export, dated, before 1.7 goes on sale. Nothing new
leaves the device: the unit goes to the user's own Watch in the mirror, as the language and the theme already do.

## 4. Rule wording

1.7's rule changes are typed unstaged into:
- the rule files `00-workspace`, `10-architecture`, `15-project`, `20-state`, `25-shared-storage`, `40-widget`,
  `43-concurrency`, `50-views`, `60-design-system`, `65-accessibility`, `70-privacy` and `85-testing`;
- `CLAUDE.md`;
- `docs/ROADMAP.md` §8, which lists them.

They are approved with this spec, before any of 1.7's code.

## 5. Decisions — recommended option taken

- **E1. The one version is 1.7 (12).** *Instead:* 1.6 (12).
- **E2. *Other* first, then ounces.** *Instead:* ounces first.
- **E3. *Other*'s names are *Другое*, *Boshqa* and *Otra*.** *Instead:* *Otro* in Spanish.
- **E4. A vessel pours whole ounces in ounces,** its stored millilitres untouched. *Instead:* pour the stored millilitres
  and show their nearest ounce; then eight Glasses read 8 each against a day of 68.
- **E5. *≈* on servings that are not whole ounces.** *Instead:* share each day's rounding among its rows so they add up;
  then identical servings read 8 and 9 on the same day.
- **E6. No pints, quarts or gallons, even for a month (D8).** *Instead:* gallons for the month's total.
- **E7. Caffeine strengths stay per 100 ml in both units.** The sheet's Glass line, drawn in the unit, gives the figure a
  US label does: 95 mg in an 8 fl oz Glass of coffee. *Instead:* strengths per 8 fl oz.
- **E8. Drawn: *fl oz* in English, Spanish and Uzbek, *жидк. унц.* in Russian; spoken in Apple's forms.** *Instead:* *fl oz*
  in Russian too.
- **E9. Write the watch's two catalogues from the last commit plus 1.7's keys,** dropping Xcode's re-save and its three empty
  keys; Xcode may add them again the next time it builds the watch. *Instead:* keep them and commit them with 1.7.
- **E10. *Units* sits in the Language card.** *Instead:* in the goal card.
- **E11. The goal's step in ounces is 4 fl oz.** *Instead:* 1 or 2.
- **E12. The store's screenshots stay in millilitres.** *Instead:* take a US set in ounces.

## 6. How it was built (2026-12-15)

Approved with its rule wording on the owner's "Ok", and built on `release/1.7` in the order of E2, each step red before its
code and green after. What the spec did not settle, settled while building:
- **The watch's line is `volumeLine`.** `WristPlan.Face.millilitreLine(in:locale:)` draws the unit now, so it was renamed with
  its callers on the screen and the faces.
- **The Language card holds *Units* (E10).** Its *Language* row stopped being a card-wide button and became a button of its own
  row, so the card could hold the switch under it: two buttons, drawn as the welcome's kilograms-and-pounds switch is.
- **Six keys the twin scan missed.** The scan read keys written at their call sites; Home's *Added %1$@ ml* and the insights'
  five *Another %1$@ ml …* suggestions are chosen at runtime. Their twins were added, and `FluidOunceStringTests` checks from the
  catalogue's side: every millilitre key has its twin in every bundle and language (`tasks/lessons.md`).
- **Two UI tests were not seen red.** `UnitsUITests`' Settings and *about* tests were written after their screens and passed at
  once; the third, Home in fluid ounces, failed first (`tasks/lessons.md`).
- **The support page** gained two answers the spec did not name, *Other* and fluid ounces, beside §3.9's policy: the unit's own
  row, the unit in the Watch's copy, and the export's six words, dated 15 December 2026.
- **E9 applied.** Both watch catalogues were written from the last commit plus 1.7's keys; the three empty keys of Xcode's
  re-save were confirmed unused first.
- **An independent review before staging** read the change for correctness and found four faults, each fixed test-first,
  red then green:
  - the Live Activity's content, built by the app's `LiveWater`, carried neither the unit nor the Glass as poured, so the
    activity drew millilitres in fluid ounces and its button spoke 250 ml while logging 237; `today` now carries both, and
    a change of unit moves it;
  - the welcome offered *Use 68 fl oz* beside a goal that read 68 fl oz, because it compared the millilitres kept (2,000
    against 2,012); it compares the figures drawn (`WelcomeView.showsAsTheSuggestion`);
  - `GoalSuggestion` rounded onto the ounce menu's step in arithmetic of its own, against rule `10-architecture`; the one
    rounding is `VolumeUnit.shown(_:toTheNearest:)` now, and the suggestions are unchanged;
  - the insight check knew the ounce's words and not the millilitre's, so §3.5's claim held one way only.
  It found two more, left as known issues: the ounce menus stop short of the millilitre menus' ends (#249), and the
  widget gallery and placeholders draw millilitres (#250).
- **The walk**, on *WaterBuddy Gate 27* (iOS 27.0), from the build after the review's fixes. *Units* set to *Fluid ounces*
  in Settings, then:
  - Home read *140 of 68 fl oz*, the vessels 5, 8 and 17 fl oz; the Glass poured *Added 8 fl oz*, 237 ml, and the Cup 148;
  - History's week read in ounces, a 237 ml serving *8 fl oz* and a 250 ml one *≈ 8 fl oz*; the serving sheet offered *Other*
    on balanced lines, its figure and shortcuts in ounces; Settings' goal read 68 on 36–132;
  - the Live Activity on the Lock Screen and in the Island followed each pour in ounces, *153 fl oz of 68 fl oz* — the
    review's first fault, seen fixed;
  - the medium widget, placed, read *153 fl oz of 68 fl oz* and *+8 fl oz*, and *4,535 ml* once the unit went back;
  - the welcome, on a fresh start in ounces: the goal 68 on 36–132, the calculator's *Use 84 fl oz* becoming *Your goal is
    84 fl oz*, and 66 kg, Light reading as the default 68 with no *Use* row — the second fault, seen fixed.
  The gallery's preview drew its sample in millilitres (#250). Not walked (#251): the Watch and its faces — the simulator
  panel's access to the watch went unanswered, so it was not walked; its unit tests ran there afterwards, on the owner's
  "Yes, run them", 83 passing — a US region with no unit chosen,
  the other widgets and the control, VoiceOver, and iOS 18.6 and 26.5.
- **After the commit** (2026-12-15, `a284e44` pushed, on the owner's "Commit and push, then go next"): the review's two
  open issues, taking the option recommended for each, for the owner's review. **#249, leave it:** widening an ounce
  menu past its millilitre menu's end moves the same edge to the other unit. **#250, the region:** the gallery's and the
  placeholder's sample draws in the unit the device's region measures in, as it draws in the device's language —
  `WaterSnapshot.sample(at:measurementSystem:)` and `WristPlan.Face.sample(measurementSystem:)` — reading nothing
  stored, so no rule changes; the face's test was seen red, then green. The walk went on from that build: the gallery
  in the gate phone's metric region read millilitres, as it should; in fluid ounces the small and week widgets were
  placed (they draw no volume), the medium read *294 fl oz of 68 fl oz* and *+8 fl oz*, and Control Center's control
  logged *8 fl oz*, 237 ml, with the app in the background. Setting the simulator's region to the United States was
  refused by the permission check, so a US region stays the owner's to see; the Lock Screen's customization did not
  open on the simulator; the recap's renderer is handed the unit in code, not yet seen (#251).
- **On iOS 18.6** (2026-12-15, later, on the owner's "go next"): its simulator, with no region set, measures in US
  units, so eight unit tests that took the device's measurement system failed — figures in fluid ounces where they
  expected millilitres. They now pin metric, and 1335 pass there and on 27.0. The UI suite waits on that simulator's
  region (#252).
- **Submitted** (2026-12-15, on the owner's "If all features are done push to main and submit it for review"): the UI
  suite ran on 18.6 in the UK region first (#252, retired). 1.7 (12) was archived from `39144fa` and read, `main` moved
  to it, the policy and support page published, build 12 uploaded once the owner had signed in to Xcode again, and the
  version submitted at about 15:17, release manual. The screenshots stayed in millilitres (E12): only shot 6 changed,
  1.6's. Later the same day, on the owner's "Release automatically", it was set to release itself on approval, all users
  at once; the device checks (D5) count only if they come before it.
