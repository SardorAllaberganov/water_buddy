---
description: No network, no analytics, no account — and nothing on a lock screen the user did not consent to
globs: ["WaterBuddy/**/*.swift", "WaterBuddyWidget/**/*.swift", "Entitlements/**", "WaterBuddyWatch/**/*.swift", "WaterBuddyWatchWidget/**/*.swift"]
---

# Privacy

WaterBuddy has no account and no server. Everything it knows stays in one App Group on one device.
That is a property to defend, not a phase.

## Nothing leaves the device
- Import no networking, analytics or sensor framework: `URLSession`, `Network`, `CoreLocation`,
  `HealthKit` (one use, below — the phone only), `CloudKit`, `StoreKit` (two uses, below), `AdSupport`,
  `AppTrackingTransparency` — and no third-party SDK (rule `95-dependencies`). `FoundationModels` is
  permitted in one file, on the conditions below
- Keep `com.apple.security.application-groups` the only entitlement on every signed target but the app's,
  which also carries `com.apple.developer.healthkit` (*HealthKit, for Apple Health*, below). Adding any other
  capability requires a written justification in this file first
- Add no `NS*UsageDescription` key to any Info.plist but Apple Health's two, `NSHealthUpdateUsageDescription`
  and `NSHealthShareUsageDescription`, on the app target alone (*HealthKit, for Apple Health*, below).
  Notification authorization and Health's permission to write Water are the only two permissions this
  product ever asks for
- Two things leave on the user's own tap, each on the conditions below: the recap's image and the export file
- The app links its privacy policy for every user from Settings, and from the paywall beside the
  *Terms of Use*: `PaywallView.privacyPolicy`, the one spelling of the address, which Settings reads
  too. Both open Safari through `Link` on the user's tap; the app fetches no page itself. The policy's
  text is `PRIVACY.md`, published as `Tools/PrivacyPolicy.html` — they change together, and any change
  this file allows that the policy does not yet describe changes the policy first
  (`docs/superpowers/specs/2026-10-24-privacy-policy-design.md`)

## WatchConnectivity is a ruling, not an omission

The banned list names `URLSession`, `Network`, `CloudKit`, `HealthKit`. It does not name
`WatchConnectivity`, and that absence is not permission — this rule's bar is *"Adding any other
capability requires a written justification in this file first."* Here is the justification.

`WatchConnectivity` links two devices the same person owns and has personally paired. There is
no account, no server, no third party, and **no entitlement** — it is the only inter-device
transport in the Apple SDK that needs none. Nothing is transmitted that the user did not author
on one of the two devices. On that basis it is inside the principle "nothing leaves the device",
read as "nothing reaches anyone else", and it is permitted.

Three limits are conditions of the permission:
- **The system's transfer queue is outside the App Group.** A payload handed to
  `transferUserInfo` lives in a system daemon until the counterpart runs and **survives app
  termination**. `deleteLog(_:)` removes the row and does not cancel the transfer. The apply
  ledger is what makes a re-sent copy of a deleted serving a no-op rather than a resurrection —
  a privacy mechanism as much as a correctness one.
- **No wire field may reach a notification, or any surface outside the two apps' own screens —
  with three named carve-outs: the watch's own complication, on the watch's own face, the phone's own
  Lock Screen widget, on the phone's own Lock Screen, and the phone's Live Activity, on the user's
  switch.**
  `WaterBuddyWatchWidget/WaterBuddyWatchWidget.swift` renders today's figures, derived from the
  stored `WristMirror`, in three faces — circular, rectangular and corner — which are wire-derived
  values reaching a surface other than `WristView`'s own screen — but it is the exact precedent the
  phone side already permits for its own Home Screen widget (`WaterBuddyWidget`, drawing from
  `WaterSnapshot`, which is itself the phone's own non-screen surface for the identical class of
  state). The underlying protection is unchanged and still absolute: a notification remains
  forbidden on both devices, in both directions, with no carve-out of any kind, and the phone's Live
  Activity is held to its own section's terms (*The Live Activity, on the user's switch*, below) — this
  amendment only recognises that each device's own face-level complication was always meant to sit
  beside its device's own Home Screen widget as the one sanctioned "outside the app's own screen,
  inside the device's own ambient surfaces" reading, and the original wording simply never said so.
  The phone's Lock Screen widget joined it in
  `docs/superpowers/specs/2026-10-08-lock-screen-widget-design.md`: `currentWater` counts pours the
  watch authored, so the total it draws is wire-derived too, and it is held to the marking *The lock
  screen is a public surface* sets out. The week widget is a Home Screen widget, as the Hydration
  widget is: its totals count the watch's pours, as `currentWater` does, and it takes no carve-out
  of its own. Since the redesign's stage 7 the watch's faces carry the Lock Screen widget's marking:
  every figure `.privacySensitive()`, and a quiet form whenever `redactionReasons` contains
  `.privacy`
