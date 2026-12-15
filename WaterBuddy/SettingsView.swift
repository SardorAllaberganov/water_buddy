//
//  SettingsView.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 28/08/26.
//

import SwiftData
import SwiftUI
import UIKit
import UserNotifications

/// The app's settings: the daily goal, the three quick-add vessels, the reminders switch and the
/// language — and, under them, the link to the privacy policy.
///
/// It was built as a *Settings* screen with a section rather than a *Reminders* screen precisely so
/// the goal editor could drop in beside the reminders card without a second surface. ``GoalCard``
/// is that editor, and it closes the gap `docs/AI_CONTEXT.md` recorded as tech debt #1:
/// ``DataManager/saveDailyGoal(ml:)`` used to be called exactly once in an install's life, from
/// the one-screen setup (`GoalSetupView`, which the welcome replaced in stage 5), leaving a user who
/// picked 1,500 and later wanted 2,500 with no route to it
/// short of deleting the app — which is not even enough, because the App Group container survives
/// an uninstall.
///
/// App-only. The widget has no preferences to offer, and `UserNotifications` reaches this screen
/// only for the authorization status — the scheduling itself belongs to ``NotificationManager``.
struct SettingsView: View {

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.scenePhase) private var scenePhase
    @Environment(PremiumStore.self) private var premium
    @Environment(HealthMirror.self) private var health
    @Environment(LiveWater.self) private var live

    /// The paywall, while it is open — its `.sheet(item:)` selection (rule `50-views`).
    @State private var paywall: PaywallView.Entry?

    /// The export, while its sheet is open — its `.sheet(item:)` selection, read once by the card's tap
    /// (rule `50-views`).
    @State private var exporting: ServingsExport?

    /// Caffeine's settings, while their sheet is open — its `.sheet(item:)` selection, set by the card's tap for a
    /// holder (spec `2026-11-28-caffeine-design.md` §6).
    @State private var caffeineOpen: Caffeine?

    /// The vessel library, while its sheet is open — its `.sheet(item:)` selection, read once by the vessels card's
    /// tap (rule `50-views`). A holder's alone: a lapse closes it, as it closes the export.
    @State private var libraryOpen: VesselLibrary?

    /// What the card's tap found instead of a file. Here and not on the card: the card changes height with it,
    /// and only the stack's animation moves the card below with it. It goes with the page, which `RootTabView`
    /// builds again each time the tab is shown, so a pour on another tab cannot leave it standing.
    @State private var exportProblem: ExportProblem?

    /// Bumped each time the card's tap opens the sheet, for its tick and its glyph's bounce. A refusal is silent: the
    /// haptic vocabulary has no refusal.
    @State private var exportOpens = 0

    /// Premium's card shows where the paywall is offered, once the first read has answered — so a
    /// paying user never sees the free card flash (plan S13).
    private var showsPremium: Bool {
        PaywallView.isOfferedHere && premium.state != .checking
    }

    /// The other cards' arrival order starts after Premium's when it is drawn (``Arrival``).
    private var lead: Int {
        showsPremium ? 1 : 0
    }

    /// What iOS currently thinks. Presentation state, re-read whenever the screen comes forward —
    /// permission can be revoked in Settings while this app is in the background, and the toggle
    /// must not go on claiming otherwise.
    @State private var authorization: UNAuthorizationStatus = .notDetermined

    /// Whether the system batches notifications into a scheduled summary. Not a failure — but it
    /// changes what "remind me at 11:00" actually means, so it is said out loud.
    @State private var deliveryIsBatched = false

    /// Bumped when reminders are switched on, so the haptic fires on the tap.
    @State private var enables = 0

    /// Whether this screen has arrived — set a few frames after it is built (``Arrival``).
    @State private var arrived = false

    /// Whether the page has landed — its slide has ended (``EnvironmentValues/pageHasLanded``): what Premium's card waits
    /// for to run its lap. Not ``arrived``, which rises while the page is still sliding in, so the light ran across a
    /// moving page (plan P19), and not a sheet's ``Landing/wait`` from the build, which load shortens (#223).
    @Environment(\.pageHasLanded) private var landed
    @Environment(\.aurora) private var aurora

    private let scheduler = ReminderScheduler.live()

    /// `true` when iOS will not deliver anything, whatever the stored flag says.
    private var isBlocked: Bool {
        authorization == .denied
    }

    var body: some View {
        // No backdrop of its own: the three tabs share the one `RootTabView` stands, which holds
        // still while the pages slide over it.
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: SettingsStyle.cardGap) {
                    // Were Settings the page the app opens on, the cards would settle in under
                    // the header; a page that slides in is whole as it comes (``Arrival``).
                    // Each section recedes as it scrolls past the top or the foot of the screen
                    // (``ScrollDepth``), the header with the rest.
                    header
                        // The canvas stands the first card 20 pt under the title and the cards 16
                        // apart; the stack's own spacing is the 16.
                        .padding(.bottom, SettingsStyle.headerGap - SettingsStyle.cardGap)
                        .scrollDepth()
                    // Premium leads where it is offered — the owner's ruling (spec
                    // `2026-10-21-premium-paywall-and-monthly-design.md` §3.5), which reverses *the
                    // goal leads*.
                    if showsPremium {
                        PremiumCard(landed: landed) { paywall = .settings }
                            .arrives(arrived, order: 0)
                            .scrollDepth()
                    }
                    // Then the goal: it is the number the whole product is measured against, and
                    // reminders are a preference about it.
                    GoalCard(currentGoal: manager.dailyGoal).arrives(arrived, order: lead).scrollDepth()
                    ServingsCard(
                        current: manager.servings,
                        gate: premiumGate,
                        openLibrary: { libraryOpen = manager.vessels },
                        openPaywall: { paywall = .settings }
                    )
                    .arrives(arrived, order: lead + 1).scrollDepth()
                    remindersCard.arrives(arrived, order: lead + 2).scrollDepth()
                    // Under reminders: its cut-off is one of them, and its limit is about what you drink (spec
                    // `2026-11-28-caffeine-design.md` §6).
                    if premiumGate != .hidden {
                        CaffeineCard(
                            gate: premiumGate,
                            openSheet: { caffeineOpen = manager.caffeine },
                            openPaywall: { paywall = .settings }
                        )
                        .arrives(arrived, order: lead + 3)
                        .scrollDepth()
                    }
                    // Under reminders: today on the Lock Screen is the other thing that reaches you between pours, and
                    // it asks iOS too (spec `2026-11-27-live-activity-design.md` §6). From iOS 18, where the widget
                    // extension has an activity to draw (`LiveWaterWidget`).
                    if #available(iOS 18.0, *) {
                        liveActivityCard.arrives(arrived, order: lead + 4).scrollDepth()
                    }
                    // Under reminders: both are about what happens between pours, and both ask iOS first.
                    healthCard.arrives(arrived, order: lead + 5).scrollDepth()
                    // Under Apple Health: both are your water leaving the app, and neither moves until you ask.
                    if premiumGate != .hidden {
                        ExportCard(
                            gate: premiumGate,
                            problem: Self.exportLine(exportProblem?.line(in: strings), gate: premiumGate),
                            opens: exportOpens,
                            action: startExport
                        )
                            .arrives(arrived, order: lead + 6)
                            .scrollDepth()
                        // Above the language: both are how the app looks to you (spec `2026-11-22-set-c-design.md` §3.8).
                        AppearanceCard(gate: premiumGate, openPaywall: { paywall = .settings })
                            .arrives(arrived, order: lead + 7)
                            .scrollDepth()
                    }
                    LanguageCard().arrives(arrived, order: lead + 8).scrollDepth()
                    rateLink.arrives(arrived, order: lead + 9).scrollDepth()
                    privacyPolicyLink.arrives(arrived, order: lead + 10).scrollDepth()
                    Spacer(minLength: 0)
                }
                // The reminders card changes what it says, and with it its height: when
                // permission is refused, when the notification summary is on, and when the
                // language changes. On the whole stack, so the card below moves with it; on
                // that card alone it grew over a third of a second while its neighbour jumped.
                .animation(Motion.settle, value: explanation)
                .animation(Motion.settle, value: healthExplanation)
                .animation(Motion.settle, value: exportProblem)
                // Every tab's margin and inset (``ScreenMetrics``).
                .padding(.horizontal, ScreenMetrics.margin)
                // Every tab's inset, less the point the reader stands off the safe area (below):
                // the title stands where Home's and History's do (`testTheTitleHoldsItsPlaceOnEveryTab`).
                .padding(.top, ScreenMetrics.topInset - 1)
                // The language card is the tallest on this screen and sits last but for the privacy
                // policy's link, so without this the link rests under the floating tab bar at the
                // un-scrolled position. The bar's height is reserved for scrolling, not for the
                // resting layout, by `RootTabView`'s `safeAreaInset`.
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .top)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDepthContainer()
        }
        // One point clear of the status bar, and it is not spacing — History's remedy, for
        // History's reason. A scroll view whose top edge meets the safe area's draws its content
        // on up under the status bar, and a card scrolled to the top ran under the clock (known
        // issue #108). On the reader rather than inside it, so the height it hands the column
        // is the height that is left, and the screen does not gain a point of scroll.
        .padding(.top, 1)
        // A tab that draws model data re-reads it when it is shown (rule `50-views`): the goal,
        // the vessels, the language and the reminders flag can each have been written since this
        // screen was last built. The goal and vessel cards copy their values once, as they are
        // built, and take a re-read value from there (`GoalCard`, `ServingsCard`).
        .onAppear { manager.refresh() }
        // No `.preferredColorScheme` and no `.presentationDragIndicator` here any more: this is a
        // tab, not a sheet. There is nothing to drag down, and the dark-appearance preference is
        // declared once on `RootTabView`, which owns the hosting controller all three tabs share —
        // the same move `HistoryView` made when the log stopped being a sheet.
        .sensoryFeedback(Haptics.confirm, trigger: enables)
        .sensoryFeedback(Haptics.select, trigger: exportOpens)
        .tracksArrival($arrived)
        .task { await readSystemState() }
        .sheet(item: $paywall) { entry in PaywallView(entry: entry) }
        .sheet(item: $exporting) { export in ExportSheet(export: export) }
        .sheet(item: $libraryOpen) { VesselLibrarySheet(opened: $0) }
        .sheet(item: $caffeineOpen) { _ in CaffeineSheet() }
        // A lapse closes the sheets: the file, the library and caffeine's settings are a holder's (rule `50-views`).
        .onChange(of: premiumGate) { _, gate in
            if gate != .open {
                exporting = nil
                libraryOpen = nil
                caffeineOpen = nil
            }
        }
        // A watch pour, or a widget tap read on coming forward: the line that said there was nothing goes with the
        // nothing. Nothing in the suite can drive either (spec `2026-11-01-finish-export-design.md` D11).
        .onChange(of: manager.currentWater) { exportProblem = nil }
        .onChange(of: scenePhase) { _, phase in
            // Returning from the Settings app is the whole reason this is here.
            if phase == .active {
                Task { await readSystemState() }
            }
        }
    }

    // MARK: - Header

    /// Just the title now. *Done* sat beside it while this was a sheet presented from the log's
    /// header; a tab is dismissed by tapping another tab, and a button that duplicates the bar is
    /// a second way to do one thing.
    ///
    /// Every tab's header (``ScreenHeader``), so the title stands where *Today* does on the other
    /// two (`testTheTitleHoldsItsPlaceOnEveryTab`).
    private var header: some View {
        ScreenHeader {
            Text("Settings", bundle: strings)
                .accessibilityAddTraits(.isHeader)
        } detail: {
            EmptyView()
        } accessory: {
            EmptyView()
        }
    }

    // MARK: - Reminders

    private var remindersCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            toggleRow

            Text(explanation)
                .cardNote()

            if isBlocked {
                openSettingsRow
                    .transition(.opacity)
            }

            // The schedule is anyone's since 1.6; *Only when behind* stays where the gate says (spec
            // `2026-12-14-after-the-competitor-report-design.md` §5.1).
            CoachingRows(gate: premiumGate) { paywall = .settings }
        }
        // `.frosted`, not `.sheer`: this pane carries sentence-length text, and the density scale
        // exists because tint and blur compete (rule `60-design-system`).
        .settingsCard()
    }

    /// Premium's extras on this screen, set B's rows and the export card: open, locked or absent (spec
    /// `2026-10-30-coaching-design.md` D4).
    private var premiumGate: PremiumAccess.Gate {
        PremiumAccess.gate(status: premium.state.status, offered: PaywallView.isOfferedHere)
    }

    /// Whether a theme's tap opens the paywall rather than choosing it: Aurora never does (D5).
    nonisolated static func themeOpens(_ theme: AppTheme, gate: PremiumAccess.Gate) -> Bool {
        theme != .aurora && gate != .open
    }

    /// The free way back for a locked holder: Cup, Glass and Bottle on Home again, every vessel kept (D5, D14).
    nonisolated static func offersStandardVessels(gate: PremiumAccess.Gate, library: VesselLibrary) -> Bool {
        gate == .locked && !library.isStandardOnHome
    }

    /// Whether a tap on *Only when behind* opens the paywall: only where it would turn the switch on without
    /// Premium. Turning it off is free for anyone (D2), so a lapsed user's switch that is still on is told
    /// what it does, not *Opens Premium* (the final review's Important 2).
    nonisolated static func behindTapOpensPaywall(gate: PremiumAccess.Gate, isOn: Bool) -> Bool {
        gate != .open && !isOn
    }

    /// Why the export card's tap opened nothing, while the card is open. The line outlives a lapse otherwise: a lock over
    /// it, and VoiceOver speaking it in place of *Premium*.
    nonisolated static func exportLine(_ problem: String?, gate: PremiumAccess.Gate) -> String? {
        gate == .open ? problem : nil
    }

    private var toggleRow: some View {
        Toggle(isOn: remindersBinding) {
            Text("Smart reminders", bundle: strings)
                .cardTitle()
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .toggleStyle(SwitchToggleStyle(tint: aurora.accent))
        // The floor and no more: the canvas sets the title and the switch on one line, with its
        // sentence close under them, and a taller row only stood the sentence further off.
        .frame(minHeight: 44)
        // The label and hint go on the `Toggle` **itself**. An
        // `.accessibilityElement(children: .ignore)` wrapper around a control adds a second element
        // above one VoiceOver surfaces anyway, and the row gets announced twice — the bug recorded
        // in `tasks/lessons.md` for `HistoryView`'s serving rows.
        .accessibilityLabel(Text("Smart reminders", bundle: strings))
        .accessibilityHint(manager.reminderSchedule == .standard
            ? Text("Reminds you to drink every two hours between 9 AM and 9 PM", bundle: strings)
            : Text("Reminds you to drink at the hours of your schedule", bundle: strings))
        // Its taps through a `Button` over the row: a switch drops a quick tap read late (#232).
        .takesQuickTaps(remindersBinding)
    }

    /// Writing through the model, never to `UserDefaults` directly (rule `10-architecture`), and
    /// asking for permission at the moment the user has just expressed intent.
    private var remindersBinding: Binding<Bool> {
        Binding(
            get: { manager.remindersEnabled && !isBlocked },
            set: { wantsReminders in
                guard wantsReminders else {
                    manager.remindersEnabled = false
                    return
                }
                enables += 1
                Task { await enableReminders() }
            }
        )
    }

    private var explanation: String {
        if isBlocked {
            return strings.localizedString(forKey: "Notifications are turned off for WaterBuddy in iOS Settings, so reminders can't be delivered.", value: nil, table: nil)
        }
        // The standard schedule keeps its 9-to-9 sentences — their catalogue entries and the store capture's
        // match on *A nudge every two hours* do not move; another schedule is named in its own row.
        let standard = manager.reminderSchedule == .standard
        if manager.remindersEnabled && deliveryIsBatched {
            // Not a failure, and not hidden: `.timeSensitive` would break through a summary, and it
            // needs an entitlement this app deliberately does not carry (rule `70-privacy`).
            return strings.localizedString(forKey: standard
                ? "A nudge every two hours from 9 AM to 9 PM, unless you drank in the hour before it or have already reached your goal. Your notification summary is on, so reminders may arrive in a batch rather than on the hour."
                : "A nudge at each hour of your schedule, unless you drank in the hour before it or have already reached your goal. Your notification summary is on, so reminders may arrive in a batch rather than on the hour.",
                value: nil, table: nil)
        }
        return strings.localizedString(forKey: standard
            ? "A nudge every two hours from 9 AM to 9 PM, skipped if you drank in the hour before it. Reaching your goal silences the rest of the day."
            : "A nudge at each hour of your schedule, skipped if you drank in the hour before it. Reaching your goal silences the rest of the day.",
            value: nil, table: nil)
    }

    private var openSettingsRow: some View {
        Button {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        } label: {
            Text("Open iOS Settings", bundle: strings)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .liquidGlass(in: Capsule(), density: .sheer, elevation: .resting, interactive: true)
        }
        .buttonStyle(PressStyle())
    }

    // MARK: - Apple Health

    /// The *Smart reminders* row's twin: the switch's label is the card's title, drawn and spoken, and the
    /// line under it is the switch's hint (spec `2026-10-29-apple-health-design.md` §6). Drawn only where
    /// the device has Health.
    @ViewBuilder
    private var healthCard: some View {
        if health.isAvailable {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(isOn: healthBinding) {
                    Text("Apple Health", bundle: strings)
                        .cardTitle()
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                .toggleStyle(SwitchToggleStyle(tint: aurora.accent))
                .frame(minHeight: 44)
                // On the `Toggle` itself, as the reminders row's are (rule `65-accessibility`).
                .accessibilityLabel(Text("Apple Health", bundle: strings))
                .accessibilityHint(Text("Saves each serving to Apple Health as water. WaterBuddy reads nothing from Health.", bundle: strings))
                // As the reminders row's: its taps through a `Button` over the row (#232).
                .takesQuickTaps(healthBinding)

                Text(healthExplanation)
                    .cardNote()
            }
            .settingsCard()
        }
    }

    /// One call each way into the mirror (rule `50-views`): on asks Health, off only stops the writing.
    private var healthBinding: Binding<Bool> {
        Binding(
            get: { manager.healthEnabled },
            set: { wantsHealth in
                guard wantsHealth else {
                    health.disable()
                    return
                }
                enables += 1
                Task { await health.enable() }
            }
        )
    }

    private var healthExplanation: String {
        if health.status == .denied {
            return strings.localizedString(forKey: "Health access is off for WaterBuddy. Turn it on in Settings › Privacy & Security › Health › WaterBuddy.", value: nil, table: nil)
        }
        return strings.localizedString(forKey: "Saves each serving to Apple Health as water. WaterBuddy reads nothing from Health.", value: nil, table: nil)
    }

    // MARK: - Live Activity

    /// The *Smart reminders* row's twin, as Apple Health's is: the switch's label is the card's title, drawn and spoken,
    /// and the line under it is the switch's hint (spec `2026-11-27-live-activity-design.md` §6). Drawn for everyone: a
    /// way of logging is never Premium, and the activity carries one. When iOS has Live Activities off for WaterBuddy,
    /// the line says so and the reminders card's way into iOS Settings follows.
    private var liveActivityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: liveActivityBinding) {
                Text("Live Activity", bundle: strings)
                    .cardTitle()
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .toggleStyle(SwitchToggleStyle(tint: aurora.accent))
            .frame(minHeight: 44)
            // On the `Toggle` itself, as the reminders row's are (rule `65-accessibility`).
            .accessibilityLabel(Text("Live Activity", bundle: strings))
            .accessibilityHint(Text("Today's water on the Lock Screen and in the Dynamic Island.", bundle: strings))
            // As the reminders row's: its taps through a `Button` over the row (#232).
            .takesQuickTaps(liveActivityBinding)

            Text(liveActivityExplanation)
                .cardNote()
            if !live.allowed {
                openSettingsRow
                    .transition(.opacity)
            }
        }
        .settingsCard()
    }

    /// One call each way into the owner (rule `50-views`): on starts the activity, off ends it.
    private var liveActivityBinding: Binding<Bool> {
        Binding(
            get: { manager.liveActivityEnabled },
            set: { wantsIt in
                guard wantsIt else {
                    live.disable()
                    return
                }
                enables += 1
                live.enable()
            }
        )
    }

    private var liveActivityExplanation: String {
        strings.localizedString(
            forKey: live.allowed
                ? "Today's water on the Lock Screen and in the Dynamic Island."
                : "Live Activities are off for WaterBuddy in iOS Settings.",
            value: nil, table: nil
        )
    }

    // MARK: - Export

    /// One read, on the tap and never before it: Settings would otherwise read the whole history each time it
    /// appeared (spec `2026-11-01-export-design.md` D1). A free user's tap opens the paywall, as set B's rows do.
    private func startExport() {
        guard premiumGate == .open else {
            paywall = .settings
            return
        }
        exportProblem = nil
        let rows = manager.logs(since: nil)?.map {
            ServingsExport.Serving(amount: $0.amount, timestamp: $0.timestamp, drink: $0.drink)
        }
        switch ServingsExport.outcome(of: rows, today: premium.now(), calendar: .waterBuddyDay) {
        case .file(let file):
            exportOpens += 1
            exporting = file
        case .nothing: exportProblem = .nothing
        case .unreadable: exportProblem = .unreadable
        }
    }

    // MARK: - The privacy policy

    /// The owner's privacy policy, for every user. App Review 5.1.1(i) asks for it "within the app in
    /// an easily accessible manner", and the paywall — its other home — is offered only while a set is
    /// on sale (spec `2026-10-24-privacy-policy-design.md` §3.2).
    ///
    /// The paywall's declaration and the paywall's key, so the address and the words have one
    /// spelling each (rule `50-views`), drawn only while the address is `https` — the paywall's own
    /// condition, so no build draws a dead link. Text on the aurora below the cards, as the paywall's
    /// footer link is, not a pane. Safari opens it; the app fetches nothing (rule `70-privacy`). No
    /// haptic: the tap leaves the app, and Safari's arrival is the answer.
    @ViewBuilder
    private var privacyPolicyLink: some View {
        if let policy = PaywallView.privacyPolicy, policy.scheme == "https" {
            Link(destination: policy) {
                Text("Privacy Policy", bundle: strings)
                    .font(SettingsStyle.link)
                    .foregroundStyle(.white.opacity(SettingsStyle.noteOpacity))
                    .multilineTextAlignment(.center)
                    .legibleOnBackdrop()
                    .frame(maxWidth: .infinity, minHeight: SettingsStyle.linkHeight)
                    .contentShape(Rectangle())
            }
        }
    }

    /// *Rate WaterBuddy*, for every user since 1.6: the App Store's page for writing a review, opened on the user's
    /// tap (spec `2026-12-14-after-the-competitor-report-design.md` §5.3). A `Link`, not StoreKit's request, which iOS
    /// may decline to show; the app learns nothing back (rule `70-privacy`, *Three links*). Drawn as the privacy
    /// policy's link is, above it.
    @ViewBuilder
    private var rateLink: some View {
        if let review = ReviewPrompt.writeAReview {
            Link(destination: review) {
                Text("Rate WaterBuddy", bundle: strings)
                    .font(SettingsStyle.link)
                    .foregroundStyle(.white.opacity(SettingsStyle.noteOpacity))
                    .multilineTextAlignment(.center)
                    .legibleOnBackdrop()
                    .frame(maxWidth: .infinity, minHeight: SettingsStyle.linkHeight)
                    .contentShape(Rectangle())
            }
        }
    }

    // MARK: - Permission

    /// Asks once, then records the answer — through ``ReminderPermission``, which the welcome's
    /// *Turn on reminders* runs too, so the two taps that ask cannot disagree about what a refusal
    /// stores.
    private func enableReminders() async {
        await ReminderPermission.enable(on: manager, using: scheduler)
        await readSystemState()
    }

    /// What iOS says now: the permission, re-read through ``ReminderPermission`` — which turns the
    /// switch off if it was withdrawn while the app was away — and the notification summary, which
    /// is not a permission and stays this screen's own question.
    private func readSystemState() async {
        health.readStatus()
        // iOS's word on Live Activities, read again as the reminders' is: turned off for WaterBuddy, the switch goes off.
        await live.reconcile()
        authorization = await ReminderPermission.reconcile(manager, using: scheduler)

        deliveryIsBatched = await UNUserNotificationCenter.current()
            .notificationSettings()
            .scheduledDeliverySetting == .enabled
    }
}

