---
description: Targets, schemes, membership and signing — the project file is a contract
globs: ["WaterBuddy.xcodeproj/**", "Entitlements/**", "Tools/**", "**/*.plist", "WaterBuddyWatch/**", "WaterBuddyWatchTests/**", "WaterBuddyWatchWidget/**"]
---

# Project

One Xcode project, **seven** targets, **four** of them signed. The project file carries invariants
the test suite structurally cannot see. These counts were re-derived from `xcodebuild -list
-project WaterBuddy.xcodeproj` and a `grep -c` over `project.pbxproj` on 2026-09-01, at the end of
the watchOS plan — do not increment the previous numbers by hand; re-derive them the same way.

## Targets and schemes
| Target | Bundle id | Role |
|---|---|---|
| `WaterBuddy` | `sardor.WaterBuddy` | the app |
| `WaterBuddyWidgetExtension` | `sardor.WaterBuddy.WaterBuddyWidget` | the phone WidgetKit extension |
| `WaterBuddyTests` | `sardor.WaterBuddyTests` | swift-testing, phone side |
| `WaterBuddyUITests` | `sardor.WaterBuddyUITests` | XCTest, phone side |
| `WaterBuddyWatch` | `sardor.WaterBuddy.watchkitapp` | the watch app |
| `WaterBuddyWatchTests` | `sardor.WaterBuddyWatchTests` | swift-testing, watch side |
| `WaterBuddyWatchWidget` | `sardor.WaterBuddy.watchkitapp.WaterBuddyWatchWidget` | the watch WidgetKit extension |

`WaterBuddyWatch`'s bundle id keeps the classic-era `.watchkitapp` suffix — a pre-existing spelling
from before this design was read, kept deliberately rather than renamed for its own sake.

- **`xcodebuild -list` reports four schemes, not seven**: `WaterBuddy`, `WaterBuddyWatch`,
  `WaterBuddyWatchWidget`, `WaterBuddyWidgetExtension`. The three `*Tests` targets have no scheme of
  their own; each is driven with `-only-testing:` against the scheme of the app that hosts it
  (`WaterBuddyTests`/`WaterBuddyUITests` under `-scheme WaterBuddy`, `WaterBuddyWatchTests` under
  `-scheme WaterBuddyWatch`)
- **The watch widget's scheme is `WaterBuddyWatchWidget`, with no "Extension" suffix** — unlike the
  phone widget's `WaterBuddyWidgetExtension`. The two targets are not named in parallel; do not
  assume one from the other when writing a gate command
- **No scheme compiles a sibling's sources.** `WaterBuddy` does not compile
  `WaterBuddyWidgetExtension`'s sources, and `WaterBuddyWatch` does not compile
  `WaterBuddyWatchWidget`'s — a widget-only or watch-widget-only break passes its container app's
  green test run untouched. Build every extension separately (rule `85-testing`)
- **All four schemes are now shared and checked in** under
  `WaterBuddy.xcodeproj/xcshareddata/xcschemes/`, as of 2026-09-01. They were auto-created from the
  target names until two of them (`WaterBuddyWatchWidget`, `WaterBuddyWidgetExtension`) were marked
  Shared in Xcode — which writes `SuppressBuildableAutocreation` for **every** target into
  `xcuserdata/…/xcschememanagement.plist` and stops Xcode auto-creating the rest. The `WaterBuddy`
  and `WaterBuddyWatch` schemes silently disappeared from the picker, and with them the ability to
  build the app to a device at all. The four `.xcscheme` files are the fix and must stay checked in:
  once autocreation is suppressed, a missing file is a missing scheme. `xcodebuild -list` is the
  check — it must report exactly four
