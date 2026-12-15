---
description: Two front doors, one writer, one derived cache
globs: ["WaterBuddy/**/*.swift", "WaterBuddyWidget/**/*.swift", "WaterBuddyWatch/**/*.swift", "WaterBuddyWatchWidget/**/*.swift"]
---

# Architecture

## The shape
```
        the app                              the widget extension
  HomeView · HistoryView                HydrationProvider ── reads ──┐
  SettingsView · WelcomeView                   │                     │
          │                              AddWaterIntent ─── writes ──┤
          ▼                                    │ (@MainActor)        │
    DataManager  ◄─────────────────────────────┘                     │
    @MainActor · @Observable · the only writer                       │
          │                                                          │
    ┌─────┴─────────────────┐                                        │
    ▼                       ▼                                        │
SwiftData                UserDefaults suite  ◄───────────────────────┘
WaterBuddy.store         20 keys, derived cache
source of truth          read by the app AND the widget
app only
```

A third, physically separate process pair — `WaterBuddyWatch` and `WaterBuddyWatchWidget` — holds
its own local App Group suite of 2 more keys (same App Group *identifier* as above, different
device, never the same container) and is written only by `WristModel`, never by `DataManager`. It
exchanges data with the diagram above solely through `WristLink`'s `WatchConnectivity` session — see
rule `70-privacy`'s *WatchConnectivity is a ruling, not an omission* and rule `25-shared-storage`'s
*The watch's own, separate suite*. `Key.wristApplied`, the phone-side half of that exchange's apply
ledger, lives in the 10 keys above, bringing the phone suite from 8 to 9;
`Key.reviewRequestedVersion`, the version the app last asked for a rating in, brings it to 10;
`Key.weekTotals`, the last seven days' totals the week widget draws, brings it to 11.
`Key.healthEnabled`, the Apple Health switch, brings it to 12. `Key.reminderSchedule` and
`Key.onlyWhenBehind`, set B's, bring it to 14. `Key.theme` and `Key.vessels`, set C's, bring it to 16.
`Key.liveActivity`, the Live Activity's switch, brings it to 17. `Key.caffeine` and `Key.caffeineCutoff`,
caffeine's, bring it to 19. `Key.volumeUnit`, the display unit, brings it to 20.

## The rulings
- **One writer per store — the one honest weakening.** `DataManager` remains the only writer to
  either of the phone's two stores; no view, intent or provider writes a key (rule `20-state`). Since
  the watch, this is no longer "the only writer" full stop: `WristModel` is the only writer to the
  watch's own local suite, a disjoint key set on a disjoint physical container. This weakening is
  stated in **both** this file and rule `20-state` deliberately — an earlier draft of this rule
  conceded it in `20-state` while this file's own list below still asserted the stronger sentence
- **Two front doors, one serving.** The app's quick-add row and the widget's buttons both go
  through `DataManager`, and the standard serving has exactly one spelling. Since 1.6 the buttons run
  `OneTapPourIntent` in the app's process, so the app's own manager writes their pour; `AddWaterIntent`
  stays the extension's write door, for Shortcuts (rule `40-widget`, *The one-tap pour*)
- **Today's total is derived, never authored.** It is the sum of today's logs, recomputed after every
  mutation and written through the `currentWater` setter
- **The widget's draw path never opens SwiftData.** A `TimelineProvider` is `nonisolated` and a
  `ModelContext` is not `Sendable`, so the cache is what keeps that read synchronous
  (rule `43-concurrency`)
- **The provider reads `WaterSnapshot`, never `DataManager.shared`** — and never constructs a
  `DataManager`, which would write from a process whose job is to draw (rule `40-widget`)
- **Only the app writes on behalf of the group.** Materialising the goal, seeding the total, stamping
  the day, the one-shot migration, drawing history and rescheduling reminders are all guarded by
  `DataManager.role`, a four-state `nonisolated static let` that replaced the two-state
  `isAppExtension` at every guard site (rule `25-shared-storage`)
- **Layer boundaries are sacred:** view → `DataManager` → SwiftData + `UserDefaults`. Views own
  presentation state and nothing else; arithmetic both front doors show belongs on `DataManager` or
  `WaterSnapshot` (rule `50-views`)
- **Reminders are scheduled from a pure plan.** `ReminderPlan` decides when, `NotificationManager`
  only files and unfiles (rule `80-notifications`)
- **Premium is read, never stored.** `PremiumStore`, app-only and `@MainActor @Observable`, is
  injected beside `DataManager`. It reads StoreKit and writes neither store: the paid state lives in
  memory and is read again at launch, on every return to the foreground and on every transaction
  update. The widget and the watch never compile it and never ask StoreKit — a later item that needs
  them to know writes a derived key through `DataManager` (rule `70-privacy`). Set B's settings are
  ordinary preferences, not such a key: a lapse locks their editing and keeps what was set, so no
  Premium bit enters the suite (spec `2026-10-30-coaching-design.md` D2)

- **The insights are decided by the app and worded by Apple's model.** `WeekInsights` — a pure value
  in `DataManager.swift`, published like the month — decides what a week says; `InsightCopy` writes it
  as sentences; `InsightWriter`, app-only and `@MainActor @Observable`, injected beside `PremiumStore`,
  may hand those English sentences to the on-device model and draws its note only if it adds no figure
  (rule `70-privacy`)
