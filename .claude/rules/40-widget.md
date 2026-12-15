---
description: The widget — a read-only draw path over the cache, and glass that survives templating
globs: ["WaterBuddyWidget/**/*.swift", "WaterBuddy/WaterSurface.swift", "WaterBuddy/LiquidGlassModifier.swift", "WaterBuddyWatch/**/*.swift", "WaterBuddyWatchWidget/**/*.swift"]
---

# Widget

The widget is the second front door. Its provider **draws**; it does not manage state.

## Target membership

`WaterBuddyWidgetExtension`'s exception set (`project.pbxproj`, six files:
`DataManager.swift`, `LiquidGlassModifier.swift`, `NotificationManager.swift`, `ReminderPlan.swift`,
`WaterLog.swift`, `WaterSurface.swift`) is a **separate contract** from `WaterBuddyWatch`'s own
(`3B60BAE6703F44AE6C46153F`, Task 9 of the watchOS plan). The `target` field on a
`PBXFileSystemSynchronizedBuildFileExceptionSet` is scalar, so one set can never serve two targets —
each of the four native targets under `WaterBuddy.xcodeproj` that reaches into `WaterBuddy/` (the
widget, the watch app, and the watch widget; the phone app owns the folder outright) has to name its
own membership. The watch's exception set is currently **six** files, not five —
`DataManager.swift`, `LiquidGlassModifier.swift`, `ReminderPlan.swift`, `WaterLog.swift`,
`WaterSurface.swift`, **and `WristPlan.swift`**, added because `WristModel` buckets pours through it
— and it deliberately omits `NotificationManager.swift`: `role.mayFileReminders` is `false` on both
watch roles, so shipping the notification surface to a process that can never file one is pointless
(rule `80-notifications`). The watch's own files (`WristModel.swift`, `WristView.swift`,
`WristAurora.swift`, `WristVessel.swift`, `WaterBuddyWatchApp.swift`) are invisible to the widget
extension and vice versa — reaching one from the other is a target-membership error, not an import
one, and the app scheme's green test run cannot show it (rule `15-project`).

`WaterBuddyWatchWidget` has a third, independently-minimal exception set: **six** files —
`DataManager.swift`, `LiquidGlassModifier.swift`, `ReminderPlan.swift`, `WaterLog.swift`,
`WaterSurface.swift`, **and `WristPlan.swift`** — omitting only `NotificationManager.swift` (same
reason as the watch app). It was five until 2026-09-01, when the complication stopped reading the
mirror alone: spec §16 made `WristView` usable before its first sync, drawing pending outbox pours
against `DataManager.defaultDailyGoal`, and a complication that still read only `Key.wristMirror`
would have sat at 0% while the app beside it showed real water. Counting the outbox means bucketing
it by day, which is `WristPlan`'s job — so the widget now *does* bucket pours, and the sentence that
said it never would is retired rather than reworded. `LiquidGlassModifier.swift` is still required
only **transitively**: nothing in the watch widget calls `.liquidGlass(...)` directly, but
`WaterSurface.swift`'s own `#Preview` does, and a `#Preview` still has to compile into whatever
target the file joins.

## The read path
- Every member of `HydrationProvider` stays `nonisolated` and reads only through
  `DataManager.snapshot(...)` and `DataManager.nextDayBoundary(...)`. Never `DataManager.shared`,
  and never by constructing a `DataManager`
- A timeline provider carries no isolation and a `ModelContext` is not `Sendable`, so reading the
  cache is what keeps the read path synchronous (rule `43-concurrency`)
- Constructing a `DataManager` would materialise the goal, seed the cached total, stamp the day,
  recompute today and ring the widget doorbell — writes from a process whose job is to draw. Several
  of those are guarded by `DataManager.role` (`.ownsSharedStorage`, `.mayHaveLegacyStandardDefaults`);
  `recomputeToday()` is not, which is exactly why the provider must never build one
- `WaterSnapshot` stays a `Sendable`, `Equatable` plain value with no isolation and no reference to
  `DataManager.shared`. Every field it exposes is derivable from the `UserDefaults` cache alone
- `WaterBuddyWidget/` must never gain an `import SwiftData`. The cache is the widget's only read
  surface for a total
- `snapshot(...)` applies the rollover to its returned value only and writes no key. Use `if let` on
  the marker, never `guard let … else { water = 0 }`