// MARK: - Appearance

/// *Appearance* — the theme and the app icon (spec `2026-11-22-set-c-design.md` §3.7, §3.8, D16).
///
/// A swatch is one button: the theme's own sky, its accent's light, its name under it — told apart by the name and
/// the ring, never by colour alone (rule `65-accessibility`). A tap is one call into the model. Aurora is free for
/// everyone; the others open the paywall where locked (D5).
///
/// An icon is one button too, the theme's icon drawn from its generated preview, apart from the theme: iOS keeps the
/// choice, through ``AppIconSwitcher``, and the card reads it back each time it appears — nothing is stored. Aurora's,
/// the primary, is free; the others are locked as a swatch is.
private struct AppearanceCard: View {

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale

    let gate: PremiumAccess.Gate
    let openPaywall: () -> Void

    @State private var picks = 0
    /// The theme whose icon iOS shows, read on appear.
    @State private var icon: AppTheme = .aurora
    @ScaledMetric(relativeTo: .body) private var swatch: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Appearance", bundle: strings).cardTitle()
            Text("Theme", bundle: strings).cardNote()
            ViewThatFits(in: .horizontal) {
                themes
                ScrollView(.horizontal, showsIndicators: false) { themes }
            }
            Text("App icon", bundle: strings).cardNote()
            ViewThatFits(in: .horizontal) {
                icons
                ScrollView(.horizontal, showsIndicators: false) { icons }
            }
        }
        .settingsCard()
        .sensoryFeedback(Haptics.select, trigger: picks)
        .onAppear { icon = AppTheme.icon(named: AppIconSwitcher.live().current()) }
    }

    private var icons: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(AppTheme.allCases) { theme in
                let locked = SettingsView.themeOpens(theme, gate: gate)
                Button {
                    if locked {
                        openPaywall()
                    } else {
                        Task {
                            let switcher = AppIconSwitcher.live()
                            do {
                                try await switcher.set(theme.iconName)
                                icon = theme
                                picks += 1
                            } catch {
                                #if DEBUG
                                print("WaterBuddy: the app icon could not be changed.")
                                #endif
                            }
                        }
                    }
                } label: {
                    SettingsView.IconTile(theme: theme, selected: icon == theme, locked: locked)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                // As a swatch's: label, trait, value and hint on the `Button` itself.
                .accessibilityLabel(Text(verbatim: strings.localized(
                    "%1$@ icon", strings.localizedString(forKey: theme.nameKey, value: nil, table: nil), locale: locale)))
                .accessibilityAddTraits(icon == theme ? [.isSelected] : [])
                .accessibilityValue(locked ? strings.localizedString(forKey: "Premium", value: nil, table: nil) : "")
                .accessibilityHint(locked ? Text("Opens Premium", bundle: strings) : Text(verbatim: ""))
            }
        }
    }

    private var themes: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(AppTheme.allCases) { theme in
                Button {
                    if SettingsView.themeOpens(theme, gate: gate) {
                        openPaywall()
                    } else {
                        manager.theme = theme
                        picks += 1
                    }
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(theme.palette.gradient)
                            .overlay(alignment: .topTrailing) {
                                Circle().fill(theme.palette.accent).frame(width: diameter * 0.3, height: diameter * 0.3).padding(diameter * 0.1)
                            }
                            .overlay {
                                Circle().strokeBorder(.white.opacity(manager.theme == theme ? LiquidGlass.Selection.ringOpacity : 0),
                                                      lineWidth: LiquidGlass.Selection.ringWidth)
                            }
                            .overlay {
                                if SettingsView.themeOpens(theme, gate: gate) {
                                    Image(systemName: "lock.fill").font(.caption.weight(.semibold)).foregroundStyle(.white)
                                }
                            }
                            .frame(width: diameter, height: diameter)
                        Text(LocalizedStringKey(theme.nameKey), bundle: strings)
                            .font(.caption.weight(manager.theme == theme ? .bold : .regular))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    .frame(minWidth: 52, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                // Label, trait, value and hint go on the `Button`, never on a wrapping
                // `.accessibilityElement(children: .ignore)` — that adds a stop when what it wraps is a
                // control (`tasks/lessons.md`), and a swatch was announced twice.
                .accessibilityLabel(Text(LocalizedStringKey(theme.nameKey), bundle: strings))
                .accessibilityAddTraits(manager.theme == theme ? [.isSelected] : [])
                .accessibilityValue(SettingsView.themeOpens(theme, gate: gate) ? strings.localizedString(forKey: "Premium", value: nil, table: nil) : "")
                .accessibilityHint(SettingsView.themeOpens(theme, gate: gate) ? Text("Opens Premium", bundle: strings) : Text(verbatim: ""))
            }
        }
    }

    /// The swatch: 44 pt at the default size, never under the tap floor, capped so five still share a row as long as
    /// they can (rule `65-accessibility`).
    private var diameter: CGFloat { min(max(swatch, 44), 60) }
}

