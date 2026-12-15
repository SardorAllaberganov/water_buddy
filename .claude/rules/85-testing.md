---
description: swift-testing, one simulator, and fixtures that cannot reach real data
globs: ["WaterBuddyTests/**/*.swift", "WaterBuddyUITests/**/*.swift", "WaterBuddyWatchTests/**/*.swift"]
---

# Testing

`WaterBuddyTests` is swift-testing (phone side); `WaterBuddyUITests` is XCTest (phone side);
`WaterBuddyWatchTests` is swift-testing (watch side). All three are live targets — none is a stub.
Exact counts belong in `docs/AI_CONTEXT.md`, re-derived every pass — see *Counting* below.

## Tests first
- Write the failing test, **run it and verify RED**, then implement, then run it GREEN. A test first
  seen green proves nothing
- **Never reshape data or weaken an assertion to make a number pass.** If a test and the code
  disagree, stop and report it. A `#expect` narrowed to go green is a deleted test that still looks
  like a test

## A fixture may never reach real data
- Every suite builds its own UUID-named throwaway suite —
  `UserDefaults(suiteName: "test.waterbuddy.\(UUID().uuidString)")` — and tears it down with
  `removePersistentDomain(forName:)` in a `defer`
- Every fixture passes an **in-memory** `ModelContainer`. Letting `modelContainer:` default resolves
  `DataManager.sharedModelContainer`, which is the live App Group store. Two kinds of test write a store file
  instead, each in a temporary folder of its own, never the App Group's: `UnreadableStore`'s, and
  `DrinkSchemaTests`, which writes a store through the frozen version 1 and opens it through
  `WaterBuddyMigrationPlan` (spec `2026-11-27-other-drinks-design.md` §3.2)
- Every fixture passes `reloadWidgets: {}` **and** `rescheduleReminders: { _ in }`. The latter's
  production default builds a **real** `UNUserNotificationCenter`, and `init` reschedules — so merely
  constructing a manager reconciles against it and can remove real pending requests. A test that
  constructs a real centre is forbidden outright
- Never touch the real `group.sardor.WaterBuddy` suite or `UserDefaults.standard` — from a test, a
  preview, or any ad-hoc script. `didMigrateFromStandard` is a one-shot flag and burning it by hand
  is not recoverable from inside the app (rule `25-shared-storage`)
- The welcome's UI tests launch with `-WaterBuddyFreshStart`, which only a DEBUG build reads, in
  `WaterBuddyApp.init()`: the manager is built on a throwaway suite, cleared at launch, and an
  in-memory store, with no widget, reminder or watch side effects. So does the store capture,
  `AppStoreScreenshotUITests.testCaptureAppStoreScreenshots`, which needs the welcome on every run,
  and so does `CoachingUITests`, for set B's controls with Premium held or lapsed, and so does
  `ExportUITests`, for a holder's export, and so do `AppearanceUITests`, for set C's card and library,
  and `LanguageUITests`, so a language chosen in its test never outlives it, and `DrinksUITests`, so no
  serving poured in its test outlives it, and `LiveActivityUITests`, so the switch it turns never outlives it,
  and `CaffeineUITests`, for a holder's caffeine sheet and a free user's locked card, and `UnitsUITests`, so a
  unit chosen in its test never outlives it, and the theme census. No
  other UI test passes it.
  `FreshStartTests` hands it to `WaterBuddyApp.freshStartManager(arguments:)` and clears the suite
  that makes — the one fixture here that is not UUID-named, because its fixed name is what is under
  test. Every other UI test walks the welcome through `completeWelcomeIfShown(_:)` and chooses *Not
  now*, so no permission prompt appears in a run; a tap on the welcome's bar goes through
  `tapWhenReady(_:)`, because the bar is disabled while a step turns
- `-WaterBuddyReviewPrompt` is DEBUG's opt-in to the rating request, read through
  `ReviewPrompt.isEnabled(arguments:)`. Without it a DEBUG build never claims, never writes
  `Key.reviewRequestedVersion` and never asks — StoreKit shows the request every time in development,
  and a UI test whose pour crossed the goal on a long-gated simulator would meet a system alert. No
  UI test passes it. The request itself has no automated coverage: prove it by hand on a simulator
  launched with the argument