- `WaterSnapshot.percentage` stays `Int((progressUnclamped * 100).rounded())` — never "tidied" to
  `water * 100 / goal`, which rounds differently from the app
- `WaterSnapshot.serving` comes from `DataManager.usualServing(in:unit:)` — the Glass as poured in the
  snapshot's unit, the one definition the Siri shortcut also logs
- `WaterSnapshot.theme` — the stored theme — and `WaterSnapshot.servingGlyph` — Home's middle glyph,
  from the library or `vesselSlots` — are resolved in `snapshot(...)` from the cache and defaulted, so
  the memberwise callers build. Reading them writes nothing
- `WaterSnapshot.unit` — the stored unit, or the device's measurement system's while none is stored — is
  resolved in `snapshot(...)` the same way, the measurement system injected beside the clock. Every figure a
  widget draws or speaks is in it, through `VolumeUnit`
- Do not add a seventh file to the shared set. Anything both processes need goes into one of the
  existing six; `WaterSnapshot` and `AppLanguage` live in `DataManager.swift` for exactly this reason
- Any change here keeps `readingLeavesTheStoreUntouched` and `readingAnEmptySuiteDoesNotCreateKeys`
  green — a snapshot read may not create or alter a single key
- `WaterSnapshot.weekTotals` is the cached week, validated on the way out — a failed decode, the
  wrong count or a value outside `0...maximumDailyIntake` discards the whole map to `nil`, never
  repairs it — and `week(endingOn:calendar:)` is the one place the bars are computed. Both are
  `nonisolated`

## The timeline
- `getTimeline` always emits the second, midnight-dated entry with a zeroed total alongside the
  current one, with `policy: .after(midnight)` — not `.atEnd`, not a periodic interval. That is how
  the widget rolls over unattended
- The midnight comes from `DataManager.nextDayBoundary(after:calendar:)`, the same calendar
  `snapshot`'s ordinal compares against (rule `30-rollover`)
- `getSnapshot` returns `WaterSnapshot.sample` when `context.isPreview`, and reads the real store
  only otherwise
- `configurationDisplayName` and `description` are plain static string literals — never
  interpolated, never built from `DataManager.defaultServing` and never naming an amount at all.
  The gallery renders them before any entry exists — and since the vessels are editable, any figure
  written there would be wrong for every user who changed theirs
- Keep `.contentMarginsDisabled()` on the configuration and let `HydrationView.cardInset` supply the
  inset, so the aurora runs edge to edge

## The write door
- `AddWaterIntent` is the one place the extension writes, and it is legal because `perform()` is
  `@MainActor`: it goes through `DataManager.shared.addWater(amount:)`, which re-reads first
- The button logs **`entry.snapshot.serving`** — the user's middle quick-add vessel — through
  `OneTapPourIntent(amount:)` since 1.6, no longer `AddWaterIntent(amount:)` (*The one-tap pour*, below).
  It does **not** go through `init()`, and it does not compile a constant
  in: the vessels are editable, so the two front doors agree by reading one key rather than by
  spelling one literal. Take the amount from the snapshot rather than resolving it live here, so the
  figure drawn on the face and the amount the tap logs come from the same archive and cannot
  disagree within one render
- `init()` survives as the `AppIntent` requirement — the path Shortcuts constructs the action
  through before decoding a parameter over the top — and seeds `DataManager.defaultServing`, which
  is the right default for a caller that has expressed no preference
- Never treat the `@Parameter` literals (`default: 250`, `inclusiveRange: (1, 100_000)`) as the
  serving or the clamp — they exist because macro arguments must be compile-time constants, and
  Shortcuts can pass any amount in that range
- The parameter is millilitres in every unit: it is the action's documented unit in Shortcuts, and its summary
  says *ml* whichever unit the app shows
- `perform()` must **not** re-resolve the amount from the suite. It logs the decoded `@Parameter`,
  because overriding it would silently discard what a Shortcuts automation, a Back Tap or Siri
  passed in — which is the entire reason `inclusiveRange` exists
- `perform()` calls `WidgetCenter.shared.reloadAllTimelines()` explicitly and keeps
  `openAppWhenRun = false`
- It `await`s `NotificationManager.reconcile(...)` inline rather than relying on `DataManager`'s
  injected hook, and passes `DataManager.shared.language.bundle` for the strings — a reminder filed
  from here would otherwise be in the wrong language