extension SettingsView {

    /// One icon in the Appearance card's row: the theme's preview, its ring when iOS shows it, and its lock while
    /// locked. Not `private`, so `AppIconTests` can render it.
    ///
    /// **The lock sits on a disc at the corner, never at the centre.** Every preview draws its white drop at the
    /// centre, and the swatches' white lock laid there measured about 1:1: the four locked icons looked as choosable
    /// as Aurora's (the final review's Important 1; `aLockedIconShowsItsLock`). The disc is the theme's `top`, the ink
    /// white is measured against on the primary surface, so the lock holds 7:1 in every theme. Both are ratios of the
    /// tile, which is capped: a text style would outgrow it at the accessibility sizes (rule `65-accessibility`).
    struct IconTile: View {
        let theme: AppTheme
        let selected: Bool
        let locked: Bool

        @Environment(\.aurora) private var aurora

        /// An icon's side: a home-screen icon's size, over the 44-pt tap floor (rule `65-accessibility`).
        static let side: CGFloat = 52
        /// The lock's disc, and the glyph on it, as fractions of ``side``.
        static let lockDisc: CGFloat = 0.42
        static let lockGlyph: CGFloat = 0.2

        var body: some View {
            let shape = RoundedRectangle(cornerRadius: LiquidGlass.innerCornerRadius, style: .continuous)
            Image(theme.iconPreviewName)
                .resizable()
                .frame(width: Self.side, height: Self.side)
                .clipShape(shape)
                .overlay {
                    shape.strokeBorder(.white.opacity(selected ? LiquidGlass.Selection.ringOpacity : 0),
                                       lineWidth: LiquidGlass.Selection.ringWidth)
                }
                .overlay(alignment: .bottomTrailing) {
                    if locked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: Self.side * Self.lockGlyph, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: Self.side * Self.lockDisc, height: Self.side * Self.lockDisc)
                            .background(Circle().fill(aurora.top))
                    }
                }
        }
    }
}