- `-WaterBuddyPremium` is DEBUG's opt-in to the paywall, read through
  `PaywallView.isOffered(arguments:)`. `PremiumUITests` passes it; so do `CoachingUITests`, for a lapsed
  holder beside the fresh start, and the store capture's free launch in
  `testCaptureAppStoreScreenshots`. No other UI test does, so no other run meets the Premium card. A
  purchase through the sheet has no automated coverage: prove it by hand on a simulator, with the
  scheme's local StoreKit configuration
- `-WaterBuddyStoreSample` and `-WaterBuddyPremiumHeld` are DEBUG's store-capture arguments, and act
  only beside `-WaterBuddyFreshStart`: the first logs `StoreSample`'s three months into the fresh
  start's in-memory store through `addLog(amount:at:)`, the second builds the app's `PremiumStore` on
  `PremiumStore.Source.held()`, a lifetime purchase from no store. Alone, either does nothing.
  `testCaptureAppStoreScreenshots` passes them and no other UI test does but `CoachingUITests`, which
  passes `-WaterBuddyPremiumHeld` beside the fresh start to hold Premium for set B's controls (spec
  `2026-10-30-coaching-design.md` D13), and `ExportUITests`, which passes it to hold Premium for the export card,
  and `AppearanceUITests`, which passes it for set C's card and library, and the theme census, which passes both;
  `FreshStartTests` pins both
  (`docs/superpowers/specs/2026-10-25-store-page-design.md`)
- `-WaterBuddyCoachingSeed` is DEBUG's set B seed, and acts only beside `-WaterBuddyFreshStart`: it sets
  `WaterBuddyApp.coachingSeed` and *Only when behind* through their setters, in the fresh start's own suite.
  Beside `-WaterBuddyPremiumHeld` it is a holder's settings; beside `-WaterBuddyPremium` alone, a lapsed
  holder's. `CoachingUITests` passes it and no other UI test does. `FreshStartTests` pins it
  (`docs/superpowers/specs/2026-10-31-finish-set-b-design.md` D8)
- `-WaterBuddyTheme <code>` is DEBUG's theme for a capture, and acts only beside `-WaterBuddyFreshStart`: it
  sets the theme through its setter in the fresh start's own suite. Alone it does nothing.
  `AppStoreScreenshotUITests.testCaptureThemeCensus`, the theme census, passes it, and no gate test does;
  `FreshStartTests` pins it (spec `2026-11-22-set-c-design.md` §3.9)
- `-WaterBuddyCaffeineSeed` is DEBUG's caffeine seed, and acts only beside `-WaterBuddyFreshStart`: it sets
  `WaterBuddyApp.caffeineSeed` and a cut-off at `Caffeine.suggestedCutoff` through their setters, in the fresh start's own
  suite. Beside `-WaterBuddyPremiumHeld` it is a holder's settings; beside `-WaterBuddyPremium` alone, a lapsed holder's.
  `CaffeineUITests` passes it and no other UI test does. `FreshStartTests` pins it (spec `2026-11-28-caffeine-design.md` §10)
- `-WaterBuddyUnit <code>` is DEBUG's unit for a test, and acts only beside `-WaterBuddyFreshStart`: it sets the unit —
  `ml` or `floz` — through its setter, in the fresh start's own suite. Alone it does nothing. `UnitsUITests` passes it
  and no other UI test does. `FreshStartTests` pins it (spec `2026-12-15-release-1-7-design.md` §3.7)
- `AppStoreScreenshotUITests.testBuildTheLivedInWeek` is the one capture that opens a device's own
  App Group: it builds the store set's week through History's sheet for the widgets and the watch, on
  the new phone `Tools/CapturePairScreenshots.sh setup` makes — the pair it deletes and makes again by
  name on every run — and is run by nothing else
- StoreKit is reached in a test only through `PremiumStore.Source`'s closures or an `SKTestSession`
  over `WaterBuddyTests/WaterBuddy.storekit` — never the App Store or its sandbox. A suite that opens
  an `SKTestSession` is `.serialized` and clears its transactions in a `defer`: a session is the
  simulator's own state, shared by every test in the run
- Apple's model is reached in a test only through `InsightWriter.Source`'s closures — never
  `Source.live()`. Its writing, its fixed wording across launches and VoiceOver's reading of an insight
  are proved by hand, on a device with Apple Intelligence on, in English
- HealthKit is reached in a test only through `HealthMirror.Source`'s closures — never `Source.live()`.
  Health's sheet, the Health app's Water and a pour on a locked phone are proved by hand