- It removes only identifiers under `ReminderPlan.identifierPrefix`. An `.appex` has no notification
  identity of its own (rule `80-notifications`)
- `AddWaterIntent`'s statics are `let`, never `var` — a `static var` on a `Sendable` type is
  nonisolated global mutable state
- It is compiled into the **widget extension only**. A second copy in the app binary registers the
  same action twice in Shortcuts
- `DataManager.requestReminderReschedule` keeps its `guard role.mayFileReminders else { return }` —
  corrected from the `guard !isAppExtension else { return }` this line named until 2026-09-01
  (`docs/superpowers/specs/2026-08-31-waterbuddy-watchos-design.md` §9.2). `.watchApp` and
  `.watchExtension` both answer `mayFileReminders == false`, for the same reason the widget
  extension does: `ReminderPlan.Slot.identifier` is a pure function of day and hour, so a second
  notification centre filing the identical plan cannot dedupe against the first — a watch buzzing
  twice per slot, or 28 silent `add` failures into a discarded `ReconcileOutcome`

## The one-tap pour
- Since 1.6 (spec `2026-12-14-after-the-competitor-report-design.md` §5.4) the Home Screen widget's pour
  button, the Lock Screen rectangle's and the Control Center control run `OneTapPourIntent(amount:)` with
  the snapshot's serving — a `LiveActivityIntent`, which iOS performs in the app's process, as it performs
  the Live Activity's own button. The app's own manager writes the pour, so the Live Activity, the watch
  and an open Home follow at once (#246, #53, #74). `AddWaterIntent` stays the extension's write door, for
  Shortcuts, Back Tap and automations, whose pours keep today's limits
- It is declared twice under one name, as `LiveActivityGlassIntent` is. The app's copy runs and logs the
  decoded amount through `LogServingIntent`'s background path: the watch link first, then the pour, the
  Live Activity and the reminder queue, each waited for before it returns (rule `80-notifications`). The
  extension's copy is there for the buttons to name and never runs. The two keep one title, one
  `@Parameter`, `isDiscoverable = false`, `openAppWhenRun = false` and `.alwaysAllowed`
- Its `@Parameter` literals are `AddWaterIntent`'s, for the same reason, and `perform()` logs the decoded
  amount and never re-resolves it from the suite
- Not discoverable: no Shortcuts action, no Siri, no Spotlight. `AddWaterIntent` is the amount's action there
- It ships only once a device has shown a widget's press and the control's reaching the Live Activity and
  the watch with the app closed, and on a locked phone (*Proving it*); until then the buttons keep
  `AddWaterIntent`

## Glass and rendering
- **Never pass a `Material` as the `base` of a glass pane drawn in the widget** — use
  `LiquidGlass.Base.archived` (or another `.flat`). A widget snapshot is rendered out of process
  against a backdrop the extension cannot sample, so a `Material` resolves against nothing and the
  pane comes back muddy or invisible
- Treat `Base.archived(for:)`'s fills — one pair per theme — as derived constants. Do not retune them
  by eye; re-derive from the material recipe and the theme's luminance if a palette changes
- Anything tinted, scrimmed or gradient-filled branches on
  `@Environment(\.widgetRenderingMode) == .fullColor` and falls back to a shape that survives
  templating — a stroked rim, an opaque silhouette, a flat colour
- Keep `WaterReadabilityScrim` between the water and the percentage readout in every vessel, app and
  widget alike. It is a contrast floor, not a plate over the design
- In the widget, scale the scrim with the level (`intensity: min(1, level * 1.6)`) rather than laying
  it down at full strength as the app does
- The waves are driven by the fixed `MiniVessel.frozenPhase`. Never introduce `TimelineView(.animation)`
  or any clock-driven phase into the extension's view tree — a widget gets snapshots, not frames
- Set the dark appearance with `.environment(\.colorScheme, .dark)`, never
  `.preferredColorScheme(.dark)`, and inject `entry.snapshot.language.bundle` and `.locale` at the
  same root — and `entry.snapshot.theme` where the widget draws the aurora: the Home Screen and week
  widgets, never the Lock Screen widget
- `WidgetCardBackdrop` is applied with `.background` **after** `.widgetPane` so it lands beneath the
  glass, drawn scaled and blurred so it is out of register with the pane
- `@ScaledMetric` in the widget scales a real magnitude, never a unitless `1` — `UIFontMetrics`
  rounds to the nearest third of a point, which would quantise twelve Dynamic Type categories into
  three
- `MiniVessel.radius(fitting:besides:gap:)` stays the derived clearance formula, not a flat
  proportion
- Keep `.invalidatableContent()` on the figures an intent changes
- The small family reads `showsWidgetContainerBackground` once, in `HydrationView`, and hands its
  layout a flag, so a `#Preview` can draw the bare layout the environment cannot be set to

## The control
- The only control in a widget's view tree is `Button(intent:)` with `.buttonStyle(.plain)` and a
  label frame of at least `PourButton.minimumTarget` (44pt). Never rely on the system to pad the hit
  region
- Hide the medium family's `Text`s with `.accessibilityHidden(true)` **individually** — never on the
  enclosing `VStack`, which also holds the button (rule `65-accessibility`)

## The Lock Screen widget
- `LockScreenWidget` is a second widget in the same extension, in its own file: its own `kind`
  (`"WaterBuddyLockScreen"`), its own `StaticConfiguration`, and the three accessory families only.
  Never add an accessory family to `WaterBuddyWidget` — its configuration is glass over an aurora
  with the margins disabled, and every one of those applies to every family it lists
- It reads through the same `HydrationProvider` and `HydrationEntry` — never a second provider — so
  both widgets draw one snapshot, turn over at one midnight and reload together
- It keeps iOS's own margins: `.contentMarginsDisabled()` belongs to the Home Screen configuration.
  It still declares an empty `containerBackground(for: .widget)`, which the Lock Screen never draws
  — without one, iOS overlays a warning on the widget during development
- Its gallery strings are the Home Screen widget's two static literals
- Its percentage is `WaterSnapshot.percentage` formatted with `.percent` under the snapshot's
  locale — never a second rounding, and never a `%` key
- Every figure carries `.privacySensitive()`, and every shape has its quiet form (rule `70-privacy`)
- The rectangle's button is `Button(intent: OneTapPourIntent(amount: entry.snapshot.serving))` (since 1.6,
  *The one-tap pour*),
  `.buttonStyle(.plain)`, framed to `PourButton.minimumTarget` — the one definition both widgets
  read. The circle and the line carry no button: two 44pt targets do not fit in the circle, and the
  line is a single tap target that only opens the app