// MARK: - The language picker

/// Switches the language the whole product draws in, **without a relaunch**: one row on Settings, naming the
/// language the app is in, that opens the languages in a sheet from the bottom (``LanguageSheet``; spec
/// `2026-11-26-spanish-and-language-selector-design.md` §4). A list in its own sheet holds any number of
/// languages, where a list on this card grew with each one — the owner's reason (R2).
///
/// ## Why this is a picker and not a link to iOS Settings
///
/// iOS resolves `Bundle.main`'s localisation once at launch and never again, so the usual answer
/// is to hand the user to the system's per-app language screen and let the app be killed. This one
/// switches live instead, which is only possible because nothing in the product asks `Bundle.main`
/// for a string: every site resolves through ``EnvironmentValues/strings``, injected at each root
/// from ``DataManager/language``. Changing the model invalidates observers, the roots re-evaluate,
/// a different bundle travels down, and every label redraws.
///
/// ## What it cannot do
///
/// The widget's **gallery** strings — its name and description in the widget picker — are read by
/// the system, not by us, and stay in the device language. The widget's *face* does follow, but
/// only from its next refresh: a timeline already built is an archive another process is replaying,
/// so the setter rings the doorbell and WidgetKit decides when to redraw. The card says so rather
/// than implying it is instant.
private struct LanguageCard: View {

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The language the sheet opened on: its `.sheet(item:)` selection (rule `50-views`).
    @State private var choosing: AppLanguage?

    /// Bumped by the row's tap, for the glyph's bounce and the tick (``Haptics/select``).
    @State private var opens = 0

    /// Bumped on a real change in the sheet, so the tick plays on a switch rather than on a re-tap. Held here,
    /// on the card that stays, because the sheet closes in the same moment.
    @State private var switches = 0

    /// Bumped when *Units* changes the unit shown: the selection tick, from the user's own tap.
    @State private var unitPicks = 0

    private var note: String {
        strings.localizedString(
            forKey: "The app switches straight away. The widget follows on its next refresh.", value: nil, table: nil
        )
    }

    /// The glyph beside the words, and above them at the accessibility sizes — Export's lockup, for Export's reason.
    private var lockup: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    /// The card: *Language*, which opens its sheet, and under it *Units*, set in place (spec
    /// `2026-12-15-release-1-7-design.md` §3.1, E10). Two controls, so the pane is not the pressable surface; each
    /// control is its own (rule `60-design-system`).
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            languageButton
            unitsSwitch
        }
        .settingsCard()
        // A choice among peers, so the selection tick, as the tabs and the days give (``Haptics/select``).
        .sensoryFeedback(Haptics.select, trigger: switches)
        .sensoryFeedback(Haptics.select, trigger: unitPicks)
        .sheet(item: $choosing) { opened in
            LanguageSheet(opened: opened, chose: { switches += 1 })
        }
    }

    private var languageButton: some View {
        Button {
            opens += 1
            choosing = manager.language
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    lockup {
                        Image(systemName: "globe")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.white)
                            .symbolEffect(.bounce, value: opens)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Language", bundle: strings)
                                .cardTitle()
                            // In its own script, or *Follow device* in the app's language.
                            Text(manager.language.name(in: strings))
                                .cardNote()
                                .contentTransition(.opacity)
                        }
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
                // Past the 44pt floor, and a `minHeight` so the row grows with the text (rule `65-accessibility`).
                .frame(minHeight: 50)

                Text(note)
                    .cardNote()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        // One element: the title, the language it is in, and the note as its hint (rule `65-accessibility`).
        .accessibilityLabel(Text("Language", bundle: strings))
        .accessibilityValue(manager.language.name(in: strings))
        .accessibilityHint(Text(note))
    }

    /// *Units*: millilitres or fluid ounces, drawn as the welcome's kilograms-and-pounds switch is. A tap is one call,
    /// `manager.volumeUnit = …`, which writes either choice, so a choice outlives a change of region. Free for everyone.
    /// Each segment is one button, its label the word it draws, `.isSelected` on the unit shown (rule `65-accessibility`).
    private var unitsSwitch: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Units", bundle: strings)
                .cardTitle()
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 2) {
                ForEach(VolumeUnit.allCases, id: \.self) { choice in
                    let isSelected = choice == manager.volumeUnit
                    Button {
                        manager.volumeUnit = choice
                        if !isSelected { unitPicks += 1 }
                    } label: {
                        Text(LocalizedStringKey(choice.nameKey), bundle: strings)
                            .font(.subheadline.weight(isSelected ? .bold : .semibold))
                            // The goal card's measured 0.88 for its footnotes, on this card's glass
                            // (`docs/DESIGN.md`, *Settings, measured*): this label is larger, so it holds more.
                            .foregroundStyle(.white.opacity(isSelected ? 1 : 0.88))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background {
                                Capsule()
                                    .fill(.white.opacity(isSelected ? LiquidGlass.Selection.fillOpacity : 0))
                                    .strokeBorder(.white.opacity(isSelected ? LiquidGlass.Selection.rimOpacity : 0), lineWidth: 1)
                                    .scaleEffect(isSelected ? 1 : 0.9)
                                    .animation(Motion.land, value: isSelected)
                            }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
            }
        }
    }
}

