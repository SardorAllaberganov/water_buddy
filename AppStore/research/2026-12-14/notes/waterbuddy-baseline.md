# WaterBuddy baseline: features, prices, principles, roadmap and earlier research (release 1.5, as of 2026-12-14)

Scope and conventions. This is a local reading of the repository at
`/Users/sardorallaberganov/Desktop/Projects/MobileApps&Games/WaterBuddy`, branch `release/1.5`, HEAD `50d5d61`
("docs: record release 1.5 (10), submitted for review", 2026-11-29 15:49 +0500). Nothing in the repo is dated after
2026-11-29, except the untracked folder `AppStore/PPO/` (2026-12-03). Every link below is a path relative to that root,
with line numbers (L) or section names. The only network request was Apple's Lookup by numeric id
(`https://itunes.apple.com/lookup?id=6807675132&country=us`, run 2026-12-14). Where the docs and the code disagree, the
code wins, and the note says so. Volumes are millilitres throughout, as in the app.

**One docs-versus-reality gap to know first.** The repo's last record (2026-11-29) says 1.5 (10) is *Waiting for
Review*, to be released by hand ([AppStore/README.md §1 L50–55](AppStore/README.md); [README.md L283–285](README.md)).
Apple's Lookup on 2026-12-14 returns **version 1.5, `currentVersionReleaseDate` 2026-11-30T07:44:40Z**, so 1.5 is live
on the US store ([Apple Lookup](https://itunes.apple.com/lookup?id=6807675132&country=us)).

---

## 1. Every user-facing feature, by group, free or Premium, and the surfaces it reaches

### Takeaway
Every way of logging is free on every surface: the app, the Home Screen, StandBy, Lock Screen and week widgets, the
Control Center control and Action Button, the Live Activity, Siri, a reminder's *Log a Glass* button, and the Apple Watch
app. Five drinks are free and count in full toward the goal. Reminders, Apple Health (write-only), a 7-day history with
edits, a streak and goal confetti are free too. Premium sells five sets, which the code names `understand`, `coached`,
`portable`, `personal` and `mindful`. They cover the longer view and analysis, coaching on reminders, CSV export,
personalization and caffeine. Nothing social or gamified beyond a streak exists, and there is no iCloud, iPad or Mac app
and no fluid-ounce unit.

### Cited Findings

**The Premium sets as the code defines them** ([WaterBuddy/PremiumSet.swift L19–161](WaterBuddy/PremiumSet.swift)):

| Code name (roadmap name) | Features, in paywall order | On sale |
|---|---|---|
| `understand` (set A, "to understand") | `monthView` "Month view and full history", `patterns` "Your patterns", `insights` "Personal insights", `recap` "A monthly recap" | yes |
| `coached` (set B, "to be coached") | `schedule` "Your own reminder schedule", `pace` "A pace line", `onlyWhenBehind` "Reminders only when behind" | yes |
| `portable` (export, sold beside the sets) | `export` "Export your servings" | yes |
| `personal` (set C, "to make it theirs") | `themes` "Themes", `appIcons` "App icons", `vessels` "Your vessels" | yes |
| `mindful` (caffeine, a set of its own) | `caffeine` "Caffeine" | yes |

All five `isOnSale == true` ([PremiumSet.swift L150–158](WaterBuddy/PremiumSet.swift)). The roadmap's names for the
sets are in [docs/ROADMAP.md §5 L317–320](docs/ROADMAP.md). The paywall lines for each feature are at
[PremiumSet.swift L102–117](WaterBuddy/PremiumSet.swift); for example, themes is "Four new skies for the app, its widgets
and your Watch" and caffeine is "Counted from coffee and tea, with a limit and a cut-off". A single purchase unlocks all
sets: the IAP descriptions read "Every Premium extra, …" ([AppStore/README.md §5 L205–209](AppStore/README.md)).

**Surface key used below:** App = iPhone app · HSW = Home Screen widget, small or medium ("Hydration") · SB = StandBy
(small widget) · WkW = week widget · LSW = Lock Screen widget (ring, line, rectangle) · CC = Control Center control, also
in Lock Screen control slots and on the Action Button · LA = Live Activity (Lock Screen, Dynamic Island, Apple Watch Smart
Stack) · Siri · RB = reminder's *Log a Glass* button · Watch = watch app · Cx = watch complications.

#### Logging
| Feature | Tier | Surfaces | Source |
|---|---|---|---|
| Animated vessel on Home that fills; three quick-add vessels, Cup 150 / Glass 250 / Bottle 500 ml by default | Free | App | [DataManager.swift L59, L73](WaterBuddy/DataManager.swift); [AppStore/description.txt](AppStore/description.txt) "LOGGING" |
| Each of the three vessel amounts editable from 50 to 2,000 ml (raised to 2,000 for everyone in 1.4.2) | Free | App (Settings › serving sizes, welcome) | [VesselSliders.swift L36](WaterBuddy/VesselSliders.swift); the ServingsCard sliders are not gated, only the *Your vessels* row is ([SettingsView.swift L1561–1625](WaterBuddy/SettingsView.swift)); [README.md L277–278](README.md) |
| One-tap logging of "the Glass" (Home's middle vessel) as water | Free | HSW button, LSW rectangle button, CC, LA button, Siri, RB, Watch pour row | `Button(intent: AddWaterIntent(amount: serving))` [WaterBuddyWidget.swift L504](WaterBuddyWidget/WaterBuddyWidget.swift), [LockScreenWidget.swift L265](WaterBuddyWidget/LockScreenWidget.swift); `LiveActivityGlassIntent` [LiveWaterWidget.swift L298](WaterBuddyWidget/LiveWaterWidget.swift); [CLAUDE.md "Two front doors, one serving"](CLAUDE.md); [ROADMAP §1 L34–36](docs/ROADMAP.md) ("No way of logging is ever Premium") |
| Watch: Cup, Glass and Bottle pour buttons; works with the iPhone out of range and syncs when it is back. The watch app deliberately has no settings, goal editor, history or reminders | Free | Watch | [description.txt L17–18](AppStore/description.txt); [WristView.swift L5–9](WaterBuddyWatch/WristView.swift) |
| *Undo* the last pour, offered for 8 seconds (no time-out while VoiceOver runs) | Free | App (Home) | [HomeView.swift L17–28](WaterBuddy/HomeView.swift) (`UndoOffer.window = .seconds(8)`); [rule 65-accessibility "VoiceOver"](.claude/rules/65-accessibility.md) |
| Add a forgotten serving to today or any of the six days before it (History's `+`); edit amount, time or drink; delete | Free | App (History, Week mode) | [AppStore/review-notes.txt L9](AppStore/review-notes.txt); [description.txt "LOOKING BACK"](AppStore/description.txt); History's sheet menu is 50–1,000 ml by 50 ([HistoryView.swift L65–69](WaterBuddy/HistoryView.swift)) |
| Units: millilitres only. Grepping the Swift sources for `ounce`, `fluidOunces`, `oz`, `UnitVolume` or `imperial` finds only a word list in `InsightWriter.swift` L177 that screens the model's wording | n/a | all | code search, 2026-12-14; volumes are `Int` ml by rule ([rule 00-workspace "Values"](.claude/rules/00-workspace.md)) |

#### Drinks
| Feature | Tier | Surfaces | Source |
|---|---|---|---|
| Five drinks: water, tea, coffee, juice and milk. Chosen on Home before pouring and edited per serving in History; the choice resets to water when the app goes to the background or Home is left | Free (ROADMAP 1.5.1) | App only (Home row, History sheet) | [WaterLog.swift L82–83](WaterBuddy/WaterLog.swift); [HomeView.swift L306–311, L870–871](WaterBuddy/HomeView.swift); [rule 50-views "Composition"](.claude/rules/50-views.md) ("Home's drink is presentation state … water when the app opens") |
| Every drink counts in full toward the goal (no hydration factor), for every user | Free | all totals | [ROADMAP §6 1.5.1 L610–613](docs/ROADMAP.md); [rule 20-state](.claude/rules/20-state.md) ("Every drink counts in full, so no sum reads it") |
| The one-tap doors log water only: widget, Siri, control, Watch, reminder button, LA | n/a | HSW, LSW, CC, Siri, RB, Watch, LA | [ROADMAP §6 L611–613](docs/ROADMAP.md); a watch pour carries only an id, an amount and an instant, and is filed as water ([DataManager.swift L4577–4584, L1121](WaterBuddy/DataManager.swift)) |
| A non-water serving's drink is drawn on its row and spoken by VoiceOver ("Coffee, 150 millilitres") | Free | App | [rule 65-accessibility "VoiceOver"](.claude/rules/65-accessibility.md) |
| No custom or user-named drinks and no "other" drink; the set is fixed at five | n/a | n/a | [WaterLog.swift L82–83](WaterBuddy/WaterLog.swift) |
| Caffeine, counted from coffee and tea: see the *mindful* rows under Reminders and History | Premium (`mindful`) | App only | below |

#### Goal
| Feature | Tier | Surfaces | Source |
|---|---|---|---|
| Daily goal from 1,000 to 4,000 ml in 100 ml steps; default 2,000 ml | Free | App (welcome, Settings); the figure shows on every surface | [WelcomeView.swift L102–106](WaterBuddy/WelcomeView.swift); [DataManager.swift L42](WaterBuddy/DataManager.swift) |
| Goal calculator in the first-run welcome: weight (kg or lb, on a wheel) and one of three activity levels. It suggests 30 ml per kg plus 0, 350 or 700 ml, and keeps neither input | Free | App (welcome) | [GoalSuggestion.swift L13–35](WaterBuddy/GoalSuggestion.swift); [ROADMAP §3 1.2.3 L103–106](docs/ROADMAP.md); [rule 70-privacy "The user's data is theirs"](.claude/rules/70-privacy.md) |
| No weather-based goal (not planned) and no workout-raised goal (1.4.11, waiting) | n/a | n/a | [ROADMAP §9 L768–769, §5 1.4.11 L518–520](docs/ROADMAP.md) |
| Goal-reached celebration (confetti, haptic) | Free | App (Home) | [HomeView.swift L511](WaterBuddy/HomeView.swift); [rule 65-accessibility "Reduce Motion"](.claude/rules/65-accessibility.md) |

#### Reminders
| Feature | Tier | Surfaces | Source |
|---|---|---|---|
| *Smart reminders*, off until turned on. The standard grid fires every 2 h from 9:00 to 21:00 (seven slots). A slot is skipped if the user drank in the hour before it, and today's slots go quiet once the goal is reached | Free | notifications (phone; mirrored to the Watch by iOS) | [ReminderPlan.swift L151](WaterBuddy/ReminderPlan.swift); [rule 80-notifications "The plan is pure"](.claude/rules/80-notifications.md); [description.txt "REMINDERS THAT KNOW WHEN TO STOP"](AppStore/description.txt) |
| Reminder text is fixed and digit-free; interruption level `.active`, so iOS may batch reminders into the Notification Summary (disclosed in Settings) | Free | notifications | [rule 70-privacy "The lock screen is a public surface"](.claude/rules/70-privacy.md); [AI_CONTEXT known issue #2, L9329](docs/AI_CONTEXT.md) |
| *Log a Glass* action on every reminder, which logs without opening the app | Free | RB (phone; Watch built for, device-unproven) | [rule 80-notifications "The button"](.claude/rules/80-notifications.md); [CLAUDE.md "A reminder's *Log a Glass* is a fifth"](CLAUDE.md) |
| Notification permission asked only on the user's tap (Settings switch or the welcome's last step) | Free | App | [rule 80-notifications "Authorization"](.claude/rules/80-notifications.md) |
| Own schedule: first and last hour between 05:00 and 23:00, an interval of 1, 2 or 3 h, quiet weekdays | Premium (`coached`) | App (Settings › Schedule sheet); files notifications | [ReminderPlan.swift L151–158](WaterBuddy/ReminderPlan.swift); [ROADMAP §5 1.4.3 L399–401](docs/ROADMAP.md) |
| *Only when behind*: drops today's slots the user's drinking already covers | Premium (`coached`) | notifications | [ROADMAP §5 1.4.10 L496–499](docs/ROADMAP.md); [rule 80-notifications](.claude/rules/80-notifications.md) |
| Caffeine cut-off reminder: one a day at an hour from 10:00 to 20:00 (suggested 14:00). Needs *Smart reminders* on, takes the place of that hour's water slot, and carries no figure but does carry *Log a Glass* | Premium (`mindful`) | notifications | [DataManager.swift L4421–4423](WaterBuddy/DataManager.swift); [rule 80-notifications "The caffeine cut-off"](.claude/rules/80-notifications.md) |
| Lapse behaviour: what the user set keeps working and editing locks. A lapsed holder's cut-off stays filed, and Settings offers *Turn off the cut-off* | — | App | [ROADMAP §5 set B note L500–504](docs/ROADMAP.md); [rule 80-notifications "The caffeine cut-off"](.claude/rules/80-notifications.md) |

#### Widgets, Watch, Siri, Live Activity
| Feature | Tier | Detail | Source |
|---|---|---|---|
| Home Screen widget "Hydration", small and medium, with a pour button | Free | Logs the Glass; the small one works in StandBy and hides its figures when iOS redacts | [WaterBuddyWidget.swift L29–42, L504](WaterBuddyWidget/WaterBuddyWidget.swift); [rule 70-privacy "StandBy is a locked-phone surface too"](.claude/rules/70-privacy.md) |
| Week widget (medium) | Free | Last 7 days against the goal; a tap opens History; no button | [WeekWidget.swift L33–35](WaterBuddyWidget/WeekWidget.swift); [rule 40-widget "The week widget"](.claude/rules/40-widget.md) |
| Lock Screen widget: circular (ring), rectangular (with a pour button) and inline (line) | Free | Figures `.privacySensitive()` with a quiet form when locked | [LockScreenWidget.swift L42–44](WaterBuddyWidget/LockScreenWidget.swift); [rule 40-widget "The Lock Screen widget"](.claude/rules/40-widget.md) |
| Control Center control "Log Water", iOS 18+ | Free | Control Center, Lock Screen control slots and the Action Button; draws no figure; logs the Glass | [WaterBuddyWidgetBundle.swift](WaterBuddyWidget/WaterBuddyWidgetBundle.swift); [rule 40-widget "The Control Center control"](.claude/rules/40-widget.md) |
| Live Activity, iOS 18+, off until switched on in Settings | Free (ROADMAP 1.5.2) | Lock Screen and Dynamic Island (compact, minimal, expanded) plus Apple Watch Smart Stack (`supplementalActivityFamilies([.small])`). Shows the percentage, today's total and the goal, with a button that logs the Glass. Updated only when the app or one of its intents runs; no push or server | [LiveWaterWidget.swift L72, L298](WaterBuddyWidget/LiveWaterWidget.swift); [SettingsView.swift L147–148](WaterBuddy/SettingsView.swift) (inside `if #available(iOS 18.0, *)`, no Premium gate); [ROADMAP §6 1.5.2 L617–627](docs/ROADMAP.md); [rule 70-privacy "The Live Activity, on the user's switch"](.claude/rules/70-privacy.md) |
| Siri "Log water in WaterBuddy" (also "Add water in…", "Log a glass in…") | Free | Logs the Glass; fixed digit-free reply; works without unlocking | [WaterBuddyShortcuts.swift L29–35](WaterBuddy/WaterBuddyShortcuts.swift); [rule 70-privacy](.claude/rules/70-privacy.md) |
| Siri "How much water today in WaterBuddy" (also "How much water have I had in…", "Check my water in…") | Free | Answers today's total and what is left; asks for authentication on a locked iPhone | [WaterBuddyShortcuts.swift L39–45](WaterBuddy/WaterBuddyShortcuts.swift); [ROADMAP §4 1.3.4 L300–310](docs/ROADMAP.md) |
| Siri languages: English, Russian and Spanish; no Uzbek, because Siri has none | Free | — | [rule 15-project "Localization"](.claude/rules/15-project.md); [AppStore/review-notes.txt L19](AppStore/review-notes.txt) |
| Apple Watch app (watchOS 26+): pour row, vessel with percentage, synced over WatchConnectivity, shows the phone's theme and vessel names | Free | Watch | [CLAUDE.md target table](CLAUDE.md); [description.txt last line](AppStore/description.txt) |
| Watch complications: circular, rectangular and corner, display-only, redacted when watchOS asks | Free | Cx | [WaterBuddyWatchWidget.swift L82–86](WaterBuddyWatchWidget/WaterBuddyWatchWidget.swift); [ROADMAP §4 1.3.2 L246–272](docs/ROADMAP.md) |
| Theme reach: the app, Home Screen and week widgets, Watch app and Live Activity view; not the Lock Screen widget, the control or the watch faces | Premium themes only | — | [ROADMAP §5 set C L462–464](docs/ROADMAP.md); [rule 60-design-system "In the Live Activity"](.claude/rules/60-design-system.md) |

#### Apple Health and sync
| Feature | Tier | Detail | Source |
|---|---|---|---|
| Apple Health, off until switched on in Settings | Free (ROADMAP 1.3.3) | Write-only and Water-only: every drink is written as Water. Turning it on writes the whole history; edits and deletes are mirrored. Nothing is read from Health, and turning it off deletes nothing | [ROADMAP §4 1.3.3 L274–298](docs/ROADMAP.md); [rule 70-privacy "HealthKit, for Apple Health"](.claude/rules/70-privacy.md); [PRIVACY.md L82](PRIVACY.md) |
| iPhone ↔ Watch sync over WatchConnectivity (paired devices only) | Free | No account or server | [rule 70-privacy "WatchConnectivity is a ruling"](.claude/rules/70-privacy.md) |
| iCloud backup or sync: none. CloudKit is banned by name. Planned as 2.0.1, free or Premium undecided | — | History does not follow the user to a new phone; 2.0 is described as the release where "history survives a new phone" | [ROADMAP §7 L668–684](docs/ROADMAP.md) |
| Devices: iPhone and Apple Watch only. iPad dropped 2026-09-02 (`TARGETED_DEVICE_FAMILY = 1`); no Mac app. Requires iOS 17; the control and the Live Activity need iOS 18 | — | — | [rule 15-project "Targets and schemes"](.claude/rules/15-project.md); [description.txt last line](AppStore/description.txt) |

#### History and insights
| Feature | Tier | Detail | Source |
|---|---|---|---|
| History "Week": the last 7 days as bars against the goal, with average, best day and days met; each day's servings with times; a "When you drank" strip | Free | App; also the week widget | [DataManager.swift L90](WaterBuddy/DataManager.swift) (`historyWindow = 7`); the strip, [HistoryView.swift L2925–2945](WaterBuddy/HistoryView.swift); [description.txt L21–23](AppStore/description.txt); days met, [rule 65-accessibility "VoiceOver"](.claude/rules/65-accessibility.md) |
| History "Month": a calendar of goal days and the month's figures. Month mode's servings are read-only; adding and correcting stay in Week mode for everyone. A free user's servings are never hidden or deleted; only the longer view is gated | Premium (`understand`) | App | [HistoryView.swift L193–195, L1524](WaterBuddy/HistoryView.swift); [rule 50-views "Navigation"](.claude/rules/50-views.md); [ROADMAP §1 L36–38, §5 1.4.2 L383–392](docs/ROADMAP.md) |
| Patterns: when in the day the user drinks, weekdays against weekends, the usual first and last drink. Covers finished days of the month on screen, once 7 of them hold water | Premium (`understand`) | App | [DataManager.swift L3701](WaterBuddy/DataManager.swift); [ROADMAP §5 1.4.6 L422–431](docs/ROADMAP.md) |
| Insights: the last finished week against the week before, in the app's own sentences. On iOS 26+ with Apple's on-device model, in English only, the model may reword them. Appears once the week holds 4 days with water; labelled "Not medical advice" | Premium (`understand`) | App (History's third mode) | [DataManager.swift L3879, L3966](WaterBuddy/DataManager.swift); [rule 70-privacy "FoundationModels, for the insights"](.claude/rules/70-privacy.md); [ROADMAP §5 1.4.12 L522–541](docs/ROADMAP.md) |
| Monthly recap: a card for a finished month with water on 7 days, showing days on goal, a dot a day, litres, daily average and change from the month before. Shared as an image only on the user's tap; the best streak shows beside the card, never on the image | Premium (`understand`) | App; share sheet | [DataManager.swift L3480](WaterBuddy/DataManager.swift); [rule 70-privacy "The recap's image"](.claude/rules/70-privacy.md) |
| Export every serving as CSV with columns `date,time,amount_ml,drink` (fixed English headings), through the share sheet and held in memory | Premium (`portable`) | App (Settings) | [ServingsExport.swift L72](WaterBuddy/ServingsExport.swift); [rule 70-privacy "The export file"](.claude/rules/70-privacy.md) |
| Pace line on Home: *On track* or the ml behind, against the reminder schedule | Premium (`coached`) | App (Home) | [HomeView.swift L578–580](WaterBuddy/HomeView.swift) |
| Caffeine line: today's mg against the limit on Home and History, and the mg on a coffee or tea row. Limit defaults to 400 mg, set from 50 to 600 by 50. Strengths default to coffee 40 and tea 20 mg per 100 ml, adjustable 0–250 and 0–100 by 5. Over the limit is said in words. Drawn only, never notified; nothing about caffeine leaves the app's screens | Premium (`mindful`) | App only | [DataManager.swift L4401–4423](WaterBuddy/DataManager.swift); [HomeView.swift L584–586](WaterBuddy/HomeView.swift); [rule 70-privacy "Caffeine, on the app's own screens"](.claude/rules/70-privacy.md) |

#### Gamification and social
| Feature | Tier | Detail | Source |
|---|---|---|---|
| Day streak chip (flame) on Home: consecutive goal days, judged against the current goal; never leaves the app | Free (owner's choice, 2026-10-09) | App only | [HomeView.swift L444–473](WaterBuddy/HomeView.swift); [ROADMAP §5 1.4.1 L344](docs/ROADMAP.md); [rule 20-state](.claude/rules/20-state.md) ("streak … never leaves the app") |
| Confetti and haptic at the goal | Free | App | [HomeView.swift L511](WaterBuddy/HomeView.swift) |
| No characters, pets, plants, challenges, achievements or badges. A code search for achievement, challenge, leaderboard or character finds only unrelated hits | — | — | code search, 2026-12-14 |
| No friends, feeds or leaderboards; stated in the listing | — | — | [AppStore/description.txt "WHAT IT IS NOT"](AppStore/description.txt) |
| Rating request: after the user's own pour on Home reaches the goal on the **first** goal day (since 1.4.1; it was three days in a row), at most once per version | — | App | [DataManager.swift L1984–1990](WaterBuddy/DataManager.swift) (`reviewStreak = 1`); [README.md L275–277](README.md) |

#### Personalization
| Feature | Tier | Detail | Source |
|---|---|---|---|
| Aurora theme and the standard icon | Free | — | [AppStore/review-notes.txt L7](AppStore/review-notes.txt); [rule 50-views "Navigation"](.claude/rules/50-views.md) |
| Four more themes: Lagoon, Dusk, Midnight, Bloom | Premium (`personal`) | App, HSW, WkW, Watch app, LA | [DataManager.swift L2948–2949](WaterBuddy/DataManager.swift); [ROADMAP §5 set C L462–466](docs/ROADMAP.md) |
| Four alternate app icons, one per theme; iOS shows its own alert on change | Premium (`personal`) | Home Screen icon (phone only; the Watch has one icon) | [rule 15-project "Submission"](.claude/rules/15-project.md); [rule 60-design-system "App icons"](.claude/rules/60-design-system.md) |
| Vessel library: up to 9 extra vessels, each with a user-typed name, an amount (50–2,000 ml) and one of 7 icons (Cup, Mug, Bottle, Wine glass, Takeaway cup, Flask, Drop). Any vessel can stand on Home, including the middle slot every one-tap door logs. On lapse, Home's three stay and still log | Premium (`personal`) | App; the Watch shows names; the widget and control show the middle glyph | [DataManager.swift L3050](WaterBuddy/DataManager.swift); [WaterSurface.swift L235–259](WaterBuddy/WaterSurface.swift); [AppStore/review-notes.txt L7](AppStore/review-notes.txt); [ROADMAP §5 1.4.8 L456–460](docs/ROADMAP.md) |
| In-app language: English, Russian, Uzbek or Latin American Spanish, or *Follow device*. Widgets, reminders, the control and the Watch follow it | Free | all surfaces | [DataManager.swift L2800–2839](WaterBuddy/DataManager.swift); [whats-new.txt](AppStore/whats-new.txt) |
| Look and accessibility: a dark liquid-glass design over a moving aurora; VoiceOver, Dynamic Type, Reduce Motion, Reduce Transparency | Free | all | [description.txt "MADE TO LIVE WITH"](AppStore/description.txt); [rule 65-accessibility](.claude/rules/65-accessibility.md) |

#### Privacy
| Feature | Detail | Source |
|---|---|---|
| No account, sign-up, server, cloud, analytics, tracking, ads or third-party code | Zero third-party dependencies; no networking code | [description.txt "PRIVATE BY CONSTRUCTION"](AppStore/description.txt); [rule 95-dependencies](.claude/rules/95-dependencies.md); [PRIVACY.md L25–30, L201–211](PRIVACY.md) |
| App Store privacy label "Data Not Collected" | — | [AppStore/README.md §4 L196](AppStore/README.md); [PRIVACY.md L213–215](PRIVACY.md) |
| Data stays in one App Group on the iPhone and a separate local store on the Watch. The streak, month, patterns, insights, recap, pace and caffeine are computed when shown and stored nowhere. Premium state is never stored | — | [PRIVACY.md L43–80](PRIVACY.md) |
| What can leave: Watch sync, Apple Health if on, a recap image or CSV on the user's tap, Siri, StoreKit through Apple | — | [PRIVACY.md L90–160](PRIVACY.md) |
| Lock Screen widget, StandBy, watch faces and Live Activity hide their figures when iOS redacts; notifications never carry a figure | — | [rule 70-privacy](.claude/rules/70-privacy.md) |
| Privacy policy linked from Settings for every user, and from the paywall | — | [rule 70-privacy "Nothing leaves the device"](.claude/rules/70-privacy.md) |

### Inferences
- WaterBuddy's free tier covers every logging surface and five drinks free. Its Premium sells analysis, coaching,
  export, personalization and caffeine, not breadth of logging. The "Premium line" in Q3 is what holds this split.
- For comparisons with US competitors, three absences matter: no fluid ounces, no iCloud backup (history does not move
  to a new phone except as a CSV, which is Premium, or the Water copy in Apple Health), and no iPad or Mac app.
- Gamification is minimal: a streak and confetti. The 2026-11-20 research shows the most-rated rivals are gamified (Q6).

### Gaps
- Whether 1.5's free/Premium split behaves on a device. The Live Activity (#245), caffeine (#247) and VoiceOver reading a
  drink (#244) were walked only on a simulator ([AI_CONTEXT L13278–13320](docs/AI_CONTEXT.md)). No real purchase has been
  made on a device (#156).
- Whether History's serving sheet widens its 50–1,000 ml menu for a vessel above 1,000 ml was not checked. The code has a
  `sliderBounds(forAmount:vessels:)` for it ([rule 50-views "Composition"](.claude/rules/50-views.md)), which suggests it does.

---

## 2. Premium products, plans, US prices, trial terms and regional tiers

### Takeaway
Premium is one entitlement sold three ways: **$2.99 a month**, **$19.99 a year with a 1-week free trial for new
subscribers**, or **$39.99 once** for lifetime. All three have Family Sharing. The App Store Connect prices (recorded in
`AppStore/README.md` §5 and `prices-by-country.md`, read back from Connect on 2026-11-24) match the local StoreKit test
file for the US. Since 25 November 2026 three income tiers apply across 175 stores: full price, about 40 % off and about
70 % off. The yearly plan saves 43.5–45.0 % everywhere. There are no weekly plans, no offer codes and no consumables.

### Cited Findings
- **App Store Connect (the authoritative prices)**: `sardor.WaterBuddy.premium.yearly` is auto-renewable, 1 year, level
  1, $19.99, free trial 1 week for new subscribers. `…premium.monthly` is auto-renewable, 1 month, level 2, $2.99, no
  offer. `…premium.lifetime` is a non-consumable at $39.99. Display names *Premium Yearly / Monthly / Lifetime*. Family
  Sharing is on for all three, "and in Connect it cannot be turned off once saved"; all three went to review with 1.4 —
  [AppStore/README.md §5 L201–212](AppStore/README.md); [README.md L427](README.md);
  [AppStore/in-app-purchases.md](AppStore/in-app-purchases.md).
- **Local StoreKit test configuration** (`WaterBuddyTests/WaterBuddy.storekit`, parsed 2026-12-14): lifetime
  NonConsumable 39.99, family-shareable; group "WaterBuddy Premium" with yearly P1Y 19.99 (level 1, intro offer
  `paymentMode: free`, `subscriptionPeriod: P1W`) and monthly P1M 2.99 (level 2, no intro); storefront USA, locale
  en_US — [WaterBuddyTests/WaterBuddy.storekit](WaterBuddyTests/WaterBuddy.storekit). This file is the test configuration;
  the Connect figures above are the live ones, and the two agree for the US.
- Product IDs in code — [PremiumAccess.swift L25–31](WaterBuddy/PremiumAccess.swift). The app checks trial eligibility
  through StoreKit's `isEligibleForIntroOffer`, one of the calls the privacy rule names
  ([rule 70-privacy "StoreKit", *Named calls*](.claude/rules/70-privacy.md)). The button reads "Start Free Trial" (yearly
  with a trial), "Subscribe" (yearly without one, and monthly) or "Buy Lifetime"
  ([PremiumAccess.swift L289–291](WaterBuddy/PremiumAccess.swift)). The yearly's terms line reads "Free trial: %1$@. Then
  %2$@ is charged each year until you cancel. Cancel at least 24 hours before it renews, in your Apple Account settings."
  ([L275](WaterBuddy/PremiumAccess.swift); the monthly's at L269). The paywall computes the yearly's saving as
  `(1 − yearly ÷ (monthly × 12)) × 100` ([L140](WaterBuddy/PremiumAccess.swift)) and marks the yearly *Best value*
  ([L317](WaterBuddy/PremiumAccess.swift); [PaywallView.swift L452](WaterBuddy/PaywallView.swift)).
- Pricing policy: monthly, yearly and lifetime, with a free week on the yearly alone and **no weekly plans**. The monthly
  was added 2026-10-21 — [docs/ROADMAP.md §1 L24–27](docs/ROADMAP.md); "Charging to log, in any form, and weekly
  subscription plans" is listed as not planned in [§9 L765](docs/ROADMAP.md).
- **Regional tiers**, set in Connect 2026-11-24 and effective for the subscriptions from 25 Nov 2026 —
  [AppStore/README.md §5 L214–240](AppStore/README.md); [AppStore/prices-by-country.md](AppStore/prices-by-country.md):

  | Tier (number of stores) | Monthly | Yearly | Lifetime | Yearly saves |
  |---|---|---|---|---|
  | High income, full price (69) | $2.99 | $19.99 | $39.99 | 44.3 % |
  | Upper-middle income, about 40 % off (53) | $1.79 | $11.99 | $23.99 | 44.2 % |
  | Lower-middle and low income, about 70 % off (53) | $0.89 | $5.99 | $11.99 | 43.9 % |

  Sample stores from `prices-by-country.md`:

  | Store | Monthly | Yearly | Lifetime |
  |---|---|---|---|
  | United States | $2.99 | $19.99 | $39.99 |
  | United Kingdom | £2.99 | £19.99 | £39.99 |
  | Euro stores (e.g. Germany, France) | €2.99 | €19.99 | €44.99 |
  | Canada | CA$3.99 | CA$26.49 | CA$49.99 |
  | Australia | A$4.99 | A$33.49 | A$59.99 |
  | Japan | ¥500 | ¥3,380 | ¥6,000 |
  | Russia | ₽249 | ₽1,650 | ₽3,490 |
  | Mexico | MX$39 | MX$260 | MX$499 |
  | Brazil | R$12.90 | R$85.90 | R$149.90 |
  | Türkiye | ₺99.99 | ₺669 | ₺1,299.99 |
  | Indonesia | Rp39,000 | Rp260,000 | Rp499,000 |
  | Kazakhstan | ₸999 | ₸6,690 | ₸12,990 |
  | India | ₹99 | ₹659 | ₹1,199 |
  | Uzbekistan (billed in USD) | $0.99 | $6.59 | $12.99 |

  All 175 stores save 43.5–45.0 %. Where Connect's comparable yearly price missed 43–45 %, the yearly was set by hand: in 46
  tier stores and 42 high-income ones (29 down, the euro stores to €19.99, and 13 up), with existing subscribers kept at
  their price. In the 106 tier stores the lifetime was set by hand too, so Apple no longer adjusts it for tax or exchange
  rates — [prices-by-country.md L11–19](AppStore/prices-by-country.md); [AppStore/README.md §5 L232–237](AppStore/README.md).
- No promotional offers, offer codes, win-back offers, promoted purchases, consumables or tip jar. App Store Server
  Notifications are left empty because there is no server —
  [in-app-purchases.md "Leave alone"](AppStore/in-app-purchases.md);
  [rule 70-privacy "StoreKit, for the review request and for Premium" ("Named calls")](.claude/rules/70-privacy.md).
- When the paywall appears: only when the user opens it — from Settings' *See Premium*, a locked Premium row, or
  History's locked Month or Insights. Never at launch, in the welcome, after a pour, or from a widget, Siri, the control,
  a reminder or the Watch — [rule 70-privacy](.claude/rules/70-privacy.md);
  [AppStore/review-notes.txt L7](AppStore/review-notes.txt). The paywall copy includes "Logging water is free, always."
  and "New Premium features arrive in updates, included.", plus *Restore Purchases*, Terms of Use and Privacy Policy —
  [PaywallView.swift L204, L283, L582, L50–56](WaterBuddy/PaywallView.swift).
- Premium state is read from StoreKit at launch, on return to the foreground and on transaction updates, and kept in
  memory only. On lapse, "the extras go quiet; no serving, setting or figure is lost or hidden" —
  [rule 10-architecture "Premium is read, never stored"](.claude/rules/10-architecture.md);
  [ROADMAP §1 L37–38](docs/ROADMAP.md).

### Inferences
- The ratios are deliberate. In each tier's US-dollar prices the lifetime is 2.00× the yearly
  ([report.md L79–83](AppStore/research/2026-11-20/report.md)), and the yearly is kept near 0.557× twelve monthly payments
  ([prices-by-country.md L13–15](AppStore/prices-by-country.md)). The US yearly works out to about $1.67 a month. Local
  rounding bends the lifetime ratio in places; in the euro stores, for example, it is €44.99 against a €19.99 yearly.
- The 2026-11-20 report placed these prices against rivals (monthly $2.99–$4.99, yearly $14.99–$39.99, one-time
  $19.99–$29.99): "WaterBuddy's monthly price ties the cheapest serious plans, its yearly sits mid-pack and its lifetime is
  on the high side". It advised keeping the US prices, which are below the Health & Fitness medians of $9.99 a month and
  $39.94 a year. The one price it suggested testing, once traffic exists, is the lifetime: above Water Log's $29.99 and
  about four times the roughly $10 discounted lifetime Waterllama buyers praise
  ([report.md L89, L135](AppStore/research/2026-11-20/report.md)).

### Gaps
- Whether App Store Connect's Billing Grace Period is on is not recorded; it is "your choice" in
  [in-app-purchases.md](AppStore/in-app-purchases.md) (#161).
- No real purchase, restore or refund has been done on a device (#156, open) —
  [AppStore/README.md §1 L57–58](AppStore/README.md).
- No sales or conversion figures exist in the repo.

---

## 3. Product principles and rules that decide what may be built

### Takeaway
One promise governs the product: **"WaterBuddy never charges you to log water."** It is enforced by a three-line
*Premium line*: no way of logging is ever Premium; Premium reads only what the free app already stores, so a lapse loses
nothing; and everything is worked out on the device. The privacy rule (`.claude/rules/70-privacy.md`) admits each Apple
framework only under written conditions, for example HealthKit write-only and Water-only. It bans location, CloudKit and
networking, and allows nothing but fixed, digit-free text in notifications. The roadmap does not plan charging to log,
weekly plans, anything needing a server or account, or location and weather.

### Cited Findings
- **The pitch**: "WaterBuddy never charges you to log water. Premium sells extras — never logging." — [docs/ROADMAP.md §1
  "The goal, and the one promise" L19–27](docs/ROADMAP.md). It is repeated in the listing ("Logging water is always
  free", [description.txt](AppStore/description.txt); "Logging is always free: no ads, no account, no cloud",
  [promotional-text.txt](AppStore/promotional-text.txt)) and the paywall ("Logging water is free, always.",
  [PaywallView.swift L204](WaterBuddy/PaywallView.swift)).
- **Where the pitch came from**: a read-only scan on 2026-10-06 of about 430 recent US App Store reviews of six hydration
  apps put paying to log water first among complaints (about 65 mentions, across every competitor read). "The scan's
  figures are from that session's record; the scan itself is not in this repository" — [ROADMAP §1 L29–32](docs/ROADMAP.md).
  The owner's Notion project page, as quoted in the coordinator's brief, records the same: about 430 reviews of six
  apps, paying to log water the top complaint at about 65 mentions, which shaped the pitch; the scan was not kept.
- **The Premium line** (owner, 2026-10-21) — [ROADMAP §1 L34–39](docs/ROADMAP.md):
  1. "No way of logging is ever Premium" — the app's row, the widget, the Watch, Siri, Control Center, the reminder's
     *Log a Glass*, and every drink type 1.5.1 adds.
  2. "Premium reads only what the free app already stores. When a subscription lapses the extras go quiet; no serving,
     setting or figure is lost or hidden."
  3. "Everything is worked out on the device — no server, no account, no location."
- A related test, applied to drinks: "nothing that changes the day's total or how a day is judged can sit behind
  Premium" — [report.md L159](AppStore/research/2026-11-20/report.md). The roadmap made it binding for 1.5.1: a drink's
  share of water is "decided here, for every user, never as a Premium extra" — [ROADMAP §6 L607–609](docs/ROADMAP.md).
- **Not planned** — [ROADMAP §9 L763–769](docs/ROADMAP.md): "Charging to log, in any form, and weekly subscription
  plans"; "Anything that needs a server or an account" (StoreKit and iCloud are the only two Apple services the roadmap
  brings in); "Location and weather. A goal that follows the weather needs the network and location, both outside the
  product's privacy shape."
- **Privacy rules** ([.claude/rules/70-privacy.md](.claude/rules/70-privacy.md)), by section:
  - *Nothing leaves the device*: no networking, analytics or sensor framework — `URLSession`, `Network`, `CoreLocation`,
    `HealthKit` (one use), `CloudKit`, `StoreKit` (two uses), `AdSupport`, `AppTrackingTransparency` — and no third-party
    SDK. The App Group is the only entitlement apart from the app's HealthKit. No usage-description key except Apple
    Health's two. Only two things leave on the user's own tap: the recap image and the export file.
  - *WatchConnectivity is a ruling*: allowed between the user's own paired devices. "CoreLocation and CloudKit remain
    banned by name, and HealthKit is banned on the watch."
  - *StoreKit*: two files only. The rating request comes only after the user's own Home pour reaches the goal, once per
    version. The paywall opens only when the user opens it. No offer codes, promoted purchases or consumables "until an
    amendment here names them". "What never moves behind it. No way of logging, and nothing a free user can do today."
  - *FoundationModels, for the insights*: one file, `SystemLanguageModel.default` only (no Private Cloud Compute or other
    provider). The model is handed the app's own sentences only; its note is drawn only if it adds no figure; it is kept
    in memory; it never names *Apple Intelligence*.
  - *HealthKit, for Apple Health*: "Write only, Water only … A read of anything another source wrote, or any second type
    — 1.4.11's workouts among them — needs an amendment here first." It is asked only from the Settings switch, is a copy
    and never a source, and turning it off deletes nothing.
  - *The Live Activity, on the user's switch*: three figures only (percentage, total, goal); "No push"; never started
    from the welcome, a widget, the Watch, Siri, the control or a notification.
  - *Caffeine, on the app's own screens*: three settings stored and nothing per serving; drawn in the app alone, never in
    a notification's text, a widget, the Live Activity, the Watch, Siri, the recap, the export or Apple's model. "Apple
    Health stays Water only".
  - *The lock screen is a public surface*: never a total, goal, serving, percentage or "any digit" in a notification
    title or body. Authorization is `[.alert, .sound]` only. No `.timeSensitive` and no new entitlement; the cost is
    stated in Settings. Siri may answer with figures only after authentication.
  - *Themes, icons and vessels, on the device*: a user's vessel name never reaches a notification, widget, Siri, Control
    Center, the export or the recap.
- **No third-party dependencies**: "WaterBuddy has zero third-party dependencies"; adding one is the owner's decision,
  argued in writing — [rule 95-dependencies](.claude/rules/95-dependencies.md).
- **Rule changes need the owner's written approval before code**; the roadmap lists them per item —
  [ROADMAP §8 L686–705](docs/ROADMAP.md) and "Authority" L9–11.
- **Social**: "No friends, no feeds, no leaderboards" is stated in the listing's *WHAT IT IS NOT*
  ([description.txt](AppStore/description.txt)). No rule file names social features; a search of `.claude/rules/`,
  ROADMAP, PRIVACY.md and the 1.5 spec for "leaderboard", "friends", "social" or "feed" returned nothing.
- **Medical**: "It is not a medical app and makes no health claims" ([description.txt](AppStore/description.txt));
  insights say "Not medical advice" ([rule 70-privacy](.claude/rules/70-privacy.md)); caffeine figures are "general
  averages, not medical advice" ([review-notes.txt L5](AppStore/review-notes.txt)). Age rating is 4+, answered on "no
  medical or treatment advice" ([AppStore/README.md §4 L194](AppStore/README.md)).
- **Platform floor**: iPhone and Apple Watch only; iPad dropped on 2026-09-02 —
  [rule 15-project](.claude/rules/15-project.md).

### Inferences
- Any competitor feature that needs a server, an account, the network or location is out of bounds without changing the
  privacy rule and the pitch. That covers social and community features, cloud sync (until 2.0.1), weather goals,
  smart-bottle or Fitbit sharing, and push-updated Live Activities.
- Any feature that changes the day's total or a day's judgement must be free, which rules out a paid hydration factor.
  Any Premium setting must keep working, or at least lose nothing, on a lapse.

### Gaps
- The social exclusion rests on listing copy and the no-server rule, not on a named rule. Whether the owner would consider
  on-device or share-sheet social features is not recorded.

---

## 4. Roadmap: shipped by release, planned next, not planned, and open issues a user would notice

### Takeaway
1.0 launched on 2026-09-04 and 1.1 followed (live by 2026-10-28). The roadmap's releases 1.2 (redesign) and 1.3 (every
surface, Apple Health, Siri's question) never shipped on their own; they went out inside **1.4** (live 2026-11-13) with
Premium sets A and B and export. 1.4.1 (2026-11-22) rewrote the listing and fixed pricing. 1.4.2 (2026-11-26) added set
C. **1.5** (submitted 2026-11-29, live 2026-11-30 per Apple) added free drinks, the free Live Activity, Premium caffeine
and Latin American Spanish. Next on paper: 1.5.3 (more languages), 1.4.11 (workout goal, waiting) and 2.0.1 (iCloud
backup and sync, free or Premium undecided). Open issues a user might notice: a Home Screen widget pour reaches the Watch,
and a widget or control pour reaches the Live Activity, only when the app next runs; and reminders may be batched by the
Notification Summary.

### Cited Findings

**Shipped, by version**

| Version (build) | Date | What it carried | Source |
|---|---|---|---|
| 1.0 | first release 2026-09-04 | The first version; its contents are not itemized in the docs read for this note. 1.0 (1) was "the approved version" when a later 1.0 upload was refused on 2026-10-08 | [Apple Lookup](https://itunes.apple.com/lookup?id=6807675132&country=us) `releaseDate`; [report.md L9](AppStore/research/2026-11-20/report.md); [docs/AI_CONTEXT.md L6924](docs/AI_CONTEXT.md) |
| 1.1 (3) | submitted 2026-10-09; owner ruled "1.1 is live" on 2026-10-28 | The "first list": skip a reminder within an hour of a drink; keep the complication current; add or fix a serving at an earlier time or day; Siri "Log a Glass" phrase; today's water on the Lock Screen; Log the Glass from Control Center | [ROADMAP §2 L43–55](docs/ROADMAP.md); [HISTORY.md L13503–13508](HISTORY.md) |
| 1.4 (6) | live 2026-11-13 | "Everything since 1.1": the redesign (roadmap 1.2: new look, Settings, welcome with goal calculator, *Log a Glass* on reminders, rating prompt, Russian plurals); every surface (roadmap 1.3: widget redesign plus StandBy and week widget, Watch redesign plus rectangular and corner complications, Apple Health, Siri "how much today?"); Premium set A (month, patterns, insights, recap), set B (schedule, pace, only when behind), export; the "One finish" motion pass | [README.md L273–276](README.md); [ROADMAP §5 L564–592](docs/ROADMAP.md) (1.4 (6) submitted 2026-11-13 evening, L588–592); Lookup on 2026-11-20 showed 1.4 released 2026-11-13 ([report.md L9](AppStore/research/2026-11-20/report.md)) |
| 1.4.1 (7) | live 2026-11-22 06:21 | Yearly-saving display fix for decimal-comma regions (#162); rating request on the first goal day; new name, subtitle and keywords; English (U.K.) and Russian listings; reordered screenshots | [README.md L275–277, L594](README.md); [AppStore/README.md §2 L83–86](AppStore/README.md) |
| price tiers | set 2026-11-24 (subscriptions from 25 Nov) | Three income tiers in Connect, no build needed | [AppStore/README.md §5](AppStore/README.md) |
| 1.4.2 (8) | approved 2026-11-26 21:47, released by hand 22:26 | Set C: four themes, an app icon for each, the vessel library; quick-add vessels up to 2,000 ml for everyone; Spanish (Mexico) store page | [README.md L277–279](README.md); [ROADMAP §5 L483–490](docs/ROADMAP.md) |
| 1.4.3 (9) | uploaded 2026-11-27, never submitted | Folded into 1.5 | [AppStore/README.md §1 L21–25](AppStore/README.md) |
| **1.5 (10)** | submitted 2026-11-29 14:02:33, manual release; **Apple shows it released 2026-11-30T07:44:40Z** | 1.5.1 other drinks (free), 1.5.2 Live Activity (free), 1.5.4 caffeine (Premium `mindful`), and 1.5.3's first language, Latin American Spanish (`es-419`), with Settings' new *Language* sheet | [ROADMAP §6 L594–666](docs/ROADMAP.md); [AppStore/README.md §1 L50–55](AppStore/README.md); [Apple Lookup](https://itunes.apple.com/lookup?id=6807675132&country=us) |

**Planned next, by item number**
- **1.5.3, new languages**: more storefronts in their own language. Each language needs all four string catalogues, the
  listing, the header phrase and `knownRegions`. The next one waits "until Spanish has had time on the store", because
  caffeine was chosen over a fifth language on 2026-11-28 — [ROADMAP §6 L631–645, L653–654](docs/ROADMAP.md).
- **1.4.11, workout-aware goal** (Premium): a workout recorded in Apple Health raises that day's goal; no location and no
  weather. It waits until Health also *reads*, which needs rule amendments (`70-privacy`, `15-project`) —
  [ROADMAP §5 L518–520, §8 L703](docs/ROADMAP.md). It is still waiting ([L502–503, L512, L516](docs/ROADMAP.md)).
- **2.0.1, iCloud backup and sync**, Large, "Free / Premium: open". History would survive a new phone and stay in step
  across devices. It needs CloudKit (banned by name), new entitlements, model changes (`WaterLog`'s properties need
  defaults) and a second way into the store — [ROADMAP §7 L668–684](docs/ROADMAP.md).
- Owner checks still open from 1.4 and 1.4.2: one real purchase (#156), each alternate icon from TestFlight (#237), and
  the walk in each theme (#236). Step 11 of 1.5 (TestFlight checks of Spanish, the Live Activity, the caffeine cut-off,
  VoiceOver reading a drink) is the owner's, "before you press *Release*" — [AppStore/README.md §1 L43–59](AppStore/README.md).

**Not planned** — [ROADMAP §9 L763–769](docs/ROADMAP.md): charging to log in any form and weekly plans; anything that
needs a server or account; location and weather.

**Open known issues a user could notice** (from [docs/AI_CONTEXT.md "Known issues / tech debt", L9251–13320](docs/AI_CONTEXT.md);
open means not struck through, as of 2026-11-29):
- **#2** (L9329): reminders are `.active`, so iOS may batch them in the Notification Summary. Time-sensitive delivery
  would need an entitlement the privacy rule forbids; the cost is stated in Settings.
- **#53** (L10209): a drink logged from the phone's Home Screen widget reaches the Watch only when the phone app next comes
  forward. The likely cause is that `WCSession` is not available in app extensions.
- **#54** (L10217): a complication added mid-day shows the Watch's last-heard figures until the next change. A phone clock
  set behind real time can stall the Watch.
- **#74** (L10471): with the app open, a Control Center or Action Button press may leave Home's total stale until the
  next activation or tab switch. No serving is lost.
- **#246** (L13304): a pour from a widget's button or the control reaches the Live Activity only when the app next runs.
  The Lock Screen widget shows it at once. Only a server push would close the gap, and the privacy rule rules that out.
- **#98** (L11110): a time-zone change that does not change the date leaves Home's date behind until the next foreground
  or tab change (found by reading).
- **#93** (L11021): deleting a serving after the store has become unreadable crashes the app. Seen only in a test.
- **#243** (L13278): on a 375 × 667 pt iPhone (SE size) at the default text size, Home scrolls since the drinks row was
  added; the vessel's captions sit under the tab bar until scrolled.
- **#112** (L11599): one tab caption reads 4.01:1, under the 4.5:1 contrast floor. Seen on a 375 × 667 pt phone at
  Accessibility XXXL on iOS 26.5.
- **#219** (L13029): the recap sheet's first opening costs 0.5–0.8 s once.
- **#170, #175, #179, #185, #207, #210**: the Russian and Uzbek wording of Premium's month view, patterns, insights,
  recap, set B and export are "drafts" awaiting the owner's sweep.
- Device proofs still owed: Live Activity (#245), caffeine (#247), VoiceOver reading a drink (#244), alternate icon forms
  (#237), Lock Screen widget and control on hardware (#70, #75), a press before first unlock after restart (#72).

### Inferences
- The docs' "1.5 Waiting for Review" is stale. Apple's Lookup shows 1.5 live since 2026-11-30, and its live release
  notes match `AppStore/whats-new.txt`.
- By ROADMAP numbering every 1.4 and 1.5 item has shipped except 1.4.11, and 1.5.3 continues one language at a time.
  The largest remaining gap against rivals is iCloud (2.0.1), which is the most expensive item in the roadmap.

### Gaps
- What 1.0 contained, item by item, is not summarized in the docs read here. Only that it shipped 2026-09-04 (Apple's
  Lookup) and that 1.0 (1) was the approved version ([docs/AI_CONTEXT.md L6924](docs/AI_CONTEXT.md)).
- The exact release date of 1.1 is not recorded; only that it was live by 2026-10-28.
- No record after 2026-11-29 of the TestFlight checks (step 11) or of who pressed *Release* for 1.5.

---

## 5. App Store presence: listing per language, ratings, and the product-page test

### Takeaway
On 2026-12-14 the live US listing is "Water Tracker - WaterBuddy", version 1.5, with **0 ratings (average 0)**, 99 days
after its 2026-09-04 launch. It has four listing languages: en-US, en-GB, Russian, and Spanish (Mexico), which is also
read in the US. The keyword research of 2026-11-20, -23 and -29 found WaterBuddy outside the top 50 on every term
measured. A three-screenshot Product Page Optimization treatment ("2026-12 Treatment A": `1-one-tap`, `2-widgets`,
`3-free`) was added on 2026-12-03. Its text and status are recorded nowhere in the repo.

### Cited Findings
- **Apple Lookup, US, by id 6807675132, 2026-12-14**: trackName "Water Tracker - WaterBuddy";
  version 1.5; currentVersionReleaseDate 2026-11-30T07:44:40Z; releaseDate 2026-09-04; **userRatingCount 0,
  averageUserRating 0** (current version 0/0); genres Health & Fitness, Lifestyle; Free; languages EN, RU, ES, UZ;
  minimumOsVersion 17.0; 4+; 18,793,472 bytes; release notes the same as `AppStore/whats-new.txt`; bundle `sardor.WaterBuddy` —
  [Apple Lookup](https://itunes.apple.com/lookup?id=6807675132&country=us). The id appears in
  [report.md L5, L9](AppStore/research/2026-11-20/report.md) and [research/2026-11-29/terms.md](AppStore/research/2026-11-29/terms.md).
- On 2026-11-20 the count was also 0 in all eight storefronts measured (US, UK, Canada, Australia, Germany, Russia,
  Uzbekistan, Kazakhstan), 77 days after launch — [report.md L5, L9](AppStore/research/2026-11-20/report.md).
- **Listing fields** (each `.txt` file is exactly what is pasted; counts are from `VerifyListing.sh` on 2026-11-29) —
  [AppStore/README.md §2, §6](AppStore/README.md):

  | Field | en-US (`AppStore/`) | en-GB (`en-GB/`) | Russian (`ru/`) | Spanish (Mexico) (`es-MX/`) |
  |---|---|---|---|---|
  | Name | Water Tracker - WaterBuddy | Water Tracker: WaterBuddy | Трекер воды — WaterBuddy | Beber Agua - WaterBuddy |
  | Subtitle | Stay Hydrated: Reminder Widget | Stay Hydrated: Reminder Widget | Напоминание пить воду, баланс | Recordatorio y contador diario |
  | Keywords | drink,hydration,intake,watch,daily,diary,log,fluid,caffeine,coffee,tea,h2o,goal,bottle,counter,cup | drink,hydration,intake,watch,daily,diary,log,fluid,caffeine,coffee,tea,hydro,goal,bottle,drinking | водный,норма,питья,виджет,часы,учет,кофе,кофеина,вода | alarm,schedule,health,offline,hydro,tomar,hidratacion,cafeina,cafe,vaso,meta,salud,alarma,botella |
  | Promotional text | "One tap logs a glass from your widget, Lock Screen, Control Center or Apple Watch. Logging is always free: no ads, no account, no cloud." | same | Russian equivalent (168 chars) | Spanish equivalent (168 chars) |

- **Description (en-US, 3,942 chars; en-GB identical)** — [AppStore/description.txt](AppStore/description.txt). Its
  sections are LOGGING; WITHOUT OPENING THE APP; APPLE WATCH; LOOKING BACK; REMINDERS THAT KNOW WHEN TO STOP; APPLE HEALTH;
  WATERBUDDY PREMIUM (ten bullets: month view, patterns, insights, recap, schedule, pace and only-when-behind, export,
  caffeine, four themes with icons, own vessels); PRIVATE BY CONSTRUCTION; MADE TO LIVE WITH; WHAT IT IS NOT ("No friends,
  no feeds, no leaderboards. What you drink, and nothing else."). It opens: "One tap logs a glass - from your Home
  Screen, your Lock Screen, Control Center or your Apple Watch - and you watch it fill. No account, no server, nothing to
  sign up for." The Russian ([ru/description.txt](AppStore/ru/description.txt)) and Spanish
  ([es-MX/description.txt](AppStore/es-MX/description.txt), 3,999 chars) versions mirror the structure. The Spanish
  one quotes Siri's Spanish phrases ("Registra agua en WaterBuddy") and says "También en inglés y ruso"
  ([es-MX/description.txt L14](AppStore/es-MX/description.txt)).
- **What's New (1.5)**: drinks, the Live Activity, Premium caffeine, Spanish, and the Language row; Spanish (Mexico) leads
  with Spanish — [AppStore/whats-new.txt](AppStore/whats-new.txt); [es-MX/whats-new.txt](AppStore/es-MX/whats-new.txt).
- **Other fields**: category Health & Fitness (Lifestyle secondary); age 4+; Free with in-app purchases; App Privacy
  "Data Not Collected"; Terms are Apple's standard EULA; Support URL
  `https://sardorallaberganov.github.io/waterbuddy/support/` — [AppStore/README.md §2, §4](AppStore/README.md).
- **Screenshots (live set, 1.5)**: ten iPhone shots, English in every language. Shots 1–5 show the free core and 6–10
  Premium (tagged *Premium*). Only the first three show in search results. Plus one Watch shot and a looping 8 s
  product-page header video ("One tap. Watch it fill.") — [AppStore/README.md §3 L100–135](AppStore/README.md):

  | # | Headline |
  |---|---|
  | 1 | One tap. Watch it fill. |
  | 2 | Log without opening the app |
  | 3 | Right on your Lock Screen (with the Live Activity) |
  | 4 | Your week, day by day |
  | 5 | Set your own serving sizes |
  | 6 | Reminders on your hours |
  | 7 | A whole month on one page |
  | 8 | Insights from your own week |
  | 9 | Make it yours |
  | 10 | Share your month |

- **Search ranks**:
  - 2026-11-20: outside the top 50 on all 42 English searches in the US, UK, Canada and Australia. The best non-brand rank
    was #86 of 187 for "hydration watch", and the app matched no Russian search —
    [report.md L5, L25](AppStore/research/2026-11-20/report.md).
  - 2026-11-23: in no top 50 for any of 21 Spanish and US searches —
    [research/2026-11-23/spanish-mexico.md](AppStore/research/2026-11-23/spanish-mexico.md).
  - 2026-11-29: ">50" on all 28 English coffee, caffeine, drink and Live Activity terms (US and GB), all 13 Russian and
    all 13 Mexican Spanish terms. Leaders included HiCoffee (851 ratings) for "caffeine tracker" and "caffeine"; Water
    Tracker: Log & Reminder (2,306) for "water and coffee tracker" and "caffeine tracker widget"; and Waterlogged (3,356) for
    "water live activity". How often each term is searched is unmeasured —
    [research/2026-11-29/ranks.md L1–12, L14–41](AppStore/research/2026-11-29/ranks.md).
- **Product Page Optimization test, treatment A**: folder `AppStore/PPO/2026-12 Treatment A/`, files dated 2026-12-03,
  untracked in git. It holds three screenshots in two sizes: 6.9-inch (1320 × 2868) and 6.3-inch (1206 × 2622), named
  **`1-one-tap.png`, `2-widgets.png` and `3-free.png`**. Their MD5s differ from all ten live shots in both sizes (checked
  2026-12-14), so all three are new art. No README, spec, roadmap or history entry describes the test.

### Inferences
- From the file names, treatment A keeps the live set's first two themes ("One tap…", "Log without opening the app"). It
  replaces live shot 3 ("Right on your Lock Screen") with a "free" message, testing the pitch "never charges you to log
  water" in a search-visible slot. The images were not opened, so the headlines are inferred.
- Without ratings the 2026-11-20 report's diagnosis still applies: "without ratings Apple ranks an app under every
  competitor" ([report.md L9](AppStore/research/2026-11-20/report.md)), so ranks and ratings are the measures to watch.

### Gaps
- Treatment A's exact headline text, whether the test is running in Connect, its traffic share and any results are not
  in the repo. The PPO images were not opened, per the brief.
- Ratings were queried only for the US. Other storefronts were last measured on 2026-11-20 (all 0).
- Search volumes are unmeasured: no Astro or Apple Search Ads data ([report.md L29](AppStore/research/2026-11-20/report.md)).

---

## 6. What the earlier research (2026-11-20) concluded, and what has since shipped

### Takeaway
The 2026-11-20 report surveyed 20 incumbents and 3,500 US reviews. It found that rivals give water logging away and
charge for breadth (drinks, cups) and personality (characters, icons). Reviewers most resent paywalled drinks and ads,
and pay most happily once, for delight. It recommended free drinks first, then Premium caffeine, icons and themes, and
parked the Live Activity and iCloud. By 1.5, free drinks, caffeine, themes and icons, the listing rewrite and price tiers
have shipped, and the screenshot reorder and the wider rating moment in part. Two things diverged: the Live Activity shipped (free) despite "not now", and
the vessel library shipped as Premium rather than "fold into drinks, free". The workout goal, iCloud, an onboarding
paywall and a tip jar have not shipped.

### Cited Findings

**"Twenty incumbents give water logging away and charge for breadth and personality"** —
[report.md L99–135](AppStore/research/2026-11-20/report.md)
- Method: 22 Search API queries (449 unique apps), filtered to 20 genuine hydration trackers with ≥ 1,373 US ratings,
  ranked by US ratings on 2026-11-20. Leaders: Waterllama 165,063 (4.87), Drink Water Reminder N Tracker 152,225 (4.50),
  Plant Nanny 106,727 (4.72), VGFIT Water Reminder 79,491 (4.73), WaterMinder 35,913 (4.75).
- The top five hold about 540,000 US ratings; every app averages 4.40–4.91. Four of the top twelve have not shipped since
  2016–2022. Waterllama is in the top 8 for all nine generic terms and #1 for "water tracker", "hydration" and "hydration
  tracker".
- Platforms: iPad 15/20, Apple-silicon Mac 17, Watch 14. The median rival has about 16 languages; WaterBuddy then had 3.
- Usually-free table stakes: charts and history (20/20), reminders (20), Watch app, Apple Health, drinks beyond water,
  Home Screen widget and weight-based goal (14 each), custom cups (13).
- Rare features: Lock Screen widgets (6), Siri (4), logging from a widget (3), Control Center or Action Button (3), Live
  Activity (2: Waterllama's "dehydration mode", Water Log's Pro), CSV export (1), logging from a notification (0).
  "WaterBuddy leads exactly where features are rare, with every quick-logging surface free."
- WaterBuddy then trailed on drinks (14/20 have them), caffeine (4), characters and challenges (8 each; the three
  most-rated are all gamified), languages, iCloud sync (6), weather goals (5, "which its no-weather rule excludes anyway"),
  themes or icons (5) and a Live Activity (2).
- Business models: 17/20 sell subscriptions, 15 run ads, 11 offer a lifetime or one-time unlock, 7 sell ad removal alone
  and 5 sell weekly plans. Monthly prices cluster at $2.99–$4.99, yearly $14.99–$39.99 (up to $69.99), one-time
  $19.99–$29.99; trials run 3–7 days. "Logging itself is never paywalled." Gated: breadth, personality, convenience
  (past-day edits, iCloud, sometimes the widget or Watch) and freedom from ads. Rivals mostly give history away; only the
  P App sells export.
- Closest product rival: **Water Tracker: Log & Reminder (Ellisapps, "Water Log")**, which matches WaterBuddy's free
  surfaces almost one for one and sells drinks, custom cups, past-day logging and a Live Activity at $2.99 a month, $19.99
  a year or $29.99 lifetime. Closest privacy twin: **Hydro Coach** (992 ratings, 23rd): "Data Not Collected", no ads,
  logs from a widget without unlocking, counts each drink's actual water, reminds only when behind. Waterllama has shipped
  Monthly Recaps (2026-07), on-device AI daily and weekly recaps on iOS 27 (2026-09) and a daily highlight built on
  Apple's Foundation Models (2025-09). "That erodes the novelty of WaterBuddy's Premium insights and recap"
  ([L133](AppStore/research/2026-11-20/report.md)).
- Sources cited in the report: each app's US product page, e.g. [Waterllama](https://apps.apple.com/us/app/id1454778585),
  [WaterMinder](https://apps.apple.com/us/app/id653031147), [Water Log](https://apps.apple.com/us/app/id1114617196),
  [Hydro Coach](https://apps.apple.com/us/app/id1459692731), and the
  [Search API](https://itunes.apple.com/search?term=water+tracker&entity=software&country=us&limit=50).

**"Reviewers resent paywalled drinks and ads, and pay once for delight"** —
[report.md L137–155](AppStore/research/2026-11-20/report.md)
- Sample: 3,500 US reviews of the ten most-rated trackers (eight returned any), 2,346 from 2025 or later, plus 350 UK
  reviews of the top three. 85.3 % of the recent stream is four or five stars, and 208 reviews are one or two stars.
- **170 recent US reviews (7.2 %), including 65 of the 208 negative (31.2 %), object to paying or being pushed to pay.**
  84 target basic logging, and **51 of those 84 name drinks other than water**. Ten name custom amounts. In the UK, 13 of
  18 such complaints are about drinks.
- Ads rank second among negatives (27.9 %; 28.4 % of TMEDILAB's reviews, 15 % of Phoenix's), then bugs (13.9 %).
  13 reviews report reminders failing, about 6 a broken complication, 17 billing trouble, and 11 resent features that
  used to be free.
- Requests (about 5.5 % of reviews): make paid features free (29, drinks first), custom amounts and own bottle sizes (16),
  more drink types
  and contents such as caffeine (13), pay once to remove ads (13), reminder control (12), one-time or cheaper pricing
  (11), more characters (7). **No review asked for a Live Activity, iCloud backup, themes or dark mode, or a weather- or
  workout-driven goal.**
- Praise: drinking more (28.8 % of positive reviews), cute or beautiful (15.5 %), simple (12.1 %), reminders help
  (11.0 %), gamification (6.8 %). Being free is praised 82 times, paying 38. The Watch is the one platform feature often
  praised (45 times at WaterMinder alone, [L69](AppStore/research/2026-11-20/report.md)).
- Happy payers (38) cite Waterllama's lifetime at 75–83 % off (about $10), unlimited drinks, reminders and cuteness.
  17 reviews praise a one-time or lifetime price (14 at Waterllama); none praises a subscription. Prices of about $30–$80
  a year are called too much. "History, insights, export and recap images, the core of WaterBuddy's Premium, almost never
  appear."
- Money: no dedicated hydration app is in the Health & Fitness top-grossing 100 of the US, UK, Germany, Japan, Brazil,
  Canada, Australia, France, Italy, Spain or Ukraine (2026-11-20). Waterllama is estimated at about $100K–$160K a month,
  WaterMinder $15K–$35K. The median Health & Fitness app in Adapty's library of 615 paywalls makes about $5K a month.
  Outside those stores, Waterllama was the only hydration app in the top-grossing 100 of Russia (#81), Uzbekistan (#58)
  and Kazakhstan (#69), and it charted in Türkiye (#95) ([L95](AppStore/research/2026-11-20/report.md)). RevenueCat's
  median new subscription app earns about $72 a month a year after launch. Freemium converts about 2 % of downloads by
  day 35, against 10–12 % behind a hard paywall —
  [Adapty](https://adapty.io/paywall-library/water-tracker-waterllama/),
  [RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/),
  [RevenueCat 2025](https://www.revenuecat.com/state-of-subscription-apps-2025/).
- Conclusion of the section: reviewers describe a gap no leader fills — logging that is free, covers every drink, shows
  no ads and takes their own bottle. WaterBuddy then covered three of the four and lacked only drinks.
- The October scan (Q3) is echoed: "Paying to log still ranks first, as in the owner's October scan, but at a smaller
  share" — [L143](AppStore/research/2026-11-20/report.md).

**"Build free drinks first, then sell caffeine, icons and themes"** —
[report.md L157–183](AppStore/research/2026-11-20/report.md)
- Test applied to every feature: "nothing that changes the day's total or how a day is judged can sit behind Premium".
- Verdicts:

  | Feature | Verdict | Tier |
  |---|---|---|
  | Other drinks (tea, coffee, juice, milk) | **Build first** | Free |
  | Caffeine tracking | **Build second** | Premium |
  | Alternate app icons | **Build early** | Premium |
  | Themes | After rule approval | Premium |
  | Workout-raised goal | Later | Premium |
  | More than three vessels | Fold into drinks | Free |
  | More app languages | Once Connect shows where installs come from | Free |
  | Live Activity | **Not now** | — |
  | iCloud backup and sync | **Not now** | — |

  A built-in drink set of "water, tea, coffee, juice, milk and 'other'" was suggested.
- Declined: an onboarding paywall (it would amend the paywall-moment rule and invite upsell complaints) and a tip jar
  (needs consumables).
- The order proposed: next version, the listing fields, screenshot reorder, comma-bug fix and wider rating moment; price
  tiers any time; then free drinks, icons as the first new Premium item, and caffeine; themes and the workout goal after
  their rule amendments; Live Activity and iCloud parked.
- The report's corrections section (L191–199) records that WaterBuddy's label is "Data Not Collected" and that none of the
  top 20 has it. Caffeine's cut-off reminder does amend rules, and Premium personal drinks would test the Premium line.

**What has shipped since, against those recommendations** (sources as in Q4)

| Recommendation | Status by 1.5 |
|---|---|
| Name "Water Tracker - WaterBuddy", subtitle "Stay Hydrated: Reminder Widget" | Shipped in 1.4.1; live name confirmed by Lookup |
| English (U.K.) and Russian listings | Shipped in 1.4.1. The Russian name fell back to "Трекер воды — WaterBuddy" ([AppStore/README.md L83–86](AppStore/README.md)) |
| Shot 2 the widgets ("Log without opening the app"), shot 3 the Watch or a reminder, Premium in shots 4–8, a second Watch shot ([L71](AppStore/research/2026-11-20/report.md)) | Partly: shot 2 is "Log without opening the app"; shot 3 is the Lock Screen (with the Live Activity since 1.5), not the Watch; Premium sits in shots 6–10; the Watch shot is still one ([AppStore/README.md §3](AppStore/README.md)) |
| Fix the 20 % vs 44 % yearly-saving bug (#162) | Shipped in 1.4.1 |
| Wider rating moment: the first goal day, plus a moment on opening the app after a goal reached from the widget or Watch ([L61](AppStore/research/2026-11-20/report.md)) | Partly, in 1.4.1: the first goal day reached by a pour on Home (`reviewStreak = 1`). The privacy rule still says "never at launch", so the on-opening moment was not adopted ([rule 70-privacy "StoreKit"](.claude/rules/70-privacy.md)) |
| Income-tiered prices | Done 2026-11-24 in Connect |
| Free drinks | **Shipped in 1.5** (water, tea, coffee, juice, milk; no "other"); count in full; Health gets Water; the export **gained a `drink` column** (the report had warned this amends 70-privacy; it was amended) |
| Caffeine (Premium) | **Shipped in 1.5** as the `mindful` set, with a cut-off reminder |
| Alternate icons and themes (Premium) | Shipped in 1.4.2 (set C, `personal`) |
| More than three vessels, folded into drinks, free | **Diverged**: shipped as the Premium vessel library in 1.4.2. Vessel *amounts* (50–2,000 ml) stay free |
| More app languages | Latin American Spanish shipped in 1.5 (1.5.3's first) |
| Live Activity: not now | **Diverged**: shipped free in 1.5 (1.5.2), after a 70-privacy amendment |
| iCloud: not now | Not built; roadmap 2.0.1, tier open |
| Workout goal: later | Not built (1.4.11 waits) |
| Onboarding paywall, tip jar: declined | Not built; the rule still forbids both |
| A Product Page Optimization test "once the page has visitors" ([L71](AppStore/research/2026-11-20/report.md)) | Treatment A assets prepared 2026-12-03; status unrecorded |

### Inferences
- With 1.5, WaterBuddy covers all four parts of the gap the report described: free logging everywhere, every common
  drink free, no ads, and the user's own amounts. Against rivals its differentiators are the free rare surfaces (widget,
  control, notification and Live Activity logging) and "Data Not Collected". Its weak spots remain gamification and
  characters, iCloud sync, iPad and Mac, language count (4 against a median of about 16), weather and workout goals, fluid
  ounces, and ratings (0).
- WaterBuddy's Premium remains weighted toward analytics and coaching, which reviewers "almost never" mention. The
  personality half (themes, icons, vessels) and caffeine were added in 1.4.2 and 1.5 to answer the report's finding that
  money follows delight and breadth.

### Gaps
- The report's hand-coded money tally and review dataset are kept outside the repository
  ([report.md L139](AppStore/research/2026-11-20/report.md)). The 2026-10-06 scan was not kept at all (ROADMAP §1 L29–32;
  the owner's Notion page, per the brief).
- No post-1.5 data exists in the repo (downloads, conversion, reviews) to tell whether free drinks or the Live Activity
  moved anything; the US rating count is still 0 on 2026-12-14.
- The owner's rulings on the 2026-11-20 report are said to be in release 1.4.1's spec §12
  ([report.md L199](AppStore/research/2026-11-20/report.md)). That spec was not read here.