- **No third framework rides in behind it.** `CoreLocation` and `CloudKit` remain banned by name, and
  `HealthKit` is banned on the watch — the phone's one use, below, writes from the phone alone. A watch app
  is exactly where someone will propose all three.

Approved by the owner: `docs/superpowers/specs/2026-08-31-waterbuddy-watchos-design.md` §14 records
the explicit ruling ("§9's `70-privacy` amendment is approved as written") that made this text live
policy rather than a draft, closing that document's own §9.3.

## StoreKit, for the review request and for Premium

`StoreKit` stays banned outside two files in the app target. `HomeView.swift` imports it for
`@Environment(\.requestReview)` and nothing else. `PremiumStore.swift` imports it for Premium's
three products, `PremiumAccess.productIDs` — a monthly and a yearly subscription and a lifetime
purchase. iOS draws the rating request and the purchase sheet; Apple takes the payment and holds the
purchase under the user's own Apple Account; StoreKit verifies it on the device. The app sends
nothing anywhere — no figure, no identifier, no account, no receipt — and stores nothing about a
purchase: the paid state is read from StoreKit each time and kept in memory only. Neither use needs
an entitlement or a usage-description key.

Six limits are conditions of the permission:
- **Two files.** No other file imports `StoreKit` — no view, no widget or watch file, and not
  `DataManager.swift`, which compiles into all four targets. A view reads `PremiumStore` from the
  environment and is handed plain values. Only the unit tests may import `StoreKitTest`, and only
  against `WaterBuddyTests/WaterBuddy.storekit`, never the App Store
- **Named calls.** For the review request, `requestReview` alone. For Premium, `Product.products(for:)`
  and its purchase call, `Transaction.updates`, `Transaction.currentEntitlements`,
  `Product.price`, `Product.displayPrice` and `Product.priceFormatStyle` (the price shown, read back
  for the yearly's saving since 1.4.1, #162), `Product.SubscriptionInfo.isEligibleForIntroOffer`, `finish()`,
  `AppStore.sync()` and `AppStore.showManageSubscriptions(in:)`. No offer codes, promoted purchases,
  app account tokens or consumables until an amendment here names them. Settings' *Rate WaterBuddy* is
  a link, not a StoreKit call (*Three links*, below)
- **The review request's moment.** Asked at most once per app version, and only on Home, at one of two
  moments: after the user's own pour there reaches the day's goal, once the confetti lands; or, since 1.6,
  when Home next appears on a day whose goal another door reached — the widget, Siri, the control, a
  reminder's button, the Live Activity or the watch — once Home has stood the request's pause
  (`ReviewPrompt.pause`; spec `2026-12-14-after-the-competitor-report-design.md` §5.3). Never in the
  welcome, never over a sheet or the paywall, never from a button whose answer is the request, and never
  from the widget, Siri, the control, a reminder's button, the Live Activity, the watch or History
  themselves
- **The paywall's moment.** Shown only when the user opens it — Settings' *See Premium*, or a later
  item's own locked state — never at launch, never in the welcome, never after a pour, and never
  from the widget, Siri, the control, a reminder's button or the watch. A Release build offers it
  only while a set is on sale and the privacy policy link is set
  (`PaywallView.isOffered(arguments:)`)
- **Three links, on the user's own tap.** *Terms of Use* (Apple's standard licence) and *Privacy
  Policy* open in Safari, and *Rate WaterBuddy*, since 1.6, opens the App Store's page for writing a
  review of this app (spec `2026-12-14-after-the-competitor-report-design.md` §5.3). The app fetches none
  of them and learns nothing back. Settings carries the second and the third for every user, Premium or
  not (*Nothing leaves the device*)
- **What never moves behind it.** No way of logging, and nothing a free user can do today —
  *The Premium line*, `docs/ROADMAP.md` §1

## FoundationModels, for the insights