// MARK: - Set B

/// Set B's two rows on the reminders card (spec `2026-10-30-coaching-design.md` §3.1, D4, D8): the schedule and
/// *Only when behind*. **Since 1.6 the schedule is anyone's** (spec `2026-12-14-after-the-competitor-report-design.md`
/// §5.1): its row opens the sheet for everyone, and only the sheet's quiet days are Premium's. *Only when behind* is
/// open for Premium, locked where the paywall is offered, absent where it is not (``PremiumAccess/gate(status:offered:)``).
///
/// **What the user set keeps working on a lapse** (D2): the quiet days and the switch lock, the stored values stay,
/// and going back is free — *Remind me every day* in the sheet, and the switch's off.
private struct CoachingRows: View {

    let gate: PremiumAccess.Gate
    let openPaywall: () -> Void

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.aurora) private var aurora

    /// The schedule being edited — the sheet's `.sheet(item:)` selection (rule `50-views`).
    @State private var editing: ReminderPlan.Schedule?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            scheduleRow
            if gate != .hidden {
                Hairline()
                behindToggle
                    .padding(.top, 8)
                Text(behindLine)
                    .cardNote()
                    .padding(.top, 4)
            }
        }
        // The gate goes in with the schedule, so a purchase made over the sheet opens its days where they stand.
        .sheet(item: $editing) { schedule in
            ReminderScheduleSheet(schedule: schedule, gate: gate)
        }
    }

    private var summary: ReminderScheduleSheet.Summary {
        ReminderScheduleSheet.summary(of: manager.reminderSchedule, strings: strings, locale: locale)
    }

    private var scheduleRow: some View {
        Button {
            editing = manager.reminderSchedule
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Schedule", bundle: strings)
                        .cardTitle()
                    Text(summary.hours)
                        .cardNote()
                    if let quiet = summary.quiet {
                        Text(quiet)
                            .cardNote()
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text("Schedule", bundle: strings))
        .accessibilityValue(spokenValue)
    }

    /// The schedule in words and its quiet days named in full. No *Premium* since 1.6: the row opens the sheet for
    /// anyone, and the sheet's quiet days say it themselves.
    private var spokenValue: String {
        var parts = [summary.spoken]
        if let quiet = summary.spokenQuiet { parts.append(quiet) }
        return parts.joined(separator: ", ")
    }

    /// The switch draws and speaks; ``SwitchRowTaps`` takes its row's taps (#229).
    private var behindToggle: some View {
        Toggle(isOn: behindBinding) {
            HStack(spacing: 8) {
                Text("Only when behind", bundle: strings)
                    .cardTitle()
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                if gate == .locked {
                    Image(systemName: "lock.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
            }
        }
        .toggleStyle(SwitchToggleStyle(tint: aurora.accent))
        .frame(minHeight: 44)
        .accessibilityLabel(Text("Only when behind", bundle: strings))
        .accessibilityHint(SettingsView.behindTapOpensPaywall(gate: gate, isOn: manager.onlyWhenBehind)
            ? Text("Opens Premium", bundle: strings)
            : Text(behindLine))
        .takesQuickTaps(behindBinding)
    }

    /// Off is free for anyone (D2); on is Premium's, and for anyone else opens the paywall and stays off.
    private var behindBinding: Binding<Bool> {
        Binding(
            get: { manager.onlyWhenBehind },
            set: { wantsIt in
                if SettingsView.behindTapOpensPaywall(gate: gate, isOn: manager.onlyWhenBehind) {
                    openPaywall()
                } else {
                    manager.onlyWhenBehind = wantsIt
                }
            }
        )
    }

    private var behindLine: String {
        strings.localizedString(forKey: "Skips a reminder when you've already drunk your share for its hour.", value: nil, table: nil)
    }
}

/// Why the card's tap opened no sheet (spec `2026-11-01-export-design.md` D12).
private enum ExportProblem {
    case nothing, unreadable

    func line(in strings: Bundle) -> String {
        let key = switch self {
        case .nothing: "Nothing to export yet."
        case .unreadable: "Your servings could not be read. Try again."
        }
        return strings.localizedString(forKey: key, value: nil, table: nil)
    }
}

/// *Export your servings* — open for Premium, locked where the paywall is offered
/// (``PremiumAccess/gate(status:offered:)``). The pane is the control, so the press and the target are its whole
/// shape. Why nothing opened is drawn in its line's place and spoken as the value, since a hint can go unheard.
private struct ExportCard: View {

    let gate: PremiumAccess.Gate
    let problem: String?
    /// How many times the tap has opened the sheet: the glyph answers each.
    let opens: Int
    let action: () -> Void

    @Environment(\.strings) private var strings
    @Environment(\.dynamicTypeSize) private var typeSize

    private var line: String {
        strings.localizedString(forKey: "Every serving as a CSV file, yours to keep", value: nil, table: nil)
    }

    /// The glyph beside the words, and above them at the accessibility sizes: beside them it took the width the title
    /// needed, and hyphenated it *serv-ings* (the render, Task 9).
    private var lockup: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private var spokenValue: String {
        if let problem { return problem }
        return gate == .locked ? strings.localizedString(forKey: "Premium", value: nil, table: nil) : ""
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                lockup {
                    // Premium's card's own kind of glyph, bare: a filled square would be a hand-rolled pane
                    // (rule `60-design-system`).
                    Image(systemName: "doc.text")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: opens)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Export your servings", bundle: strings)
                            .cardTitle()
                        Text(problem ?? line)
                            .cardNote()
                            .contentTransition(.opacity)
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: gate == .open ? "chevron.right" : "lock.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 50)
            .settingsCard(interactive: true)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text("Export your servings", bundle: strings))
        .accessibilityHint(Text(line))
        .accessibilityValue(spokenValue)
    }
}

/// *Caffeine* — open for Premium, locked where the paywall is offered (``PremiumAccess/gate(status:offered:)``), as
/// export's card is (spec `2026-11-28-caffeine-design.md` §6). One button: the sheet for a holder, the paywall for
/// anyone else. Beneath it, while locked with the cut-off on, *Turn off the cut-off*: a lapsed holder keeps what they
/// set (R5), and can still stop a reminder they can no longer edit, as set B's *Remind me every day* lets them.
private struct CaffeineCard: View {

    let gate: PremiumAccess.Gate
    let openSheet: () -> Void
    let openPaywall: () -> Void

    @Environment(DataManager.self) private var manager
    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    private var line: String {
        strings.localizedString(
            forKey: "Counts caffeine from your coffee and tea, with a daily limit and a cut-off reminder.",
            value: nil, table: nil
        )
    }

    /// The glyph beside the words, and above them at the accessibility sizes, as on export's card.
    private var lockup: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private var cutoffLabel: String? {
        manager.caffeineCutoff.map { ReminderScheduleSheet.hourLabel($0, locale: locale) }
    }

    /// *400 mg a day*, and *· cut-off 2:00 PM* while it is on.
    private var summary: String {
        let limit = manager.caffeine.limit
        guard let cutoffLabel else { return strings.figure("%1$@ mg a day", limit, locale: locale) }
        return strings.localized("%1$@ mg a day · cut-off %2$@", limit.formatted(.number.locale(locale)), cutoffLabel,
                                 locale: locale)
    }

    /// The summary in milligrams, and *Premium* while locked — the schedule row's convention.
    private var spokenValue: String {
        let limit = manager.caffeine.limit
        var parts = [cutoffLabel.map {
            strings.localized("%1$d milligrams a day, cut-off %2$@", limit, $0, locale: locale)
        } ?? strings.localized("%1$d milligrams a day", limit, locale: locale)]
        if gate == .locked { parts.append(strings.localizedString(forKey: "Premium", value: nil, table: nil)) }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if gate == .open { openSheet() } else { openPaywall() }
            } label: {
                HStack(spacing: 12) {
                    lockup {
                        Image(systemName: PremiumSet.Feature.caffeine.symbol)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Caffeine", bundle: strings)
                                .cardTitle()
                            Text(line)
                                .cardNote()
                            Text(summary)
                                .cardNote()
                        }
                    }
                    Spacer(minLength: 8)
                    Image(systemName: gate == .open ? "chevron.right" : "lock.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Caffeine", bundle: strings))
            .accessibilityHint(Text(line))
            .accessibilityValue(spokenValue)

            if gate == .locked, manager.caffeineCutoff != nil {
                Button {
                    manager.caffeineCutoff = nil
                } label: {
                    Text("Turn off the cut-off", bundle: strings)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)
                        .liquidGlass(in: Capsule(), density: .sheer, elevation: .resting, interactive: true)
                }
                .buttonStyle(PressStyle())
                .padding(.top, 12)
            }
        }
        .settingsCard()
    }
}