- **Apple Health is a copy, written by the app.** `HealthPlan`, pure, decides from the rows and the samples
  WaterBuddy already wrote; `HealthMirror`, app-only and the one file importing HealthKit, carries it out
  through one `ReconcileQueue`. It reads back only WaterBuddy's own samples, and no figure comes from Health
  (rule `70-privacy`)
- **A theme is a stored choice and a palette value.** `AppTheme` is stored like the language —
  `Key.theme`, written by the app, read by the widget's snapshot and by the watch through the mirror —
  and injected at every root that draws the aurora. Views draw the environment's `aurora`; every value
  measured on a theme's renders is a function of the theme (rule `60-design-system`)
- **The vessel library is one value, and `Key.servings` stays the doors' read.** `Key.vessels` holds
  Home's three and up to nine more; every change writes it, then `Key.servings` from Home's three, so
  the widget, Siri, the control, the reminder and the watch read the amounts they read before. Only the
  control's and the reminder's glyph follow the library — through the snapshot and the app (rule
  `20-state`)
- **The app icon is iOS's.** `AppIconSwitcher`, app-only, asks iOS to change it and reads it back; the
  app stores nothing about it (rule `70-privacy`)
- **The Live Activity is the app's, drawn by the extension.** `LiveWater`, app-only and
  `@MainActor @Observable`, decides through the pure `LiveWaterPlan` and starts, updates and ends the one
  activity through ActivityKit, from the app's process alone; `LiveWaterWidget` draws it from its content and
  nothing else. It stores only Settings' switch, `Key.liveActivity` (rule `70-privacy`)
- **Caffeine is worked out by the app.** `Caffeine`, a pure value in `DataManager.swift`, turns a serving's amount
  and drink into milligrams at the stored strengths when drawn; nothing stores a serving's caffeine. Its cut-off is a
  slot kind in the one reminder plan, filed by the one queue (rule `80-notifications`, rule `70-privacy`)
- **A volume is millilitres, shown in the user's unit** (roadmap 1.7.1, spec `2026-12-15-release-1-7-design.md`).
  `VolumeUnit`, a pure value in `DataManager.swift`, converts in whole numbers when a figure is drawn or spoken; nothing
  stores a volume in ounces. The unit is stored like the language — `Key.volumeUnit`, absent until the user first
  chooses, the device's region deciding till then — and carried by the snapshot, the Live Activity's content and the
  wrist's mirror. In fluid ounces a vessel pours whole ounces, through `usualServing(in:unit:)`, so every one-tap door
  logs the figure it draws (rule `20-state`)

## Import direction
- The widget may import from the six shared files. **Nothing shared may import from the widget or
  from a view**
- `WaterBuddyWidget/` imports only `AppIntents`, `WidgetKit` and `SwiftUI`, and `ActivityKit` in `LiveWaterWidget.swift`
  alone — never `SwiftData`
- `ReminderPlan` imports `Foundation` alone

## The shared six
`DataManager.swift` · `LiquidGlassModifier.swift` · `NotificationManager.swift` ·
`ReminderPlan.swift` · `WaterLog.swift` · `WaterSurface.swift`

They live in `WaterBuddy/` and reach the extension through the `membershipExceptions` set in
`project.pbxproj`. **That set is a contract, not a convenience** — it is what keeps the two front
doors logging the same serving and drawing the same water. Do not add a seventh: put what both
processes need into one of the six (rule `15-project`).

`WaterBuddyWatch` and `WaterBuddyWatchWidget` each carry their **own** exception set — the `target`
field on a `PBXFileSystemSynchronizedBuildFileExceptionSet` is scalar, so the widget's six-file set
above cannot also serve either watch target. Full membership in rule `40-widget`'s *Target
membership* section.

## Forbidden
- A view or intent writing `UserDefaults` directly
- A timeline provider touching `DataManager.shared`, or constructing a `DataManager`
- `import SwiftData` anywhere under `WaterBuddyWidget/`
- A second day representation, a second spelling of the App Group, or a raw key string
- `removeAllPendingNotificationRequests()`
- A `Material` in widget glass
- A bare `withAnimation`, a bare `print` outside `#if DEBUG`, a bare `Date()` in logic
- A volume converted outside `VolumeUnit`, or a fluid ounce held as a `Double`
- `WristModel` writing to the phone's SwiftData store or `DataManager` writing to the watch's local
  suite — the one-writer-per-store split is exact, not a shared free-for-all
- `import StoreKit` outside `HomeView.swift` and `PremiumStore.swift`
- `import FoundationModels` outside `InsightWriter.swift`, and any model but `SystemLanguageModel.default`
- `import HealthKit` outside `HealthMirror.swift`, and any read of a type or a source but WaterBuddy's own Water
- `UIApplication.setAlternateIconName` or `alternateIconName` outside `AppIconSwitcher`
- `import ActivityKit` outside `LiveWater.swift` and `LiveWaterWidget.swift`, and an activity requested with a push type