`FoundationModels` — Apple's on-device model — may reword the insights History's Insights draws
(roadmap 1.4.12, `docs/superpowers/specs/2026-10-23-insights-design.md`). It runs on the iPhone: no
server, no account, no third party, and no entitlement or usage-description key. The app decides what
the week says; the model only words it.

Six limits are conditions of the permission:
- **One file.** `InsightWriter.swift` alone imports `FoundationModels`, and reaches the model only
  through `InsightWriter.Source`. No view, no widget or watch file, not `DataManager.swift`
- **Apple's model on the phone, and nothing else.** `SystemLanguageModel.default` only — never
  `PrivateCloudComputeLanguageModel`, never another provider through the `LanguageModel` protocol
  (the owner's ruling, set aside as "a"). A second model needs an amendment here first
- **The app's own sentences in, nothing else.** The model is handed the English sentences
  `InsightCopy` writes for the page — what the page would draw anyway — and the suggested vessel's
  name, which since set C may be one the user typed. Never a `WaterLog`, a timestamp, the goal history, the streak or the user's language
- **Nothing it adds is shown.** Its note is drawn only when `InsightWriter.accepts(_:for:)` passes:
  every number in it one of the facts' own. Anything else is declined and the app's sentences stand
- **Kept in memory only.** A note lives for the run of the app and is written to neither store, and
  never reaches a notification, a widget, the watch, Siri or the control
- **It says who wrote it, and what it is not.** The footer names WaterBuddy or Apple's on-device model
  and says *Not medical advice*. The copy never names *Apple Intelligence* — an Apple mark is never part
  of a feature's name (the owner's ruling on #164) — and the paywall's row names no model at all

## HealthKit, for Apple Health

`HealthKit` may copy the user's servings into Apple Health on the iPhone (roadmap 1.3.3,
`docs/superpowers/specs/2026-10-29-apple-health-design.md`). Health is Apple's store on the device: no
server of ours, no account, no third party. Apple syncs it through iCloud only when the user has turned
that on, under Apple's terms. WaterBuddy's own log stays the source of truth.

Eight limits are conditions of the permission:
- **One file.** `HealthMirror.swift` alone imports `HealthKit`, and reaches it only through
  `HealthMirror.Source`. No view, no widget or watch file, not `DataManager.swift`
- **Write only, Water only.** Authorization asks to share `HKQuantityType(.dietaryWater)` and to read
  nothing. The only samples read back are WaterBuddy's own, which a write permission allows. A read of
  anything another source wrote, or any second type — 1.4.11's workouts among them — needs an amendment
  here first
- **Only on the user's tap.** Asked from Settings' *Apple Health* switch turning on, through
  `HealthMirror.enable()` — never at launch, never from the welcome, a widget, the watch, Siri, the control
  or a notification. A refusal leaves `healthEnabled` false
- **A copy, never a source.** Nothing read from Health reaches a figure, a widget, the watch, Siri, a
  notification or the recap. A sample carries a serving's amount, its instant, its id as the sync
  identifier, the version HealthKit needs to replace it and the mark that the user entered it, and nothing
  else: no goal, streak, language or device name
- **Never delete what this log did not hold.** A sample whose serving is gone is deleted only if the
  mirror saw that serving in the log during this run — a set of ids kept in memory, never stored — because
  HealthKit reads back an earlier install's samples and another iPhone's under the same source, and those
  are the user's