// MARK: - Premium

/// Premium's card, first on the screen where the paywall is offered (spec
/// `2026-10-21-premium-paywall-and-monthly-design.md` §3.5). While nothing is held: what Premium adds
/// and the way in, on the screen's one primary surface, with Premium's rim. Once something is: the
/// plan held, and Apple's manage sheet for a subscription. Both forms carry the rim: the held one is the card that was
/// paid for (plan P5).
private struct PremiumCard: View {

    @Environment(PremiumStore.self) private var premium
    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.aurora) private var aurora

    /// Whether the page has landed. The card runs its lap once it has, or as it appears after that: it is drawn only
    /// once StoreKit's first read has answered, and a card inserted with its flag already up saw no change to animate,
    /// so it lost its lap (known issue #223).
    let landed: Bool

    /// Opens the paywall.
    let open: () -> Void

    /// Once up, the rim runs its lap (``PremiumRim``). The card's own, so the lap belongs to its arrival.
    @State private var lit = false

    var body: some View {
        Group {
            if let status = premium.state.status, status.isPremium {
                held(status)
            } else {
                offer
            }
        }
        .onChange(of: landed, initial: true) { _, landed in
            if landed { lit = true }
        }
    }

    private var offer: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                // White: in the card's lit corner cyan read 2.88:1 (step 1's walk, Task 8; the
                // owner's ruling R4). The rim carries the colour.
                Image(systemName: "sparkles")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    title
                    Text("Extras for the way you drink. Logging water stays free.", bundle: strings)
                        .cardNote()
                }
            }
            previews
            Button(action: open) {
                Text("See Premium", bundle: strings)
                    .font(.body.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: PremiumCardStyle.buttonHeight)
                    .primarySurface(in: Capsule())
            }
            .buttonStyle(PressStyle())
        }
        // `.frosted` and `.raised`, matching every sibling on this screen, and Premium's rim.
        .settingsCard()
        .premiumRim(lit: lit)
    }

    /// The card's name. At the accessibility sizes it is a lockup of two lines, each kept whole and
    /// shrunk rather than broken: in one `Text` beside the glyph it was hyphenated "Water-Buddy" (the
    /// walk, W6; rule `65-accessibility`). Spoken as one name either way.
    @ViewBuilder
    private var title: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                Text("WaterBuddy", bundle: strings).cardTitle()
                Text("Premium", bundle: strings).cardTitle()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("WaterBuddy Premium", bundle: strings))
        } else {
            Text("WaterBuddy Premium", bundle: strings)
                .cardTitle()
        }
    }

    /// What the sets add, as a glyph over a caption — decoration, with no pane of its own (plan S7);
    /// the paywall names each in full. At the accessibility sizes a glyph beside a caption, one to a
    /// row: three abreast, the captions broke mid-word (the walk, W5).
    private var previews: some View {
        let column = typeSize.isAccessibilitySize
        let layout = column
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        let item = column
            ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
        return layout {
            ForEach(PaywallView.shownSets(debug: PaywallView.isDebug).flatMap(\.features), id: \.self) { feature in
                if let caption = feature.caption(in: strings) {
                    item {
                        // Set as text, a glyph has a baseline, and the row aligns on it: the glyphs
                        // sit on one line and the captions start on one, whatever a glyph's shape —
                        // `sparkles` stands taller than the rest (the walk, W1).
                        Text(Image(systemName: feature.symbol))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(aurora.accent)
                        Text(caption)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func held(_ status: PremiumAccess.Status) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("You have Premium.", bundle: strings)
                .cardTitle()
                .padding(.bottom, 6)
            if let line = status.line(in: strings, locale: locale, now: premium.now()) {
                Text(line)
                    .cardNote()
            }
            // Apple's sheet manages a subscription — beside a lifetime purchase too — and is not
            // offered where it does not work (the final review's minors 3 and 6).
            if premium.holdsSubscription, premium.canManage {
                cardButton("Manage Subscription") {
                    Task { await premium.manage() }
                }
            }
        }
        // `.frosted` and `.raised`, matching every sibling on this screen, and Premium's rim.
        .settingsCard()
        .premiumRim(lit: lit)
    }

    /// The reminders card's capsule — glass: managing is not the screen's main action.
    private func cardButton(_ key: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(key, bundle: strings)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .liquidGlass(in: Capsule(), density: .sheer, elevation: .resting, interactive: true)
        }
        .buttonStyle(PressStyle())
        .padding(.top, 12)
    }
}

/// The card's own measure.
private enum PremiumCardStyle {
    /// The primary buttons' 56 (rule `65-accessibility`).
    static let buttonHeight: CGFloat = 56
}

// MARK: - The goal editor

/// The daily goal, editable after setup.
///
/// It offers ``WelcomeView/goalRange`` — the same 1,000–4,000, in the same 100 ml steps, that
/// the welcome offers. Those numbers are a *menu* and not the store's limit, and the two screens that ask
/// have to offer the identical one: a range narrower here than at setup would strand a user at a
/// goal they had already chosen and could no longer reach.
///
/// It shares setup's readout *idiom* — monospaced digits, a ratio-sized unit, a numeric transition,
/// an accent slider — but arranges it as a settings row rather than as a hero, because on
/// the welcome's goal step that card is the whole page and here it is one of four. It wears `remindersCard`'s
/// `.raised` elevation for the same reason (rule `60-design-system`).
///
/// **The current goal arrives through `init`, not through `.task`.** A `@State` seeded after the
/// first frame renders ``DataManager/defaultDailyGoal`` and then snaps, so a user whose goal is
/// 3,500 would watch it jump up from 2,000 every time Settings opened. History's serving sheet
/// takes its serving as an `init` parameter for the identical reason.
///
/// **And a goal re-read after that arrives through `onChange`.** `SettingsView` re-reads the model
/// as it appears, after this card has copied it, and a `@State` ignores every later `init` value —
/// so a goal written meanwhile would otherwise stand on the screen beside the model's. Never under
/// a finger: a drag in flight is the user's, and it commits its own value when it ends. The copy
/// writes nothing and plays nothing: ``commitIfChanged()`` finds the model already holding it, and
/// the step tick is bumped only by the slider.
private struct GoalCard: View {

    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.volumeUnit) private var unit

    @Environment(DataManager.self) private var manager
    @Environment(\.aurora) private var aurora

    /// The amount under the finger, in millilitres, held as an `Int` for the same reason every
    /// other volume in this product is one. The `Double` a `Slider` demands exists only inside
    /// ``sliderValue`` and is rounded away on the way back out.
    @State private var goal: Int

    /// Whether a drag is in flight. Load-bearing rather than cosmetic — it is what makes one
    /// gesture one write. See ``commitIfChanged()``.
    @State private var isDragging = false

    /// Bumped on a committed change, so the haptic fires on the change rather than on the touch.
    @State private var commits = 0

    /// Bumped each time a drag moves the goal by a step: the tick under the finger. A counter the
    /// slider bumps, not the goal itself, so a goal the card takes from a re-read never ticks
    /// (rule `60-design-system`, *Haptics*).
    @State private var steps = 0

    /// The canvas's 36-pt figure, scaled as a title is.
    @ScaledMetric(relativeTo: .title) private var readoutSize: CGFloat = 36

    /// The canvas sets *ml* at 17 pt beside its 36-pt figure.
    private static let unitRatio: CGFloat = 17 / 36

    init(currentGoal: Int) {
        _goal = State(initialValue: currentGoal)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            readoutRow
            slider
        }
        // `.frosted` and `.raised`, matching `remindersCard`: the panes on this screen are lit
        // by the same light, and a one-off density here would be a second one.
        .settingsCard()
        .sensoryFeedback(Haptics.confirm, trigger: commits)
        .sensoryFeedback(Haptics.select, trigger: steps)
        .onChange(of: manager.dailyGoal) { _, stored in
            guard !isDragging else { return }
            goal = stored
        }
    }

    private var readoutRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Daily goal", bundle: strings)
                .cardTitle()
                // Drawn when a change has been saved. The slider has no Save button, so until
                // now only the haptic said the goal had been kept.
                .savedTick(commits)

            Spacer(minLength: 12)

            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(unit.shown(goal), format: .number)
                    // Bounded so the largest accessibility sizes cannot push the figure through
                    // the edges of the card containing it (rule `65-accessibility`).
                    .font(.system(size: min(readoutSize, 48), weight: .bold, design: .rounded))
                    .tracking(-0.8)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(unit.shown(goal))))

                // Sized as a ratio of the figure it annotates, never with its own text style: a
                // fixed style and a scaled figure cross over at the accessibility sizes and the
                // unit ends up larger than the number.
                Text(LocalizedStringKey(unit.key("ml")), bundle: strings)
                    .font(.system(size: min(readoutSize, 48) * Self.unitRatio, weight: .semibold, design: .rounded))
                    // The canvas's 0.9: 7.76 / 10.38 / 7.82:1 on iOS 27.0 / 26.5 / 18.6
                    // (`docs/DESIGN.md`, *Settings, measured*).
                    .foregroundStyle(.white.opacity(0.9))
            }
            .animation(.smooth(duration: 0.35), value: goal)
            // The figure under the finger: a little larger while the slider is held, and it
            // lands back when it is let go. From its trailing edge, which is where it is pinned.
            .scaleEffect(isDragging ? 1.06 : 1, anchor: .trailing)
            .animation(Motion.land, value: isDragging)
        }
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
        // The slider below is labelled *and* valued, so it already announces both of these as one
        // sentence; left visible they are two more stops saying the same thing. Safe to hide as a
        // group — unlike the widget's hero, this row holds no control, the slider is its sibling
        // (rule `65-accessibility`).
        .accessibilityHidden(true)
    }

    private var slider: some View {
        VStack(spacing: 8) {
            Slider(
                value: sliderValue,
                in: Double(WelcomeView.goalMenu(in: unit).range.lowerBound)...Double(WelcomeView.goalMenu(in: unit).range.upperBound),
                step: Double(WelcomeView.goalMenu(in: unit).step),
                onEditingChanged: { editing in
                    isDragging = editing
                    if !editing { commitIfChanged() }
                }
            )
            .tint(aurora.accent)
            // A `Slider`'s stock VoiceOver value is a percentage of its range, which here would
            // announce "50%" for 2,500 ml — a number that appears nowhere in the product.
            .accessibilityLabel(Text("Daily water goal", bundle: strings))
            .accessibilityValue(strings.localized(unit.key("%1$d millilitres"), unit.shown(goal), locale: locale))

            HStack {
                Text(WelcomeView.goalMenu(in: unit).range.lowerBound, format: .number)
                Spacer()
                Text(WelcomeView.goalMenu(in: unit).range.upperBound, format: .number)
            }
            .font(.footnote.weight(.semibold))
            .monospacedDigit()
            // The canvas's 0.88, measured at 5.35 / 7.06 / 5.50:1 on iOS 27.0 / 26.5 / 18.6, the
            // worst frame of a minute (`docs/DESIGN.md`, *Settings, measured*). They were 0.6
            // until that read under 4.5:1 on Apple's glass, then 0.75.
            .foregroundStyle(.white.opacity(0.88))
            // The slider already announces where it is and what it can reach; as VoiceOver stops
            // these are bare numbers with nothing to attach them to.
            .accessibilityHidden(true)
        }
        .onChange(of: goal) { _, _ in
            // **A VoiceOver adjustment is not a drag.** `onEditingChanged` is documented for the
            // drag gesture, and a goal that can only be committed by dragging is a goal a
            // VoiceOver user cannot change at all — so a change arriving with no drag in flight
            // commits here instead.
            //
            // The guard is the other half: during a drag `isDragging` is true, so the fifteen
            // steps between 2,000 and 3,500 stay **one** write, one widget reload and one
            // reminder re-plan rather than fifteen of each.
            guard !isDragging else { return }
            commitIfChanged()
        }
    }

    /// Writes the goal through the model — once, and only when it has actually moved.
    ///
    /// ``DataManager/dailyGoal``'s equality guard would absorb a redundant call anyway. The guard
    /// here is what keeps the *haptic* honest: it fires on a change, not on a touch that ended
    /// where it started.
    private func commitIfChanged() {
        guard goal != manager.dailyGoal else { return }
        // One call. The model clamps, writes through, invalidates observers, rings the widget
        // doorbell and re-plans the day's reminders — none of which is this view's business to
        // repeat (rule `20-state`).
        manager.saveDailyGoal(ml: goal)
        commits += 1
    }

    /// Bridges the `Int` this view holds to the `BinaryFloatingPoint` a `Slider` requires.
    ///
    /// The `step` already snaps the value; `rounded()` is what stops floating-point dust from
    /// turning 2,500 into 2,499.9999999, which truncation would then read as 2,499.
    ///
    /// Only the slider writes through here, so this is where a step is counted — under a finger
    /// only: a VoiceOver adjustment commits at once and takes `confirm`'s haptic for itself.
    /// In the unit's figures: in fluid ounces over the ounce menu, keeping the figure set only when it moved — a goal
    /// kept in millilitres reads its shown ounces and is never rewritten by being shown (rule `50-views`).
    private var sliderValue: Binding<Double> {
        Binding(
            get: { Double(unit.shown(goal)) },
            set: { value in
                let stepped = Int(value.rounded())
                guard stepped != unit.shown(goal) else { return }
                goal = unit.kept(stepped)
                if isDragging { steps += 1 }
            }
        )
    }
}

