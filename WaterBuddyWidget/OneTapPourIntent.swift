//
//  OneTapPourIntent.swift
//  WaterBuddyWidget
//

import AppIntents

/// The one-tap pour, as the widget extension names it: the Home Screen widget's button, the Lock Screen rectangle's and
/// the Control Center control, since 1.6 (rule `40-widget`, *The one-tap pour*; spec
/// `2026-12-14-after-the-competitor-report-design.md` §5.4).
///
/// **The twin of the app's `OneTapPourIntent`, and not meant to run.** iOS runs a `LiveActivityIntent` in the app's
/// process, whose copy logs the pour where the Live Activity and the Watch can follow it; this one is here so the
/// buttons this extension draws can name the intent. The two keep one title, one `@Parameter`, `isDiscoverable = false`,
/// `openAppWhenRun = false` and `.alwaysAllowed`.
///
/// **Should iOS ever run this copy, the pour still lands**, as it did before 1.6: its `perform()` hands the amount to
/// `AddWaterIntent`, the extension's write door, rather than doing nothing as the Live Activity's twin does. A widget
/// tap is the app's most common pour, and a press that logged nothing would be lost water no one could see.
struct OneTapPourIntent: LiveActivityIntent {

    // `let`, not `var`, as on `AddWaterIntent`: a `static var` on a `Sendable` type is nonisolated global mutable state.
    static let title: LocalizedStringResource = "Log a Glass"

    static let isDiscoverable = false

    static let openAppWhenRun = false

    static let authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    @Parameter(title: "Amount", default: 250, inclusiveRange: (1, 100_000))
    var amount: Int

    init() {}

    /// Built while the widget's view is, from the snapshot's serving. Nothing else happens here: the extension's
    /// `AddWaterIntent` opens the watch link only if this copy runs.
    init(amount: Int) {
        self.amount = amount
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        _ = try await AddWaterIntent(amount: amount).perform()
        return .result()
    }
}