- **`IPHONEOS_DEPLOYMENT_TARGET = 17.0`** on all ten sites that take it (project level, the app, the
  widget extension, and both test targets, Debug and Release each) and **`WATCHOS_DEPLOYMENT_TARGET
  = 26.0`** on all six watch-side sites, `SWIFT_VERSION = 5.0` project-wide, and
  **`TARGETED_DEVICE_FAMILY = 1` on the four phone-side targets, `4` on the three watch-side ones** —
  **iPhone and Apple Watch only. iPad was dropped on 2026-09-02** and there is no iPad layout to
  verify any more. Superseded on that date: the previous text read `26.5`/`26.5`/`"1,2"` and said
  "the app ships for iPad as well as iPhone."
  - The floors moved **down**, which is the unusual direction, so the reasoning is worth keeping.
    The app target had drifted to `18.6` while its own embedded widget extension was still `26.5` —
    meaning the widget did not exist on any device below 26.5, a live defect in a shipped
    configuration. Both are now 17.0 and the mismatch is closed.
  - **The drop cost zero source changes.** Verified by building at both floors and diffing the
    warning sets: identical, 38 warnings either way, zero errors. No `#available` branch was added
    anywhere. Do not assume a future floor change is equally free — re-run the same experiment.
  - **`17.0` and `26.0` are compile- and link-verified only.** No iOS 17.x runtime and no watchOS
    26.0 runtime is installed on this machine, so nothing has ever *run* at either floor.
    `vtool -show-build` on the built binaries (`minos 17.0`, `minos 26.0`) is the whole of the
    evidence (rule `85-testing`)
  - **The first version check is the control's.** `LogWaterControl` needs iOS 18, so
    `WaterBuddyWidgetBundle` lists it inside `if #available(iOS 18.0, *)` and
    `DataManager.requestWidgetReload()` reloads controls inside one. The floor stays 17.0, and an
    iPhone on 17 never offers the control. Like the floor itself, the 17.0 side of the check is
    compile-verified only
  - **The second version check is the glass's.** `LiquidGlassModifier` draws Apple's glass inside
    `if #available(iOS 26.0, watchOS 26.0, *)`, and `LiquidGlass.systemGlassAvailable` answers the
    same question for the pure routing function; `theAvailabilityFlagMatchesTheRunningSystem` on the
    phone and `theWatchDrawsAppleGlass` on the watch keep the two in step. The watch's floor is 26.0,
    so the watch always takes it; the widget extension passes `.archived` and never meets it. Below
    iOS 26 the path is run-verified on iOS 18.6 and compile-verified only at 17.0; the watch's is
    run-verified on watchOS 27.0 only — no watchOS 26.x runtime is installed here, so on the watch's
    own floor it is compile-verified (the redesign's stage 7)
  - **Two iPad artifacts survive the device-family change and cannot be removed from the project
    file.** Xcode 26.6's `actool` emits `AppIcon76x76@2x~ipad.png` and a `CFBundleIcons~ipad`
    Info.plist key from a modern single-size universal icon **unconditionally**, even when passed
    `--target-device iphone` alone and with `TARGETED_DEVICE_FAMILY = 1`. Confirmed on a clean build
    into empty DerivedData, so it is not a stale-artifact effect. The compiled `Assets.car` *is*
    correct — 4 `phone` renditions, zero `pad` — and iOS never reads `CFBundleIcons~ipad` on a
    family-1 app, so this is dead weight rather than a defect. Do not "fix" it by hand; it is
    regenerated every build

## Membership
- All seven targets' sources come from their own `PBXFileSystemSynchronizedRootGroup` — a new file
  dropped in a folder joins that target automatically. That makes **seven** synchronized-folder-
  bearing targets, not four
- `WaterBuddy/` gives nothing to any of the other three native targets that reach into it by
  default. Three separate `PBXFileSystemSynchronizedBuildFileExceptionSet`s do that work, **not
  one** — the `target` field on each is scalar, so a single set can never serve two targets:
  - `WaterBuddyWidgetExtension`'s (pre-existing, six files): `DataManager.swift`,
    `LiquidGlassModifier.swift`, `NotificationManager.swift`, `ReminderPlan.swift`, `WaterLog.swift`,
    `WaterSurface.swift`
  - `WaterBuddyWatch`'s (Task 9 of the watchOS plan, six files): `DataManager.swift`,
    `LiquidGlassModifier.swift`, `ReminderPlan.swift`, `WaterLog.swift`, `WaterSurface.swift`, and
    `WristPlan.swift` — omitting `NotificationManager.swift`, since `role.mayFileReminders` is
    `false` on both watch roles and shipping the notification surface to a process that can never
    file one is pointless
  - `WaterBuddyWatchWidget`'s (Task 16, **six** files as of 2026-09-01): `DataManager.swift`,
    `LiquidGlassModifier.swift`, `ReminderPlan.swift`, `WaterLog.swift`, `WaterSurface.swift`,
    `WristPlan.swift` — omitting only `NotificationManager.swift`. It was five until spec §16 made
    the complication count pending outbox pours alongside the mirror, which requires `WristPlan`'s
    day bucketing; the earlier claim that this widget "never buckets pours itself" is retired.
    `LiquidGlassModifier.swift` is required only transitively, through `WaterSurface.swift`'s own
    `#Preview`
- **Each list is its own contract.** A new shared file, or a rename, missing from the relevant
  exception set fails to compile only in that one target — which no other target's green test run
  touches. Do not grow any of the three lists casually; put anything more than one target needs into
  a file already on the relevant list (rule `40-widget`, rule `25-shared-storage`)
- `AddWaterIntent` is compiled into the phone widget extension **only**; a second copy in the app
  binary registers the same Shortcuts action twice
- `LogServingIntent`, `TodaysWaterIntent` and `WaterBuddyShortcuts` are app-only and stay out of
  every exception set: a provider and its intents share a target. `AddWaterIntent` stays the widget extension's own,
  differently named action
- `InsightCopy` and `InsightWriter` are app-only and stay out of every exception set; `WeekInsights`
  lives in `DataManager.swift`, for `MonthPatterns`' reason. `FoundationModels` is iOS 26 and later and
  weakly linked below it — `otool -l` on the built binary shows `LC_LOAD_WEAK_DYLIB` — so the floor stays
  17.0. **The third version check is the insights'**: `InsightWriter.Source.live()` reaches the model
  only inside `if #available(iOS 26.0, *)`. Run-verified on iOS 18.6 and 27.0; 17.x compile-verified only
- `RecapCard` and `RecapSheet` are app-only and stay out of every exception set; the month they read,
  `MonthHistory`, lives in `DataManager.swift`. `ImageRenderer` and `ShareLink` are iOS 16, so the
  recap adds no version check
- `HealthPlan` and `HealthMirror` are app-only and stay out of every exception set. HealthKit enters by its
  `import` in `HealthMirror.swift` alone, as `FoundationModels` does in `InsightWriter.swift`
- `ReminderScheduleSheet` — set B's schedule — is app-only and stays out of every exception set;
  `ReminderPlan.Schedule` lives in `ReminderPlan.swift`, already in all three, because the widget
  extension plans from it
- `ServingsExport` and `ExportSheet` are app-only and stay out of every exception set; the read they need,
  `logs(since:)`, is already in `DataManager.swift`. The closure form of `suggestedFileName` is iOS 17.0, the floor, so
  export adds no version check
- `AppIconSwitcher`, the Appearance card and the vessel library's two sheets are app-only and stay out of every
  exception set. `AppTheme`, `Vessel` and `VesselLibrary` live in `DataManager.swift`, `Aurora` and `VesselGlyph` in
  `WaterSurface.swift`, all already in the three sets: set C adds no shared file and no membership edit. Every
  vessel icon exists on iOS 17 and watchOS 26 — `cup.and.heat.waves.fill`, iOS 18, is left out — so set C adds no
  version check (spec `2026-11-22-set-c-design.md` D13)
- `LanguageSheet` is app-only and stays out of every exception set; `AppLanguage` lives in `DataManager.swift`,
  already in all three, so Spanish adds no shared file and no membership edit
  (spec `2026-11-26-spanish-and-language-selector-design.md`)
- `LiveWater`, `LiveWaterPlan` and the app's `LiveActivityGlassIntent` are app-only and stay out of every exception
  set; `LiveWaterWidget` and the extension's own `LiveActivityGlassIntent` are the widget extension's. Since 1.6
  `OneTapPourIntent` is declared the same way: the app's copy app-only, the extension's its own (rule `40-widget`,
  *The one-tap pour*).
  `LiveWaterAttributes` lives in `DataManager.swift`, already in all three, Foundation only: its `ActivityAttributes`
  conformance is declared in each of the two files that import ActivityKit, so the Live Activity adds no shared file
  and no membership edit (spec `2026-11-27-live-activity-design.md`). **The fourth version check is the activity's**:
  Apple Watch's small layout, `supplementalActivityFamilies`, is iOS 18's and the bundle's builder takes an `if` with
  no `else`, so the whole activity is iOS 18's — listed inside `if #available(iOS 18.0, *)`, as the control is.
  Settings draws its card from 18 only, and `LiveWater.Source.live()` reports Live Activities not allowed below it
- `CaffeineSheet` and `CaffeineLine` are app-only and stay out of every exception set, as is `SwitchRowTaps`, which left
  `SettingsView.swift` for a file of its own when the caffeine sheet's switch wanted it too. `Caffeine` lives in
  `DataManager.swift` and the cut-off in `ReminderPlan.swift`, both already in all three, so caffeine adds no shared file and no
  membership edit.
  `bolt.fill` and every control it uses exist on iOS 17, so it adds no version check
  (spec `2026-11-28-caffeine-design.md` D2)
- `VolumeUnit` lives in `DataManager.swift` and *Other* in `WaterLog.swift`, both already in all three, so 1.7 adds no
  shared file and no membership edit. The device's measurement system is iOS 16's and watchOS 9's, below both floors,
  so fluid ounces add no version check (spec `2026-12-15-release-1-7-design.md`)
- `StoreSample` — the store capture's seed — is app-only and DEBUG-only, its whole body inside
  `#if DEBUG`, and stays out of every exception set. `Tools/CaptureScreenshots.sh` and
  `Tools/CapturePairScreenshots.sh` drive the store capture; `CaptureWatchScreenshot.sh` is gone,
  folded into the second (`docs/superpowers/specs/2026-10-25-store-page-design.md`)
- `PremiumAccess`, `PremiumSet`, `PremiumStore` and `PaywallView` are app-only and stay out of every
  exception set. `WaterBuddyTests/WaterBuddy.storekit` is the local StoreKit configuration: a test
  resource, in no shipping bundle. The checked-in `WaterBuddy` scheme's Run action names it, so a
  run from Xcode buys from it and never from the App Store; an archive carries none
- A file importing a framework unavailable to iOS or watchOS must live outside all seven
  synchronized folders — `Tools/` at the repository root belongs to no target, which is why
  `GenerateAppIcon.swift` sits there and is run with `swift Tools/GenerateAppIcon.swift`

## Never ship workflow config
- **`CLAUDE.md` and `.claude/**` are never members of a build target.** They appear in the navigator
  for editing and nothing more. `docs/`, `tasks/` and `HISTORY.md` likewise
- They live at the repository root, outside every synchronized folder, so this holds by construction —
  keep it that way

## Signing
- **Four** signed targets, not two: `WaterBuddy`, `WaterBuddyWidgetExtension`, `WaterBuddyWatch`,
  `WaterBuddyWatchWidget`. Each carries its own file under `Entitlements/` —
  `WaterBuddy.entitlements`, `WaterBuddyWidgetExtension.entitlements`,
  `WaterBuddyWatch.entitlements`, `WaterBuddyWatchWidgetExtension.entitlements` — wired via
  `CODE_SIGN_ENTITLEMENTS` in **both** Debug and Release, each listing `group.sardor.WaterBuddy`
- The widget's and the two watch targets' files are byte-identical (re-verified by `shasum`); the app's
  differs by the HealthKit entitlement alone. Nothing enforces either. If one changes, check the other
  three by hand — and verify the built product with `codesign -d --entitlements - <path>`, because a
  missing entitlement degrades silently (rule `25-shared-storage`)
- The App Group is the only entitlement on the widget and both watch targets; the app's file also
  carries `com.apple.developer.healthkit` (rule `70-privacy`'s *HealthKit, for Apple Health*).
  `WatchConnectivity` itself needs **no** entitlement — the watch targets carry the identical single
  App Group entitlement as the phone side, nothing more

## Submission

Added 2026-09-02, when the project was first prepared for App Store Connect. None of this is visible
to the five-invocation gate — every item here fails at *upload*, after a successful archive.

- **Four `PrivacyInfo.xcprivacy` files, one per shipping bundle** — `WaterBuddy/`,
  `WaterBuddyWidget/`, `WaterBuddyWatch/`, `WaterBuddyWatchWidget/`. They are byte-identical, and
  each target's `PBXFileSystemSynchronizedRootGroup` gives membership with **no `project.pbxproj`
  edit at all** (verified: all four land in the built bundles). This is not optional paperwork —
  `UserDefaults` is a required-reason API, and Apple's wording is that since 1 May 2024 apps that do
  not declare their required-reason API use "aren't accepted by App Store Connect". A rejection, not
  a warning. All four bundles compile `DataManager.swift`, so all four need one; declaring only the
  two iOS bundles would still be rejected
- The declared reasons are **`1C8F.1`** (App Group-scoped access — `DataManager.sharedDefaults`
  resolving `group.sardor.WaterBuddy`) and **`CA92.1`** (app-scoped — the `.standard` fallback and
  the one-shot migration) for `UserDefaults`, and **`35F9.1`** for the system boot time (the time
  elapsed between events within the app — `AuroraClock` reads `ProcessInfo.systemUptime`, since
  stage 3b, `7368dec`; undeclared until 2026-10-24, and never uploaded undeclared).
  `NSPrivacyTracking` is `false` with both arrays empty, which is true by
  construction: no account, no server, no analytics, no networking import anywhere (rule
  `70-privacy`, rule `95-dependencies`). If a future change adds a required-reason API — the file
  timestamp, disk space and active-keyboard categories are the other likely ones, and `systemUptime`
  and `mach_absolute_time()` are the boot-time category — all four files change together, and
  `PrivacyManifestTests` changes with them: it reads the four **built** manifests, pins them
  byte-identical, and pins the declared categories and reasons exactly
- **`INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO`** on the app target's two configurations only.
  Extensions and the watch app inherit the containing app's declaration; do not duplicate it.
  Verified as `false` in the built `Info.plist`. Without it every upload stalls on a manual
  export-compliance questionnaire
- **The App ID `sardor.WaterBuddy` carries the HealthKit capability.** Automatic signing adds it when Xcode
  next signs for a device; check a distribution profile carries it before an archive, or the upload is
  refused for an entitlement the profile lacks
- **`INFOPLIST_KEY_NSHealthShareUsageDescription` on the app target's two configurations**, beside the
  update key, although the app asks to read nothing. App Store Connect refused 1.4 (5) without it
  (2026-11-07, "Missing purpose string in Info.plist"). Apple's check names the code's APIs or the
  entitlement, not what authorization asks for, and `HealthMirror` reads back WaterBuddy's own samples.
  `HealthPurposeTests` pins both keys in every language
- **`INFOPLIST_KEY_NSSupportsLiveActivities = YES` on the app target's two configurations** (1.5.2). Without it
  iOS refuses every start, and nothing says so on screen. The widget extension needs no key of its own, and the
  Live Activity no entitlement: it is never started or updated by push
- **The app icon is delivered inside the bundle, never uploaded separately.** App Store Connect has
  no icon upload field any more. The 1024² marketing icon comes out of the asset catalog, which is
  why `WaterBuddyWatch/Assets.xcassets/AppIcon.appiconset/Contents.json` must use the modern
  `universal` + **`"platform" : "watchos"`** single-size form. It carried `"idiom" :
  "watch-marketing"` until 2026-09-02, which compiles — silently, zero `actool` diagnostics — to a
  rendition whose idiom is `marketing` and **no watch launcher icon at all**. `"platform"` is
  load-bearing: omit it and `actool` emits no `Assets.car` whatsoever, again as a warning with exit
  code 0. Check with
  `xcrun assetutil --info <built>/WaterBuddyWatch.app/Assets.car | grep '"Idiom"'` → `watch`
- **Do not strip the alpha channel from the icon PNGs.** It looks like an ITMS-90717 risk and is
  not: every alpha byte in both marketing icons is already 255, and `actool` compiles a
  **byte-identical** `Assets.car` from RGB and RGBA sources (proven by sha256, both platforms). The
  compiled rendition is marked `Opaque: true` either way, because `Opaque` is derived from content
  rather than from the encoding. Stripping cannot change one byte of what is submitted
- **Alternate icons are generated like the primary** (set C). `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` on
  the app target's two configurations lists `AppIcon-Lagoon AppIcon-Dusk AppIcon-Midnight AppIcon-Bloom`; each set
  holds light, dark and tinted 1024² images from `Tools/GenerateAppIcon.swift`, beside an `IconPreview-*` image for
  the picker. Xcode writes `CFBundleAlternateIcons` into the generated Info.plist; never edit it. The watch has no
  alternate icons. Prove each alternate's three appearances from a TestFlight install before the release: a forum
  report says they do not survive distribution, and a simulator cannot say

## Localization
- `developmentRegion = en`, `knownRegions = (en, ru, uz, "es-419", Base)`, and
  `LOCALIZATION_PREFERS_STRING_CATALOGS = YES` at project level
- Adding a language means the catalogue in **all four** of `WaterBuddy/`, `WaterBuddyWidget/`,
  `WaterBuddyWatch/` and `WaterBuddyWatchWidget/`, plus `knownRegions`, plus `AppLanguage.selectable`
  (rule `70-privacy`)
- `WaterBuddy/AppShortcuts.xcstrings` is a fifth catalogue — Siri's phrases only, in `en`, `ru` and
  `es-419`, because Siri has no Uzbek (rule `70-privacy`)
- `WaterBuddy/InfoPlist.xcstrings` is a sixth catalogue — the Info.plist's two localised strings,
  `NSHealthUpdateUsageDescription`, which Health's sheet shows, and `NSHealthShareUsageDescription`, which
  App Store Connect demands (*Submission*) — in `en`, `ru`, `uz` and `es-419`