// MARK: - The quick-add vessels

/// The three amounts the Home tab's quick-add row logs.
///
/// **The Glass is also what the widget's button, Siri's phrase and the Control Center control
/// log**, which is the one thing about this card a user could not otherwise discover — so it is
/// stated on the card rather than left to be found by arithmetic, and by the vessel's name, which
/// is what the row above it says. That sentence is the replacement for what used to be a
/// compile-time guarantee: the amount was a constant both front doors spelled, and it is now a
/// stored value every one-tap door reads (``DataManager/usualServing(in:)``).
///
/// **The rows are ``VesselSliders``**, which the welcome's vessels step draws too. This card keeps
/// what is Settings' own: the title, the note, the save as a slider is let go, the re-read, and the
/// saved tick.
///
/// Three sliders stacked is affordable here only because `SettingsView` wraps its content in the
/// `GeometryReader`/`ScrollView`/`minHeight` shape rule `65-accessibility` prescribes — at the
/// accessibility sizes the card grows and the screen scrolls, rather than the stack compressing and
/// its text truncating, which is exactly how the week card shipped a bug earlier in this session.
private struct ServingsCard: View {

    @Environment(\.strings) private var strings
    @Environment(DataManager.self) private var manager

    /// The three amounts under the finger. Seeded through `init` rather than in `.task` or
    /// `.onAppear`, and re-seeded from a re-read, for the reasons ``GoalCard`` is (rule `50-views`).
    @State private var amounts: [Int]

    /// Whether a drag is in flight — what makes one gesture one write. See ``commitIfChanged()``.
    @State private var isDragging = false

    /// Bumped on a committed change, so the haptic fires on the change rather than on the touch.
    @State private var commits = 0

    /// Whether the library is a holder's, locked or not offered (``PremiumAccess/Gate``).
    let gate: PremiumAccess.Gate
    /// Opens the library sheet, for a holder.
    let openLibrary: () -> Void
    /// Opens the paywall, for anyone else.
    let openPaywall: () -> Void

