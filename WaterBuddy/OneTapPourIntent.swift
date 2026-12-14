//
//  OneTapPourIntent.swift
//  WaterBuddy
//

import AppIntents

/// The one-tap pour: the Home Screen widget's button, the Lock Screen rectangle's and the Control Center control, since
/// 1.6 (spec `2026-12-14-after-the-competitor-report-design.md` §5.4; rule `40-widget`, *The one-tap pour*).
///
/// **Declared twice under one name, and this is the copy iOS runs.** A `LiveActivityIntent` runs in the app's process,
/// as the Live Activity's own button does (`LiveActivityGlassIntent`) — the one process whose manager reaches the Live
/// Activity, the Watch and an open Home at once (#246, #53, #74). Before 1.6 the buttons ran `AddWaterIntent` in the
/// widget extension, which reaches none of them. The extension declares the same intent so the buttons it draws can
/// name it. The two keep one title, one `@Parameter` and the three properties below.
///
/// **It logs the amount it was made with**: the serving on the snapshot the button was drawn from, so the figure drawn
/// and the amount logged come from one archive (rule `40-widget`, *The write door*). It never reads the Glass again.
/// Its `@Parameter` literals are `AddWaterIntent`'s, because macro arguments must be compile-time constants; neither is
/// the serving or the clamp.
///
/// **Not discoverable**: no Shortcuts action, no Siri, no Spotlight. `AddWaterIntent` stays the amount's action there,
/// with today's limits, and `LogServingIntent` the Glass's.
struct OneTapPourIntent: LiveActivityIntent {

    // `let`, not `var`: a `static var` on a `Sendable` type is nonisolated global mutable state. The Glass's own title,
    // as the Siri phrase and the Live Activity's button have it: the snapshot's serving is the Glass.
    static let title: LocalizedStringResource = "Log a Glass"

    static let isDiscoverable = false

    /// The widget, the Lock Screen and Control Center stay where they are; the pour shows where it was pressed.
    static let openAppWhenRun = false

    /// Logging water on a locked iPhone is harmless, and the press says nothing back (rule `70-privacy`).
    static let authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    @Parameter(title: "Amount", default: 250, inclusiveRange: (1, 100_000))
    var amount: Int

    /// The `AppIntent` requirement, through which iOS builds the intent before decoding the amount over it.
    init() {}

    init(amount: Int) {
        self.amount = amount
    }

    /// The watch link, the pour, the activity and the reminders, each waited for before the launch may be suspended.
    @MainActor
    func perform() async throws -> some IntentResult {
        await LogServingIntent.pourInTheBackground(amount)
        return .result()
    }
}