- **One entitlement, two keys.** `com.apple.developer.healthkit` on the app target alone, beside the App
  Group, and `NSHealthUpdateUsageDescription` and `NSHealthShareUsageDescription` — the exceptions above,
  each for this alone. The second asks for nothing: authorization still asks to read nothing. It is there
  because App Store Connect refused 1.4 (5) without it (2026-11-07), and its sentence says what is true:
  WaterBuddy reads back only the water it saved itself (the owner's ruling, the same day)
- **Turning it off deletes nothing.** It stops the writing; what is in Health is the user's, to keep or to
  delete — Settings › Privacy & Security › Health › WaterBuddy › *Data from "WaterBuddy"* (measured on
  iOS 27.0; the Health app's own list of apps did not show WaterBuddy there)
- **No diagnostic carries a sample.** A `#if DEBUG` line names the failing condition only (rule
  `75-diagnostics`)

## The recap's image, on the user's own tap

The monthly recap (roadmap 1.4.7, `docs/superpowers/specs/2026-10-24-monthly-recap-design.md`) may be
shared as an image. It leaves the phone the way a photo the user sends does: the system's share sheet,
on their tap, to a destination they choose. The app sends nothing on its own and learns nothing of where
it went.

Five limits are conditions of the permission:
- **One way out.** Only through the system share sheet, from *Share as an image* in the recap sheet —
  `ShareLink` in `RecapSheet.swift`. Never from the widget, the watch, Siri, the control, a
  notification or a reminder's button, and never without the tap
- **The card's figures, and nothing else.** The image is `RecapCard` rendered: the month's name, days
  on goal of days counted, a dot a day, the month's litres, the daily average and the change from the
  month before. Never the streak — the sheet draws the best streak beside the card, never on it (rule
  `20-state`) — and never a serving, a time of day or the goal
- **In memory only.** Rendered by `ImageRenderer` when the sheet appears, held in the sheet's state,
  written to no file and to neither store
- **No usage key.** *Add no `NS*UsageDescription` key* stands. iOS offers *Save Image* only to an app
  that carries `NSPhotoLibraryAddUsageDescription` (measured on iOS 27.0, 26.5 and 18.6, the spec's §4a),
  so the share sheet leaves Photos out on its own — never add the key to bring it back
- **Nothing recorded.** No completion handler, no count of shares, no diagnostic of the destination

## The export file, on the user's own tap

Premium may export every serving as a CSV file (roadmap 1.4.4,
`docs/superpowers/specs/2026-11-01-export-design.md`). It leaves the phone the way a document the user sends does:
the system's share sheet, on their tap, to a destination they choose. The app sends nothing on its own and learns
nothing of where it went.

Five limits are conditions of the permission:
- **One way out.** Only through the system share sheet, from *Share as a CSV file* in the export sheet — `ShareLink`
  in `ExportSheet.swift`. Never from the widget, the watch, Siri, the control, a notification or a reminder's button,
  and never without the tap
- **Four columns, and nothing else.** `date`, `time`, `amount_ml` and, since 1.5, `drink`, the drink as its fixed
  English word — `water`, `tea`, `coffee`, `juice`, `milk` or, since 1.7, `other` (spec
  `2026-11-27-other-drinks-design.md` R6) — the amount in millilitres whichever unit the app shows, and the
  headings fixed and in English in every
  language: a format, not copy. Never a serving's id, the goal, the streak, a total, a time zone, the language or
  the device's name
- **In memory only.** Built when the card is tapped, held in Settings' state, written to no file and to neither
  store. iOS may write the copy a destination asks for; the app does not
- **No usage key.** *Add no `NS*UsageDescription` key* stands. *Save to Files* needs none
- **Nothing recorded.** No completion handler, no count of exports, no diagnostic of the destination. The press's
  haptic is presentation state, gone with the sheet

## Themes, icons and vessels, on the device

Set C (spec `2026-11-22-set-c-design.md`) adds what a user chooses to see, and what they call their vessels.
Nothing leaves the device for it, nothing is asked, and no framework, entitlement or usage key is added.

Four limits hold:
- **Two keys, and the Watch's copy.** The chosen theme (`Key.theme`) and the vessels — each one's icon, amount
  and, for the user's own, the name they typed (`Key.vessels`) — are stored in the App Group. The theme and Home's
  three vessels' icons and names go to the user's own Watch in the mirror, as the language and the amounts do
  (*WatchConnectivity is a ruling, not an omission*)
- **A vessel's name is the user's own words.** It is drawn in the app and on the Watch, spoken by VoiceOver, and may
  reach Apple's on-device model as the suggested vessel's name (*FoundationModels, for the insights*). It never
  reaches a notification, a widget, Siri, Control Center, the export file or the recap's image, and no diagnostic
  carries it
- **The app icon is iOS's.** The app stores nothing about it and asks no permission to change it; iOS shows its own
  alert
- **The policy first.** `PRIVACY.md` and its page list the theme, the vessels and the Watch's copy of them before
  set C goes on sale

## The Live Activity, on the user's switch

The phone's Live Activity may show today on its Lock Screen and in its Dynamic Island (roadmap 1.5.2,
`docs/superpowers/specs/2026-11-27-live-activity-design.md`). The figures are the user's own, and it runs only
while they ask for it. iOS draws it, and by itself carries it further — StandBy, Apple Watch's Smart Stack,
CarPlay and the Mac's menu bar — with no server, no account and no push. Its total counts the watch's pours,
which is why it is a carve-out of *WatchConnectivity is a ruling, not an omission*, above.

Five limits are conditions of the permission:
- **On the user's switch.** Started only while Settings' *Live Activity* switch is on, and only by the app in
  the foreground; ended at once when the switch goes off, or when iOS reports WaterBuddy's Live Activities off.
  Never started from the welcome, a widget, the watch, Siri, the control or a notification
- **Three figures, and nothing else.** The percentage, today's total and the goal, and on its button the
  Glass's glyph. Never the streak, a serving, a drink, a reminder's time or a vessel's name
- **Marked, as the Lock Screen widget is.** Every figure `.privacySensitive()`, and every view draws the Lock
  Screen widget's quiet form whenever `redactionReasons` contains `.privacy`. Apple documents neither for a Live
  Activity, so the sure controls are the user's: the switch, iOS's per-app setting and *Allow Access When
  Locked › Live Activities*
- **No push.** Requested with no push type, so no APNs token is ever made; started, updated and ended by the
  app's own process alone. ActivityKit is imported by `LiveWater.swift` and `LiveWaterWidget.swift` alone
- **Its button says nothing back.** It logs the Glass, as the Siri phrase does, and runs without unlocking where
  iOS allows — `LiveActivityGlassIntent` is `.alwaysAllowed`, because logging water is harmless — and it is not
  discoverable: no Shortcuts action, no Siri, no Spotlight

## Caffeine, on the app's own screens

Premium may count the caffeine in the user's coffee and tea, set a daily limit and file a cut-off reminder (roadmap
1.5.4, `docs/superpowers/specs/2026-11-28-caffeine-design.md`). Nothing leaves the device for it, nothing is asked,
and no framework, entitlement or usage key is added.

Five limits hold:
- **Three settings, and nothing per serving.** The limit and the two strengths (`Key.caffeine`) and the cut-off's
  hour (`Key.caffeineCutoff`) are stored in the App Group. A serving's caffeine is worked out from its amount and
  its drink when drawn, and stored nowhere
- **Drawn in the app alone.** Home's line, History's line and rows, and the caffeine sheet. Never a notification's
  text, a widget, the Lock Screen widget, the Live Activity, the watch, Siri, Control Center, the recap, the export
  or anything handed to Apple's model for the insights
- **The cut-off says no figure.** Its title and line are fixed and digit-free in every language and both bundles,
  and the digit-free tests read them (*The lock screen is a public surface*, below)
- **Apple Health stays Water only**, and the export keeps its four columns: caffeine follows from the drink
- **The policy first.** `PRIVACY.md` and its page name the three settings and the cut-off before 1.5 goes on sale

## The unit, on the device

Fluid ounces (roadmap 1.7.1, `docs/superpowers/specs/2026-12-15-release-1-7-design.md`) add one setting. Nothing leaves
the device for it, nothing is asked, and no framework, entitlement or usage key is added.

Four limits hold:
- **One key, and the Watch's copy.** The unit the user chose (`Key.volumeUnit`) is stored in the App Group and goes to
  the user's own Watch in the mirror, as the language and the theme do (*WatchConnectivity is a ruling, not an
  omission*). Until the user chooses, the device's region decides; the region is read on the device and never stored
  or sent, only the unit it resolves to