- ActivityKit is reached in a test only through `LiveWater.Source`'s closures — never `Source.live()` — and the
  fresh start builds its `LiveWater` on `Source.silent()`, so no UI test starts an activity. The activity's
  rendering is proved by hand on the simulator; its button's press, a locked phone, StandBy, Apple Watch's Smart
  Stack and CarPlay on a device
- Inject the `Calendar` and the `now: () -> Date` clock rather than waiting for a real day, and the measurement
  system rather than reading the simulator's region: the gate's simulators are metric
- Names are never reused across suites, because swift-testing runs `@Test` functions in parallel
  inside one process

## The watch side follows the identical fixture discipline
`WaterBuddyWatchTests` is a **third**, separately-gated suite (`WaterBuddyWatch` scheme,
`-only-testing:WaterBuddyWatchTests`), not a subset of the two above — see *The gate* below. It is
held to the same non-negotiables, adapted for `WristModel` in place of `DataManager`:
- Every fixture that constructs a `WristModel` builds its own **throwaway** `UserDefaults` suite,
  UUID-named exactly the way the phone side does, and tears it down the same way. `WristModel` never
  runs against the real watch-local App Group suite from a test
- Every fixture injects the **clock**: `WristModel`/`WristPlan` take `now: () -> Date` the way
  `DataManager`/`ReminderPlan` do, so a boundary test never waits for a real day to turn
- `WristLinkCompileTests` and `WristPlanCompileTests` are compile-time canaries, the watch-side
  precedent for the same idiom `ReminderPlanTests` already sets on the phone: they exist to prove a
  declaration's isolation or import list stays what it should, not to assert behaviour. Fix the
  declaration they read rather than reshaping the canary