    init(current: [Int], gate: PremiumAccess.Gate, openLibrary: @escaping () -> Void, openPaywall: @escaping () -> Void) {
        _amounts = State(initialValue: current)
        self.gate = gate
        self.openLibrary = openLibrary
        self.openPaywall = openPaywall
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Quick-add vessels", bundle: strings)
                .cardTitle()
                // Drawn when a vessel's new amount has been saved (``SavedTick``).
                .savedTick(commits)

            // Home's own three — a library's names and glyphs, or the standard three (D14).
            VesselSliders(amounts: $amounts, vessels: manager.vessels.home) { editing in
                isDragging = editing
                if !editing { commitIfChanged() }
            }

            if gate != .hidden {
                Hairline()
                Button {
                    gate == .open ? openLibrary() : openPaywall()
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Your vessels", bundle: strings).cardTitle()
                            Text("Add your own, and choose which three stand on Home", bundle: strings).cardNote()
                        }
                        Spacer(minLength: 8)
                        Image(systemName: gate == .open ? "chevron.right" : "lock.fill")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Text("Your vessels", bundle: strings))
                .accessibilityValue(gate == .locked ? strings.localizedString(forKey: "Premium", value: nil, table: nil) : "")
                .accessibilityHint(Text("Add your own, and choose which three stand on Home", bundle: strings))
            }
            if SettingsView.offersStandardVessels(gate: gate, library: manager.vessels) {
                Button {
                    manager.useStandardVessels()
                    commits += 1
                } label: {
                    Text("Use the standard vessels", bundle: strings)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityHint(Text("Puts Cup, Glass and Bottle back on Home. Your own vessels stay.", bundle: strings))
            }

            VStack(alignment: .leading, spacing: 16) {
                Hairline()
                Text("The middle one is your Glass: your widget, Siri, Control Center, reminders and your watch log it.", bundle: strings)
                    .cardNote()
            }
        }
        .settingsCard()
        .sensoryFeedback(Haptics.confirm, trigger: commits)
        .onChange(of: manager.servings) { _, stored in
            guard !isDragging else { return }
            amounts = stored
        }
        .onChange(of: amounts) { _, _ in
            // A VoiceOver adjustment is not a drag, so a change arriving with no drag in flight
            // commits here — otherwise a vessel could only be edited by dragging, which a VoiceOver
            // user cannot do. The guard keeps a whole drag to one write (rule `50-views`); a re-read
            // arrives here too, and finds the model already holding it.
            guard !isDragging else { return }
            commitIfChanged()
        }
    }

    /// One call into the model, only when something actually moved.
    ///
    /// The setter clamps each vessel, guards on equality, writes through and rings the widget
    /// doorbell — none of which is this view's to repeat (rule `20-state`). The guard here keeps the
    /// *haptic* honest: it fires on a change, not on a touch that ended where it started.
    private func commitIfChanged() {
        guard amounts != manager.servings else { return }
        manager.servings = amounts
        commits += 1
    }
}

// MARK: - The cards' type

/// What every card on this screen shares: the canvas's *Settings* board, read from its source
/// (`docs/superpowers/plans/2026-10-13-premium-redesign-stage-4.md`).
///
/// **One place, because the cards had drifted apart.** The four titles were drawn in two styles and
/// the three notes in three, each card spelling its own (spec 2026-10-09 §7). The notes share the
/// 15-pt style although the canvas draws the language footnote at 13: the spec says one, and the
/// owner chose it (2026-10-13, S1).
private enum SettingsStyle {

    /// Every card's title — 17-pt semibold at the ordinary size.
    static let title: Font = .body.weight(.semibold)

    /// The sentence under a card's controls: the vessels note, the reminders explanation, the
    /// language footnote.
    static let note: Font = .subheadline

    /// The canvas's 0.92. The tightest of the three notes, the reminders explanation — its first
    /// line starts at the card's sheen — measured 4.89 / 6.37 / 4.93:1 on iOS 27.0 / 26.5 / 18.6,
    /// the worst frame of a minute (`docs/DESIGN.md`, *Settings, measured*).
    static let noteOpacity = 0.92

    /// Inside every card, on every side.
    static let cardPadding: CGFloat = 20

    /// Between two cards.
    static let cardGap: CGFloat = 16

    /// From the title to the first card.
    static let headerGap: CGFloat = 20

    /// The privacy policy's link, on the aurora under the cards: the paywall's footer link — a
    /// semibold footnote — at the notes' opacity, with the backdrop's halo.
    static let link: Font = .footnote.weight(.semibold)

    /// The link's 44 floor (rule `65-accessibility`).
    static let linkHeight: CGFloat = 44
}

private extension Text {

    /// A card's title, in the one style all four share.
    func cardTitle() -> Text {
        font(SettingsStyle.title).foregroundStyle(.white)
    }

    /// A card's note, in the one style all three share. It wraps rather than truncates: the card
    /// sits in a `ScrollView`, but a `Text` still gives up lines before it pushes back when the
    /// stack is tight.
    func cardNote() -> some View {
        font(SettingsStyle.note)
            .foregroundStyle(.white.opacity(SettingsStyle.noteOpacity))
            .fixedSize(horizontal: false, vertical: true)
    }
}

private extension View {

    /// A card: the canvas's padding, the full width, and the screen's one glass —
    /// `.frosted` + `.raised` on every card, since siblings on one screen share a pair
    /// (rule `60-design-system`) and every card carries sentence-length text.
    func settingsCard(interactive: Bool = false) -> some View {
        padding(SettingsStyle.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(density: .frosted, elevation: .raised, interactive: interactive)
    }
}

// MARK: - Saved

/// A tick that draws itself when a change has been saved, stays a moment, and fades.
///
/// The goal and the vessels are saved when their slider is let go. There is no Save button to
/// press, so until this only the haptic said a change had been kept — and a haptic says nothing
/// on a phone lying on a desk.
///
/// A stroke trimmed from nothing to whole, so it is seen being drawn; it lands
/// (``Motion/land``). Decoration: the slider beside it speaks its own value, so this is hidden
/// from accessibility (rule `65-accessibility`).
private struct SavedTick: View {
    @Environment(\.aurora) private var aurora


    /// How many times the card has saved. Zero is the card as it opens, and draws nothing.
    let commits: Int

    /// How long the tick stays before it fades.
    private static let stay: Duration = .milliseconds(1_600)

    @State private var shown = false

    /// A real magnitude, capped at its use site (rule `65-accessibility`).
    @ScaledMetric(relativeTo: .body) private var scaledSize: CGFloat = 16

    private var size: CGFloat { min(scaledSize, 26) }

    var body: some View {
        CheckShape()
            .trim(from: 0, to: shown ? 1 : 0)
            .stroke(aurora.accent, style: StrokeStyle(lineWidth: size * 0.16, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size * 0.75)
            .opacity(shown ? 1 : 0)
            // Drawn on the way in, faded on the way out.
            .animation(shown ? Motion.land : Motion.settle, value: shown)
            .accessibilityHidden(true)
            .task(id: commits) {
                guard commits > 0 else { return }
                shown = true
                // Cancelled by the next save, which starts the wait again with the tick still
                // drawn — and asked again after the wait, for a save that landed in the turn
                // it ended (rule `43-concurrency`).
                do { try await Task.sleep(for: Self.stay) } catch { return }
                guard !Task.isCancelled else { return }
                shown = false
            }
    }
}

private extension View {

    /// Draws ``SavedTick`` just past this view's trailing edge, for a card that has saved
    /// `commits` times.
    ///
    /// **Over the row and not in it.** As a member of the row it took its width whether or not
    /// it was showing, and the line beside it — a goal's figure, in a row that is already
    /// tight in Russian — was the one that gave it up.
    func savedTick(_ commits: Int) -> some View {
        overlay(alignment: .trailing) {
            SavedTick(commits: commits)
                // The overlay's trailing guide is eight points before its own leading edge:
                // aligned to this view's trailing edge, it stands that far after it.
                .alignmentGuide(.trailing) { $0[.leading] - 8 }
        }
    }
}

/// A check mark as one stroke, short arm first, so that trimming it draws it the way a hand
/// would.
private struct CheckShape: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

// MARK: - Preview

#Preview {
    // A throwaway suite *and* an in-memory store, so the canvas never touches the real App Group.
    // Omitting `modelContainer:` resolves the live `WaterBuddy.store` (rule `50-views`).
    let defaults = UserDefaults(suiteName: "preview.waterbuddy.settings")!
    defaults.removePersistentDomain(forName: "preview.waterbuddy.settings")

    let manager = DataManager(
        defaults: defaults,
        modelContainer: try! ModelContainer(
            for: WaterLog.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ),
        reloadWidgets: {},
        // Never ring the real notification centre from a canvas.
        rescheduleReminders: { _ in },
        // Never reach a real WCSession from a canvas.
        publishWrist: { _ in }
    )

    // A goal that is *not* the default, so the canvas shows `GoalCard` seeding from the model
    // rather than from `defaultDailyGoal` — the bug an `.task`-seeded `@State` would hide.
    manager.saveDailyGoal(ml: 2_500)

    // The backdrop is `RootTabView`'s in the app; alone on the canvas the screen stands on one.
    return SettingsView().background { AuroraBackground() }.environment(manager).environment(PremiumStore(source: .silent())).environment(HealthMirror(manager: manager, source: .silent()))
        // A canvas never reaches ActivityKit.
        .environment(LiveWater(manager: manager, source: .silent()))
}