- **A reading, never a record.** Every serving stays whole millilitres in the log, in Apple Health and in the export,
  whichever unit is shown
- **No new surface.** The unit changes how the app's screens, the widgets, the Live Activity, the Watch and Siri's
  answer draw and say a figure, and adds no figure to a notification, the control or Siri's *Log a Glass* reply
- **The policy first.** `PRIVACY.md` and its page name the unit, and *Other*'s word in the export, before 1.7 goes on
  sale

## The lock screen is a public surface
- Never put a water total, a goal, a serving size, a percentage, or **any digit** into a
  notification `title` or `body`. Compose a reminder only from the fixed, digit-free keys
- `theReminderCopyCarriesNoUserValues` asserts `!text.contains { $0.isNumber }` over
  `title + " " + body`. Never narrow it to a substring or key check
- Any new reminder string must be digit-free in **every** shipped language and in **both** bundles —
  extend the translated-copy test, never bypass it
- Request exactly `[.alert, .sound]`. Never add `.badge`, `.provisional`, `.criticalAlert`, or
  `.providesAppNotificationSettings`
- Never add an entitlement to unblock a feature: keep `interruptionLevel = .active` rather than
  `.timeSensitive`, and **state the resulting cost** — batched delivery in the Notification Summary —
  in the settings copy rather than hiding it