- No watch-side test constructs a real `WCSession` or reaches an actual paired device — `WristLink`'s
  pure halves (`chunk(_:batchId:)`, `decodeBatch(from:)`, `decodeMirror(from:)`) are what is tested;
  the live session is exercised only by hand, on paired simulators (Task 8's spike), never by the
  automated gate

## Isolation
- Put `@MainActor` on the suite **and** on every helper that constructs a `DataManager`
- Inside a `@MainActor` closure, build factories as **closure literals**, not nested `func`s — a
  nested `func` does not inherit the enclosing closure's isolation
- Some suites are deliberately **not** `@MainActor` — `WaterSnapshotTests`, `WidgetLanguageTests`,
  `AppLanguageTests`, `ReminderPlanTests`, `AppTabTests`, `AuroraLightTests`, `HapticLadderTests`,
  `LiquidGlassInteractionTests`, `NotificationManagerTests`, `ReconcileQueueTests`,
  `WelcomeStepTests`, `GoalSuggestionTests`, `TodaysWaterAnswerTests`, `PremiumAccessTests`,
  `PremiumSetTests`, `PaywallOfferTests`, `PaywallScreenTests`, `MonthHistoryTests`,
  `MonthLayoutTests`, `MonthPatternsTests`, `WeekInsightsTests`, `InsightCopyTests`,
  `MonthRecapTests`, `StoreSampleTests`, `HealthPlanTests`, `ReminderScheduleTests`, `ServingsExportTests`,
  `ExportSheetTests`, `LandingTests`, `RollingFigureTests`, `PremiumRimTests`, `AppThemeTests`, `AuroraPaletteTests`, `VesselLibraryTests`, `VesselGlyphTests`, `DrinkTests`, `LiveWaterPlanTests`, `LiveWaterContentTests`, `CaffeineTests`, `VolumeUnitTests`. They are compile-time canaries for rule `43-concurrency`: fix the declaration they read rather than
  annotating the suite
- `ReminderPlanTests` deliberately does not `import UserNotifications`. That is the canary proving
  the plan stayed pure (rule `80-notifications`)
- Tally `withObservationTracking`'s `onChange` through a `final class … : @unchecked Sendable` box,
  never a captured local `var`

## Writing assertions
- A suite that asserts against a bundle must **first prove the bundle resolved**. A `Bundle?` that
  came back nil turns every downstream `#expect` into a vacuous pass
- `#expect`'s message is a `Comment`, which is `ExpressibleByStringInterpolation` but **not**
  `ExpressibleByString` — a built or concatenated `String` will not convert. Interpolate inline

## The gate
Run `xcodebuild` in the **foreground**. A build you did not watch finish is not a build you can
report on. One simulator of our own at a time, and always `-parallel-testing-enabled NO` — a cloned
run writes into a container you cannot then read back, which is how a real bug gets mistaken for a
broken test. Other sessions test on their own simulators at the same time: never shut them down,
never wait for them (the owner, 2026-12-15).

**Five invocations, not three** — two platforms, and no scheme compiles a sibling's sources:

```bash
# Never `simctl shutdown all`: other sessions test on their own simulators at the same time.

xcodebuild test -project WaterBuddy.xcodeproj -scheme WaterBuddy \
  -destination 'platform=iOS Simulator,OS=27.0,name=iPhone 17' \
  -only-testing:WaterBuddyTests -parallel-testing-enabled NO

xcodebuild test -project WaterBuddy.xcodeproj -scheme WaterBuddy \
  -destination 'platform=iOS Simulator,OS=27.0,name=iPhone 17' \
  -only-testing:WaterBuddyUITests -parallel-testing-enabled NO \
  -skip-testing:WaterBuddyUITests/AppStoreScreenshotUITests

xcodebuild test -project WaterBuddy.xcodeproj -scheme WaterBuddyWatch \
  -destination 'platform=watchOS Simulator,OS=27.0,name=Apple Watch Series 12 (46mm)' \
  -only-testing:WaterBuddyWatchTests -parallel-testing-enabled NO

xcodebuild build -project WaterBuddy.xcodeproj -scheme WaterBuddyWidgetExtension \
  -destination 'platform=iOS Simulator,OS=27.0,name=iPhone 17'

xcodebuild build -project WaterBuddy.xcodeproj -scheme WaterBuddyWatchWidget \
  -destination 'platform=watchOS Simulator,OS=27.0,name=Apple Watch Series 12 (46mm)'
```

- **`-skip-testing:WaterBuddyUITests/AppStoreScreenshotUITests` on the UI-test invocation is
  mandatory, not an optimisation.** `AppStoreScreenshotUITests` is a capture harness, not a test.
  Its store method, `testCaptureAppStoreScreenshots`, starts clean on its own through the fresh
  start, but it runs for minutes, refuses a run outside 1:45–11:45 PM (any day of the month since 2026-11-06),
  and is driven only by `bash Tools/CaptureScreenshots.sh`, which writes into `AppStore/screenshots/captures/`. Its
  lived-in method, `testBuildTheLivedInWeek`, fails on any phone that has finished its welcome and is
  driven only by `bash Tools/CapturePairScreenshots.sh setup`. Its census method, `testCaptureFullScreenCensus`, is still
  **deliberately non-idempotent** — it asserts *Get Started* exists, so it fails on any device where
  setup has already been completed, which is every ordinary run. Dropping the skip turns a green
  gate red for a reason that has nothing to do with the product. Its theme census,
  `testCaptureThemeCensus`, is driven only by `Tools/CaptureThemeCensus.sh`, one theme a run
- **`OS=27.0` is load-bearing on both platforms — do not simplify it away.** The pin moved from
  `26.5` on 2026-10-10, on the owner's ruling: the simulator set lost its data on 2026-10-08, the
  watchOS 26.5 runtime went with it, and the gate has to name runtimes that are installed and boot.
  The reason for pinning at all changed on
  2026-09-02 and is now the *stronger* one. It used to be that the deployment targets were 26.5, so
  the runtime and the floor matched; they no longer do — `IPHONEOS_DEPLOYMENT_TARGET` is **17.0** and
  `WATCHOS_DEPLOYMENT_TARGET` is **26.0**, so the app would now happily install on the iOS 18.6
  runtime that is also on this machine. That is exactly why the pin matters more, not less: an
  unpinned or `OS=latest` destination is ambiguous the moment more than one runtime of that platform
  is installed, and the gate must keep reporting on one known runtime rather than whichever one
  resolved that day. Pin the runtime by number, and update it when the installed runtime changes —
  never by swapping in a device `id=`, which resolves nothing on anybody else's machine
- **While iOS 26 is supported, the UI suite also runs on an iOS 26 runtime** — the second
  invocation again with `OS=26.5`. Apple's glass hit-tests and renders differently there:
  `testAServingRowOpensItsSheetWhereverItIsTapped` can fail only on iOS 26.x, where a serving row
  once ignored a tap on its bare glass while iOS 27.0 took it. A gate on 27.0 alone leaves that fix
  held by prose
- **The floors are compile-and-link-verified, never run-verified.** No iOS 17.x runtime and no
  watchOS 26.0 runtime is installed here, so nothing in this gate has ever *executed* the product at
  its own minimum. `vtool -show-build` on the built binaries is the whole of the evidence
  (`minos 17.0` / `minos 26.0`). Treat "runs on iOS 17" as unproven until someone installs that
  runtime or a real device
- **The watch widget scheme is `WaterBuddyWatchWidget`, with no "Extension" suffix.** Do not
  copy-paste the phone widget's `WaterBuddyWidgetExtension` spelling and assume a parallel name —
  `xcodebuild -list` is the source of truth for every scheme name in this list
- **`-dry-run` is not a probe for a destination.** A dry-run *build* against a broken spelling
  reports no error at all; only a real `test` (or, for the two build-only invocations, a full build)
  surfaces it. Verify a destination by actually running it, not by asking whether it resolves
- **The test half is three invocations, not one.** iOS unit and iOS UI together already exceed the
  600s foreground limit on their own; the watch unit run is gated separately again for the same
  reason and because it is a different scheme entirely
- **The watch invocations are simulator builds, not device-signed ones.** Nothing in this repo's
  toolchain here provisions a device build for either watch target, so these five invocations are
  the full gate available in this environment — a device-signed build remains unproven (see
  `docs/AI_CONTEXT.md`'s known issues)
- Neither widget build is optional: no container scheme compiles either extension's sources
- Treat every new warning as a failure, on **every** invocation above, not just the two inherited
  from before the watch. This codebase compiles clean, and a concurrency warning here is a Swift 6
  error later
- A non-parallel run prints `✔ Test run with N tests passed`; a parallel one does not

## A green suite is not proof the product works
The suite injects its own `UserDefaults`, `Calendar` and clock, so it structurally **cannot** see an
entitlement that was not added, a file missing from a target, or a widget that renders blank.
**No widget's rendering has any automated coverage, on either platform** — the phone's Home Screen
and Lock Screen widgets, its Control Center control, and the watch's three faces are all
proved only by placing them and looking.

After any change to storage, entitlements, target membership or the widget's view tree: run the app
on the simulator and put the widget on the Home Screen — in light, in dark, and tinted — put the
control in Control Center, put the week widget on the Home Screen and tap it into History, take the
small widget into StandBy on a device, by day and at night, since the simulator has none, and, after
a change to reminders, press a reminder's *Log a Glass* with the
app not running; after a change to Premium, buy each plan, restore, refund and approve an Ask to Buy
through the local StoreKit configuration. After a change to Apple Health, turn it on — Water's switch on
in Health's sheet, then *Allow* — pour, correct, delete and *Undo*, and read the Health app's Water;
refuse it on a fresh install; withdraw it in Settings › Privacy & Security › Health and come back. After a
change to set B, set a schedule, a quiet day and *Only when behind*, see *Next reminder* follow, pour from
the widget and see the schedule kept, and lapse an expired monthly to see the quiet days and *Only when
behind* lock while the hours and interval stay free. After a change to
export, share to *Save to Files* and open the file. After a change to a theme, see it on Home, History,
Settings, the paywall and the recap's image, on the placed widgets and on the watch, and read its table again.
After a change to the Live Activity, turn it on, see the Lock Screen and the Dynamic Island follow a pour, an
*Undo*, the goal, the theme and the language, and turn it off. After a change to the one-tap pour, press each
widget's button, the rectangle's and the control with the app closed and on a locked phone, and see the Live
Activity and the watch follow at once. After a change to caffeine, pour a coffee and a
tea, see Home's and History's lines under and over the limit, change the strengths and the limit, and set the
cut-off to the coming hour and see it arrive with its button. After a change to the unit, switch to fluid ounces
and back, and see Home, History, the sheets, Settings, the welcome, the recap's image, every widget, the Live Activity,
the watch and its faces follow, a day logged before the switch drawn with *≈*. After a change to the icons, set each from
Settings and see its light, dark and tinted forms on the Home
Screen — from a TestFlight install too. After a change to the library, add a vessel, put it in the middle,
and see the widget, Control Center, the reminder's button and the watch log it and draw its glyph. The same
applies to the watch face: install `WaterBuddyWatch` and add each of its three faces to a watch face
by hand, a tinted face among them: no part of the automated gate renders them.

## Counting
Count the attribute in the only position it can be one; `@Test` also appears inside DocC comments:
```bash
grep -chE '^[[:space:]]*@Test' WaterBuddyTests/*.swift | awk '{s+=$1} END {print s}'
grep -chE '^[[:space:]]*@Test' WaterBuddyWatchTests/*.swift | awk '{s+=$1} END {print s}'
```
Count each target separately — they are two different gates on two different platforms, and a
combined figure obscures which one moved when only one changed.