- It injects `entry.snapshot.language.bundle` and `.locale` at its root, as `HydrationView` does

## The Control Center control
- `LogWaterControl` is a third widget in the same extension, in its own file: a `ControlWidget` with
  its own kind (`"WaterBuddyLogWater"`), `@available(iOS 18.0, *)`, listed in `WaterBuddyWidgetBundle`
  inside `if #available(iOS 18.0, *)`. The kind is permanent — iOS identifies every placed control
  by it, so a renamed kind no longer matches the controls people have already placed
- Its `ControlValueProvider` reads only through `DataManager.snapshot(...)` — never
  `DataManager.shared`, and never by constructing a `DataManager`, for the reason the timeline
  provider may not. `currentValue()` is `async` because the protocol is; it awaits nothing
- The button is `ControlWidgetButton(action: OneTapPourIntent(amount: snapshot.serving))` — the Glass
  from the snapshot, as both widgets' buttons take it (since 1.6, *The one-tap pour*). Never `AddWaterIntent()`, whose `init()` seeds
  `defaultServing`, and never an amount resolved when the control is pressed
- It draws no figure — its title and Home's middle glyph, `snapshot.servingGlyph`, and nothing else
  (rule `70-privacy`). `usualSlot` is the one name for the slot the one-tap doors log; the snapshot and
  `usualServing(in:unit:)` read it, so never spell the index here
- Its title is resolved in the extension's process from `snapshot.language.bundle` and handed to
  `Text` as a finished `String`, so it is in the app's language whichever process draws it
- Its gallery strings are `AddWaterIntent`'s own title and description, as static literals
- `DataManager.requestWidgetReload()` also calls `ControlCenter.shared.reloadAllControls()` on iOS 18:
  iOS builds a control from a value it reads when it chooses — the Glass its button logs, the
  language of its title — and a reload is Apple's documented way to have it read again. Without it, a
  press made after an edit logs the previous Glass (measured on the simulator). Never remove it as
  redundant beside the timeline reload