- Ask for authorization only in answer to the user's own tap asking for reminders: the `set` branch of
  the Settings toggle, or *Turn on reminders* on the welcome's last step. Never at launch, never
  when a screen or a step appears, never from a `.task`. Both taps run one implementation,
  `ReminderPermission.enable(on:using:)`
- Never store `remindersEnabled = true` on a refused authorization; set it from the grant result and
  clear it when the system state reads `.denied`
- Touch only identifiers carrying `ReminderPlan.identifierPrefix` (rule `80-notifications`)
- Siri's reply to *Log a Glass* is a public surface held to the same standard: one fixed, digit-free
  `IntentDialog`, no user value, in every shipped language — `theSiriReplyCarriesNoUserValues` asserts
  it as `theReminderCopyCarriesNoUserValues` does. `LogServingIntent.authenticationPolicy` is
  `.alwaysAllowed` on purpose: logging water on a locked phone is harmless, and the reply says nothing
- **Siri's answer to *Today's Water* may say the user's own figures** — today's total and what is
  left, in the user's unit — because the user asked for them, and only to someone the system has authenticated:
  `TodaysWaterIntent.authenticationPolicy` is `.requiresAuthentication`, so a locked iPhone asks for
  authentication before it answers. `theAnswerWaitsForAnUnlock` pins it. Never the streak. A figure
  in any other Siri reply, or this answer given without authentication, needs its own ruling here
  first
- **The phone's Lock Screen widget may show the user's own figures** — the percentage, today's
  total, the goal — because the user put it there, as the watch's complication may on the watch
  face; a notification may not, because it arrives unasked. In return, every view that draws a
  figure carries `.privacySensitive()`, and every shape draws a quiet form — the drop, an empty ring
  or bar, *Hydration* — whenever `redactionReasons` contains `.privacy`, so a user who turns off
  *Allow Access When Locked → Lock Screen Widgets* sees no figure until the phone unlocks, as iOS
  hides a notification's preview. The quiet form speaks no figure either: its elements carry their
  label alone, and its button says *Log Water*
- **StandBy is a locked-phone surface too.** The small Home Screen widget's figures — the vessel's
  percentage and its water — carry `.privacySensitive()`, and the vessel draws the Lock Screen
  widget's quiet form — an empty rim, no water, no figure — whenever `redactionReasons` contains
  `.privacy`, so iOS's own lock settings decide what a phone on a nightstand shows. On an unlocked
  Home Screen nothing is redacted
- Never add an entitlement to hide the Lock Screen widget harder. The Data Protection entitlement
  would hide every widget in the extension while locked and give it no runtime — the Home Screen
  widget would go blank in StandBy — and *Nothing leaves the device* already forbids a second
  entitlement without a written justification here
- **The control draws no figure.** `LogWaterControl` — in Control Center, in the Lock Screen's
  control slots and on the Action Button, all of them reachable on a locked iPhone — shows its title
  and the Glass's glyph only, so it needs no `.privacySensitive()` and no quiet form. Its press is
  allowed without unlocking — `OneTapPourIntent`, which it runs since 1.6, declares `.alwaysAllowed`, as
  `AddWaterIntent` and the Siri phrase do: logging water is harmless, and nothing is said back. What iOS
  does with that press on a locked iPhone, and before the first unlock after a restart, is proved only on a device. A figure added to
  the control later needs its own ruling here first
