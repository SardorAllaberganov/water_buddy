---
description: Views own presentation state and nothing else
globs: ["WaterBuddy/*View.swift", "WaterBuddy/WaterBuddyApp.swift", "WaterBuddy/Celebration.swift", "WaterBuddyWatch/*View.swift", "WaterBuddyWatch/WaterBuddyWatchApp.swift"]
---

# Views

A view reads the model and calls it. It does not compute what the model publishes, and it does not
persist anything.

## Getting the model
- `@Environment(DataManager.self) private var manager`. Never construct one, and never read
  `DataManager.shared` from a body — the app resolves the singleton once in `WaterBuddyApp.init()`
  and injects it with `.environment(manager)`
- The only state a view owns in `@State` is presentation state: which tab is showing, which row is
  being edited, a haptic counter, the value under a finger
- A `WaterLog` may sit in `@State` only as a **sheet's selection** (`@State private var editing:
  WaterLog?`), never as the source of a list
- No `@Query` and no `ModelContext` in a view — read `manager.todaysLogs`, or `manager.historyLogs`
  for a past day
- A view never writes `UserDefaults`. Every mutation goes through a `DataManager` method, or a
  `Binding` whose setter calls one
- Premium's state comes from `@Environment(PremiumStore.self)`. A view never imports `StoreKit` and
  never holds a `Product`; it is handed `PremiumAccess.Plan`s
- Apple Health's switch reads `@Environment(HealthMirror.self)`: its binding calls `enable()` on and
  `disable()` off — one call each — and Settings draws the card only where `isAvailable`
- The Live Activity's switch reads `@Environment(LiveWater.self)` the same way — `enable()` on, `disable()` off —
  and Settings draws its card for everyone
- The theme reaches a view as `@Environment(\.aurora)`, the palette of the `\.theme` its root injected
  beside `\.strings` and `\.locale`. A view never names a palette — `Aurora.classic` only for water —
  and never switches on a theme (rule `60-design-system`)
- The unit reaches a view as `@Environment(\.volumeUnit)`, injected at every root beside `\.strings` and
  `\.locale` — the manager's on the phone, the snapshot's in a widget, the mirror's on the watch. A view draws a volume
  through `VolumeUnit` and the unit's own key, and never converts one itself (spec `2026-12-15-release-1-7-design.md`
  §3.5)

## Arithmetic belongs to the model
- A `body` must not recompute a figure the model already publishes. Take the total and the goal off
  `manager`; do not sum the rows on screen
- Draw fill levels from `manager.progress` (clamped `0...1`) and celebrate overachievement from
  `manager.progressUnclamped`. Never divide `currentWater` by `dailyGoal` in a view
- A button that mutates makes exactly **one** call into `DataManager` and repeats none of its work —
  no clamping, no recompute, no `WidgetCenter` reload from the view
- A figure both front doors show belongs on `DataManager` or `WaterSnapshot`. The whole-percent
  readout is currently computed in both `HomeView.percentage` and `WaterSnapshot.percentage`; a
  third copy is a bug waiting to round differently
- A `Slider`'s `Binding<Double>` bridge must `rounded()`, never truncate — the `step` snaps the
  value, and `rounded()` is what stops floating-point dust from reaching the store
- In fluid ounces a `Slider` runs over whole ounces on its menu's ounce twin, and writes the ounces kept as
  millilitres only when moved: a value seeded from millilitres starts at its shown ounces and is never rewritten by
  being shown
- Volumes stay `Int`. `Double` appears only as a drawing fraction
- A sentence built from a key with an argument goes through one of two helpers, with the injected
  `\.locale`: `strings.figure(_:_:locale:)` for a `%n$@` key fed volumes it formats itself, and
  `strings.localized(_:_:locale:)` for everything else. Never `String(format:)` over a resolved
  key: without a locale Foundation does not take a counted noun's form from the app's language,
  and groups nothing. A figure is grouped wherever it appears — drawn or spoken

## Composition
- Decompose a `body` into a `private var` per section and a `private func` per repeated item.
  Factor a fragment into its own property the moment it is built twice
- Mark a computed subview `@ViewBuilder` only when it actually branches; a straight-line subview is
  a plain `private var … : some View`
- A helper view stays a `private struct` in the file that uses it, and earns its own file only when
  a second screen wants it
- The **menu** a screen offers is a `static let` on that view — `HistoryView.servingRange`/
  `servingStep`, `WelcomeView.goalRange`/`goalStep`, and since set C the vessels' 50–2,000 ml by 50 on
  the view that edits them — never on `DataManager`. A second screen
  asking the same question reads the first screen's declaration
- Since 1.7 each menu has its fluid-ounce twin on the same view: the whole steps whose millilitres, kept, lie inside
  it — the goal 36–132 fl oz by 4, a serving 2–33 by 1, a vessel 2–67 by 1 — so a value set in ounces never falls
  outside the millilitre menu (spec `2026-12-15-release-1-7-design.md` §3.4)
- A menu is what a screen *offers*; a **preference is what the user chose**, and rule `20-state`
  makes `DataManager` the only thing allowed to persist one. `dailyGoal` is the precedent: its range
  still lives on `WelcomeView` while its value lives on the model. The quick-add vessels are the
  same split — `vesselSlots` owns the names, glyphs and order, `DataManager.servings` owns the three
  amounts, and `HomeView.servings(amounts:)` is the pure function that joins them.
  **`vesselSlots` no longer lives on `HomeView`.** It moved to file scope in `WaterSurface.swift` as
  a `nonisolated let` — the "menu belongs to the screen that offers it" default from the previous
  paragraph holds only while exactly one screen asks the question, and the watch's `WristView`
  became a second, **non-view** consumer that needs the identical three names, glyphs and order
  without depending on `HomeView`'s own type. Reaching into another view's file-private state to
  share a menu is worse than promoting the menu once it has two askers; `WaterSurface.swift` is the
  file both `HomeView` and `WristView` already need for the vessel geometry itself, so the menu
  followed it rather than becoming a new shared file of its own (rule `15-project`'s seventh-file
  cost)
- **Since set C, Home's three are the library's.** `vesselSlots` names the standard three and
  `VesselGlyph` the seven icons a vessel may wear, both in `WaterSurface.swift`;
  `HomeView.servings(library:)` joins `DataManager.vessels.home` to their presentation. A vessel on
  screen is **identified by its slot**, never by its name — Home's buttons, their drop and their bounce,
  and the watch's row — because names may repeat (spec `2026-11-22-set-c-design.md` D17)
- A `static` that projects model state takes the state **as a parameter**. Reaching a `@MainActor`
  property from a `nonisolated` static needs `MainActor.assumeIsolated`, which traps when the
  assumption is wrong — a `precondition` in all but name, and rule `75-diagnostics` records that this
  codebase has none
- Any such static a non-`@MainActor` test reads must be `nonisolated` (rule `43-concurrency`)
- Home scrolls, and its column is a `Layout` — `HomeColumn` — not a stack: every part at its own
  height, the vessel given what is left between `HomeView.vesselRange(scaled:)`'s floor and ceiling.
  A stack inside a scroll view is never offered less than its ideal height, so it cannot shrink a
  child; and where it is short of room it squeezes a line of text that carries a
  `minimumScaleFactor` before a view with layout priority
- On Home the Glass is ranked above Cup and Bottle: it is the screen's primary surface, because
  slot `DataManager.usualSlot` is what every one-tap door logs
- Home's pace line is the status's middle line, between the figure and the quiet line, for Premium
  alone — never inside the quiet line, which *Undo* replaces for eight seconds
- Home's caffeine line sits under the pace line, and History's under its heading, for Premium on a day with caffeine.
  Both read the manager's `caffeineToday` or `caffeine(onDay:)`, and a row's milligrams `manager.caffeine`'s
  arithmetic — never a sum in a `body` (spec `2026-11-28-caffeine-design.md` §7)
- History is one `List`, and everything on the screen is a row of it: the header, the week card,
  the strip and the servings — in Month mode the header, the switch, the month card, an opened day,
  the figures and the patterns — each with the list's own surfaces cleared. Nothing is fixed above
  it, so the `+` scrolls away with the header. The list stops one point short of the top safe
  area (`.padding(.top, 1)`), so its rows are clipped under the status bar and never drawn across it
- What History decides is a `static` on `HistoryView` that takes its state as parameters —
  `stripBars(for:vessels:)` and `vessel(forAmount:amounts:)`, both `nonisolated`, and
  `sliderBounds(forAmount:vessels:)`. Where an instant falls in a day is the model's answer:
  `dayFraction(of:)` and `hours(_:onDayOf:)`
- A view holds a serving's **id** when it must name one outside a sheet — `UndoOffer` — never the
  `WaterLog`
- Home's drink is presentation state: `DrinkChoice` in `@State`, water when the app opens and again when it goes
  to the background or Home's page is left — where the *Undo* offer ends — never stored. Home's row and the
  serving sheet's drinks are one view, `DrinkPicker`: one row on Home, which fits the narrowest iPhone at the
  default text size in every language (`theFiveDrinksFitHomeOnTheNarrowestPhoneInEveryLanguage`), and balanced
  lines inside the sheet's card. The sheet edits a serving's drink with its amount and time, in one call (spec
  `2026-11-27-other-drinks-design.md` R3, D4, §6)
- Since 1.7 the sheet offers six drinks and Home five, `Drink.home`: *Other*, the sixth, is the sheet's alone,
  because six capsules do not fit the narrowest iPhone's row at the default text size in any language (spec
  `2026-12-15-release-1-7-design.md` §2)
- A `ViewThatFits` is offered its row's whole width (`.frame(maxWidth: .infinity)`) and chooses
  among whole controls, never among labels inside one `Button`; a one-line candidate carries
  `.fixedSize()`. Without them Home's *Undo* was sized as one form and drew another, and drew
  *Undo* as *U…*

## Navigation
- Navigation is a `ZStack` switching on `@State private var tab: AppTab`, with the custom
  `GlassTabBar` mounted through `.safeAreaInset(edge: .bottom, spacing: 0)`. Do not introduce
  `TabView`, `NavigationStack` or `NavigationLink` — there are none in the project
- Every destination has exactly one route to it. No header button, gear or shortcut that duplicates
  a tab
- A widget's link from outside the app is an entrance, not a second route: `RootTabView` answers
  `WidgetLink.history` in `.onOpenURL`, through `AppTab(link:)`, by turning to History as its tab
  would. Before setup the link is ignored
- History's *Week · Month · Insights* switch is a control inside the screen, not a route. It is drawn
  where `HistoryView.offersMonth(status:offered:)` says, and Month mode's servings are read-only —
  adding and correcting stay Week mode's, for every user. Where its three labels overflow the row, it
  scrolls; a label is never cut. Insights asks for its week through `showInsights(_:)` as Month asks
  for its month, and lets go of it on the same three occasions
- Present a sheet with `.sheet(item:)` bound to an optional `@State`, handing the thing being edited
  to the sheet as an `init` parameter — not a `Bool` plus a separately-stored selection
- The paywall is presented with `.sheet(item:)` bound to an optional `PaywallView.Entry` — where it
  was opened from, `.settings` or `.history` — never a `Bool`
- The recap is presented with `.sheet(item:)` bound to an optional `MonthHistory`, read once by the
  row's tap through `manager.recap(of:)` and handed to `RecapSheet` through `init`. The row is drawn in
  Month mode where `MonthHistory.recap` says: on a finished month's page, and on the new month's for its
  first `MonthHistory.recapDays` days — a second way in to one sheet, argued: the turn of the month is
  when the recap is news, and the finished month's own page is where it lives. A lapse clears the
  selection, so the sheet closes
- The schedule is presented with `.sheet(item:)` bound to an optional `ReminderPlan.Schedule`, from
  Settings' *Schedule* row, for everyone: its first hour, last hour and interval are free since 1.6 (spec
  `2026-12-14-after-the-competitor-report-design.md` §5.1). Its quiet days are Premium's, drawn where
  `PremiumAccess.gate(status:offered:)` says — open, locked or absent — as *Only when behind* is; a tap on a
  locked day opens the paywall over the sheet. A locked user whose schedule keeps quiet days is offered
  *Remind me every day*, which clears them and keeps the hours. Each change is written through
  `manager.reminderSchedule` as it is made; the sheet has no *Save*. *Only when behind* is drawn where the
  gate says, as History's switch is
- The language sheet is presented with `.sheet(item:)` bound to an optional `AppLanguage` — the language it opened
  on — from Settings' *Language* row, for everyone. It opens at half height and can go to full, the one sheet below
  full height, so a language added later costs Settings nothing; a tap on a language chooses it and closes the sheet
  (spec `2026-11-26-spanish-and-language-selector-design.md` §4)
- The caffeine sheet is presented with `.sheet(item:)` bound to an optional `Caffeine`, from Settings' *Caffeine*
  card, for Premium alone — the card opens the paywall for anyone else. Each change is written through the manager as
  it is made; the sheet has no *Save*. Its menus — the limits, the strengths' steps, the cut-off's hours — are
  `Caffeine`'s, as `ReminderPlan.Schedule`'s are, because validating the stored values needs them. A lapse clears the
  selection, so the sheet closes, and a locked card with the cut-off on offers *Turn off the cut-off*
  (spec `2026-11-28-caffeine-design.md` §6)
- The export sheet is presented with `.sheet(item:)` bound to an optional `ServingsExport`, read once by the card's
  tap and handed to `ExportSheet` through `init`, for Premium alone — the card opens the paywall for anyone else.
  With no servings, or a failed read, the sheet does not open and the card says so. A lapse clears the selection, so
  the sheet closes
- The vessel library is presented with `.sheet(item:)` from Settings' *Your vessels* row, for Premium
  alone — the row opens the paywall for anyone else — and a vessel's editor with a second
  `.sheet(item:)` from the library, handed the vessel, or a new one, through `init`. Changes save as
  they are made; a new vessel is added by its editor's *Add to your vessels*. A lapse clears both
  selections, so both sheets close
- The Appearance card sets the theme and the icon in place: a swatch's tap is one call,
  `manager.theme = …`, and an icon's tap goes through `AppIconSwitcher`, never `UIApplication` from a
  view. Aurora and the standard icon are free for everyone; the others open the paywall where locked
- Settings' *Units* sets the unit in place, in the Language card under *Language*: a segment's tap is one call,
  `manager.volumeUnit = …`, drawn as the welcome's kilograms-and-pounds switch is. Free for everyone
- `.safeAreaInset` reserves the bar's height for **scrolling**, not for the resting layout. A screen
  whose last card sits under the bar needs its own bottom padding
- Declare `.preferredColorScheme(.dark)` once per hosting controller — on `RootTabView` for the
  three tabs, and separately on a sheet or the pre-setup root. Never substitute
  `.environment(\.colorScheme, .dark)` in the app (that spelling is the widget's, rule `40-widget`) —
  except in `RecapCard.Rendered`, which an `ImageRenderer` draws with no hosting controller for
  `.preferredColorScheme` to reach
- A tab that draws model data calls `.onAppear { manager.refresh() }`. `HomeView`, `HistoryView`
  and `SettingsView` all do

## Bindings and controls
- When a view mirrors a model value into `@State` for a slider or field, seed it through `init`
  (`_goal = State(initialValue: currentGoal)`) — never in `.task` or `.onAppear` — and take a
  re-read value from `.onChange(of:)` on the model's property while no drag is in flight. A
  `@State` ignores every later `init` value, so without it a refresh leaves the old figure drawn
- A continuous control that writes to the model commits on both `onEditingChanged` and
  `onChange(of:)` guarded by an `isDragging` flag: one gesture, one write
- A tap target is at least 44pt via `minHeight` (never a fixed `height`), and the whole slot is the
  target via `.frame(maxWidth: .infinity)` + `.contentShape(Rectangle())`
- A haptic is driven by a monotonically-bumped `@State` counter, so a background write or a rollover
  cannot fire one

## Animation
- Animate with `.animation(_:value:)` scoped to the value that changed. A bare `withAnimation` is
  banned — there is not one call site in the project. One scroll runs inside
  `withTransaction(\.animation, …)`: the welcome bringing its opened calculator into view
  (`WelcomeView`, the stage 5 plan's decision P5), because a scroll position is not view state an
  `.animation(_:value:)` can scope. It wraps `scrollTo` alone, never a state change
- Animate a list on row identity (`manager.todaysLogs.map(\.id)`), never on an amount
- A state-carrying modifier stays present in both branches with a `.clear` value rather than being
  inserted and removed, so SwiftUI animates a colour instead of a layer
- A celebration is anchored to the thing that filled, not to the screen
- A theme's change is animated once, at the root, `.animation(.smooth(duration: 0.4), value:)` on the
  theme — never view by view

## Text and strings
- Resolve every user-visible string through `@Environment(\.strings) private var strings`, injected
  once at the root from `manager.language` — on the watch, `WristModel.language` — together with
  `\.locale`. Never `Bundle.main`, and never resolve a string into a `static let`
- Where a SwiftUI convenience initializer cannot carry a bundle, use the closure form
  (`Label { Text("Delete", bundle: strings) } icon: { … }`)
- Timestamps render through the phone's own 12/24-hour setting
  (`Text(log.timestamp, format: .dateTime.hour().minute())`), never a fixed pattern
- One string serves both the visible label and the accessibility label — never two strings for one
  idea

## Previews
- Every `#Preview` that builds a `DataManager` passes **both** a throwaway `UserDefaults(suiteName:)`
  cleared with `removePersistentDomain` **and** `modelContainer:` holding an in-memory
  `ModelConfiguration`, plus `reloadWidgets: {}`. Letting `modelContainer:` default writes real rows
  into the owner's own data on every canvas rebuild
- A preview whose screen can write water or change the goal must also inject
  `rescheduleReminders: { _ in }`, or it reconciles against a real notification centre (rule
  `80-notifications`). All five places that build one for a preview pass it — `HomeView`,
  `HistoryView` (one factory for its two previews), `SettingsView`, `RootTabView` and `WelcomeView`
- Pin preview data to `Calendar.waterBuddyDay.startOfDay(for: .now)`, never an offset from `now`, so
  the sample does not fall out of "today"