## The week widget
- `WeekWidget` is a fourth widget in the same extension, in its own file: its own kind
  (`"WaterBuddyWeek"`, permanent once shipped), its own `StaticConfiguration`, `.systemMedium` only,
  listed after `WaterBuddyWidget`
- It reads through the same `HydrationProvider` and `HydrationEntry` — never a second provider —
  and draws `entry.snapshot.week(endingOn: entry.date, calendar: .waterBuddyDay)`, so the midnight
  entry shifts its week from the same snapshot that zeroes the total
- It keeps the Home Screen widget's `.contentMarginsDisabled()`, card, backdrop and aurora, and
  injects `entry.snapshot.language.bundle`, `.locale` and `entry.snapshot.theme` at its root
- It carries no button. A tap opens History through `.widgetURL(WidgetLink.history)`, the one
  spelling of the link, which the app reads too
- When the snapshot's week is `nil` it says so — *Open WaterBuddy to see your week* — and never
  draws a week of zeros
- Its gallery strings are static literals that name no figure

## The Live Activity
- `LiveWaterWidget` is a fifth widget in the same extension, in its own file: an
  `ActivityConfiguration(for: LiveWaterAttributes.self)` for the Lock Screen, the Dynamic Island and Apple Watch's
  Smart Stack (`supplementalActivityFamilies([.small])`). It is iOS 18's, as the control is — the watch's layout
  is, and the bundle's builder takes an `if` with no `else` — listed after the Lock Screen widget inside
  `if #available(iOS 18.0, *)`
- It draws only the content iOS hands it — `LiveWaterAttributes.ContentState`, through its `snapshot` —
  never `DataManager.shared`, never a read of the suite and never SwiftData: no provider runs for it
- The content is built from a `WaterSnapshot` by `ContentState(snapshot:)`, so its percentage is
  `WaterSnapshot.percentage`. Past its stale date, the day's end, it draws that snapshot `rolledOver()`, as the
  midnight entry does
- The content carries the unit the app resolved, `unitCode`, optional, so an activity started before 1.7 still decodes
  and draws in millilitres
- Its button is `Button(intent: LiveActivityGlassIntent())`, `.buttonStyle(.plain)`, framed to
  `PourButton.minimumTarget`. The extension's copy of the intent never runs: iOS runs a `LiveActivityIntent` in
  the app's process, whose copy logs the Glass. Both copies keep one title, `isDiscoverable = false`,
  `openAppWhenRun = false` and `.alwaysAllowed`
- It injects the content's language bundle and locale and its theme at its root, as every widget does
- Nothing in the extension starts, updates or ends it: ActivityKit does not show the extension the app's
  activities. Since 1.6 a pour from a widget's button or the control runs in the app's process (*The one-tap
  pour*) and reaches it at once; one through `AddWaterIntent` — a Shortcut, Back Tap — reaches it the next
  time the app runs

## Proving it
- The app scheme does not compile the widget's sources. Build the extension separately after any
  change here, and after any change to one of the six shared files (rule `15-project`)
- The widget's rendering has no automated coverage: put it on the Home Screen, in both light and
  dark, and in a tinted (templated) configuration — and the Lock Screen widget on the Lock Screen, in
  all three shapes, with *Lock Screen Widgets* under *Allow Access When Locked* both on and off
- The Control Center control has no automated coverage either: place it in Control Center, in a Lock
  Screen slot and on the Action Button. Its press does run on a simulator — `chronod` performs it,
  where `linkd` refuses the widgets' buttons — so prove there that it logs the stored Glass; a locked
  phone, the Lock Screen slot, the Action Button and VoiceOver need a device
- The one-tap pour's press has no automated coverage: with the app closed, press the small and medium
  widgets' buttons, the rectangle's and the control, unlocked and on a locked phone, and see the Live
  Activity and the watch follow at once. The control's press runs on a simulator; the widgets' need a
  device
- The simulator has no StandBy: draw the bare layout through its `#Preview`, and take the small
  widget into StandBy on a device, by day and at night. Place the week widget, tap it, and see
  History open
- The Live Activity's rendering has no automated coverage either: turn it on in Settings and see the Lock
  Screen and the Dynamic Island's compact, minimal and expanded forms follow a pour, an *Undo*, the goal, the
  theme and the language. Its button's press does not run on a simulator here; it, a locked phone, StandBy,
  Apple Watch's Smart Stack and CarPlay need a device