- **The reminder's button says nothing either.** *Log a Glass* carries no digit in any shipped
  language — the reminder copy's tests read it too — and its press says nothing back. It runs without
  unlocking, as the Siri phrase and the control do: the action is not `.authenticationRequired`,
  because logging water is harmless, and a reminder reaches Apple Watch exactly when the phone is
  locked. What iOS does with a press before the first unlock after a restart is proved only on a
  device (known issue #72)

## Diagnostics carry no user data
- A `#if DEBUG` diagnostic may name the failing condition and the App Group identifier only — never
  an amount, a goal, a timestamp, a log id, or a language code's surrounding user context
- Prefer returning a structured outcome the caller can act on over logging. `ReconcileOutcome` is the
  reporting channel for `reconcile`; do not add a `print` or `Logger` beside it (rule `75-diagnostics`)

## The user's data is theirs
- Delete a serving through `DataManager.deleteLog(_:)` — or `resetDailyProgress()` for today — never
  by writing the cache directly, and keep `resetDailyProgress()` scoped to today's rows only
- The welcome's goal calculator takes a weight, an activity level and, since 1.6, whether the weather is
  hot (spec `2026-12-14-after-the-competitor-report-design.md` §5.5), and keeps none of them: they live in
  `WelcomeView`'s state and are gone when it closes — never written to either store, never sent to
  the watch, never in a diagnostic. Only the goal the user then chooses is stored. Reading a weight
  from Apple Health is not this feature (`docs/ROADMAP.md` 1.3.3)

## Localization

- Route every user-facing string through `@Environment(\.strings)` and
  `bundle.localizedString(forKey:value:table:)`. No view, intent or notification composer may read
  `Bundle.main` for copy
- Write every literal as `Text("…", bundle: strings)`. Where an API has no bundle parameter
  (`Label(_:systemImage:)`, `Button(_:action:)`), use the closure form
- Inject `\.strings` and `\.locale` together at every root — never one without the other — and, since 1.7,
  `\.volumeUnit` beside them
- The widget takes its language from `entry.snapshot.language`, never `Bundle.main` or the device
  locale
- The watch takes its language from `WristMirror.languageCode`, through `WristModel.language`,
  injected at `WristRoot`. `nil` — the phone set to *Follow device* — and the time before the first
  mirror both resolve the watch's own `Bundle.main`. The faces draw in `WristMirror.languageCode`'s
  language, resolved by their provider; their `.description` is resolved by WidgetKit and follows the
  watch's system language
- The product ships exactly `en`, `ru`, `uz` and `es-419` — Latin American Spanish, since spec
  `2026-11-26-spanish-and-language-selector-design.md`. Never add a case to `AppLanguage.selectable` without
  shipping the matching translations in **all four** `Localizable.xcstrings` files, and keep
  `knownRegions` in step
- Keep the four catalogues separate — `WaterBuddy/`, `WaterBuddyWidget/`, `WaterBuddyWatch/` and
  `WaterBuddyWatchWidget/`. A string catalogue is not shareable through a `membershipExceptions` entry
- `WaterBuddy/AppShortcuts.xcstrings` holds Siri's phrases in English, Russian and Latin American Spanish
  — Siri has no Uzbek. It is the one catalogue exempt from shipping every language; the intent's own strings
  live in the app's `Localizable.xcstrings` in all four
- Every key in `sharedKeys` must resolve to the identical value in both bundles, in every language.
  Add any new widget-drawn or widget-filed string to it. The watch's copies of phone strings are held
  to the same standard: `LocalizationTests` compares them against the app bundle in every language
- Give every key an explicit `en` value so a real `en.lproj` is emitted, and keep the
  deliberately-English-only list short and argued
- Use positional format specifiers (`%1$d`, `%2$@`) in every key, never bare `%d`, and never drop or
  invent one in a translation — in each plural form and substitution as in a plain value
- A count beside a noun takes plural variations in every catalogue that holds the key: *one* and
  *other* in English; *one*, *few*, *many* and *other* in Russian, where *other* — reached only by
  a fraction — takes the genitive singular. Uzbek keeps one value, because Uzbek puts a noun after
  a number in the singular. Spanish takes *one* and *other*: its *many* reaches only whole millions,
  which no figure the app draws does
- Store "follow the device" as the **absence** of `Key.language`, never the string `"system"`, and
  reject `"system"` in `AppLanguage(code:)`
- Fall back to `.system` / `Bundle.main` for an unrecognised code, and say so only under `#if DEBUG`
- Name each language in its own script and untranslated (`English`, `Русский`, `O‘zbekcha`, `Español`);
  translate only *Follow device*. The language sheet's greetings are untranslated too (`AppLanguage.greeting`)
- Never read a `.xcstrings` file off disk with `#filePath` in a test — assert against the built
  bundle via `Bundle.main`, `PlugIns/WaterBuddyWidgetExtension.appex`, `Watch/WaterBuddyWatch.app`
  and its `PlugIns/WaterBuddyWatchWidget.appex`
- Keep `.configurationDisplayName` and `.description` bare static literals with no interpolation, and
  never name the serving amount there
