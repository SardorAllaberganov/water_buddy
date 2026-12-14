//
//  PremiumSet.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 21/10/26.
//

import Foundation

/// The sets Premium sells — one case per set (`docs/ROADMAP.md` §5, *Sold as sets*).
///
/// **A case is not a sale.** ``isOnSale`` says whether every feature a set lists is built. Only a set
/// on sale turns the paywall on in a Release build (``PaywallView/isOffered(arguments:)``), and only
/// those are listed there; a DEBUG build launched to offer the paywall lists every set, so it can be
/// seen whole while its features are still being built (spec
/// `2026-10-21-premium-paywall-and-monthly-design.md` §3.6, amending the foundation's *no case*).
///
/// `nonisolated`, so the switch reads it from off the main actor (rule `43-concurrency`).
nonisolated enum PremiumSet: CaseIterable, Sendable, Equatable {

    // **Declared in the paywall's order**, which lists the sets as they are declared (``onSale``): since 1.6, by what
    // people pay for — make it yours, caffeine, coached, understand, export (spec
    // `2026-12-14-after-the-competitor-report-design.md` §5.2, D3). The competitor report found people pay for a look
    // of their own and a plan to drink by, and least for history.

    /// Set C — themes, app icons, your vessels (spec `2026-11-22-set-c-design.md`).
    case personal

    /// Caffeine, a set of its own: milligrams from coffee and tea, a daily limit and a cut-off reminder (spec
    /// `2026-11-28-caffeine-design.md` R5, D9).
    case mindful

    /// Set B — the quiet days, the pace line, reminders only when behind (spec `2026-10-30-coaching-design.md`).
    /// Since 1.6 the schedule's hours and interval are free and its quiet days are the set's (spec
    /// `2026-12-14-after-the-competitor-report-design.md` §5.1).
    case coached

    /// Set A — month view and full history, patterns, personal insights, the monthly recap.
    case understand

    /// Export, sold beside the sets (`docs/ROADMAP.md` §5; spec `2026-11-01-export-design.md` D11).
    case portable

    /// One thing a set does, as the paywall and the Settings card name it.
    nonisolated enum Feature: CaseIterable, Sendable, Hashable {
        case monthView, patterns, insights, recap
        case quietDays, pace, onlyWhenBehind
        case export
        case themes, appIcons, vessels
        case caffeine

        /// The paywall row's title.
        func title(in strings: Bundle) -> String {
            strings.localizedString(forKey: titleKey, value: nil, table: nil)
        }

        /// The paywall row's one line.
        func line(in strings: Bundle) -> String {
            strings.localizedString(forKey: lineKey, value: nil, table: nil)
        }

        /// The Settings card's caption for its preview — `nil` for the recap, which the card does
        /// not preview.
        func caption(in strings: Bundle) -> String? {
            captionKey.map { strings.localizedString(forKey: $0, value: nil, table: nil) }
        }

        /// The row's glyph. `PremiumSetTests` proves each resolves: an unknown symbol draws nothing.
        var symbol: String {
            switch self {
            case .monthView: "calendar"
            case .patterns: "chart.bar.fill"
            case .insights: "sparkles"
            case .recap: "doc.text.image"
            // iOS 14: a day without its reminders.
            case .quietDays: "moon.zzz.fill"
            case .pace: "speedometer"
            case .onlyWhenBehind: "bell.badge"
            case .export: "square.and.arrow.up"
            // All three iOS 14 to 17, read from SF Symbols' own availability table.
            case .themes: "paintpalette.fill"
            case .appIcons: "apps.iphone"
            case .vessels: "waterbottle.fill"
            // iOS 13: Home's caffeine line draws the same bolt.
            case .caffeine: "bolt.fill"
            }
        }

        private var titleKey: String {
            switch self {
            case .monthView: "Month view and full history"
            case .patterns: "Your patterns"
            // Never *Apple Intelligence*: Apple's marks are not part of a feature's name, and the model
            // writes only in English — a Russian or Uzbek user reads WaterBuddy's own sentences (spec
            // `2026-10-23-insights-design.md` §3.9, the owner's ruling closing #164's naming half).
            case .insights: "Personal insights"
            case .recap: "A monthly recap"
            case .quietDays: "Quiet days"
            case .pace: "A pace line"
            case .onlyWhenBehind: "Reminders only when behind"
            case .export: "Export your servings"
            case .themes: "Themes"
            case .appIcons: "App icons"
            case .vessels: "Your vessels"
            case .caffeine: "Caffeine"
            }
        }

        private var lineKey: String {
            switch self {
            case .monthView: "Every day you have logged, a month at a glance"
            case .patterns: "When you drink, weekdays against weekends"
            case .insights: "Each week, from your own figures, on your iPhone"
            case .recap: "Your month in one card, yours to share"
            case .quietDays: "No reminders on the days you choose"
            case .pace: "Where you should be by now, on Home"
            case .onlyWhenBehind: "A nudge only when you need one"
            case .export: "Every serving as a CSV file, yours to keep"
            case .themes: "Four new skies for the app, its widgets and your Watch"
            case .appIcons: "An icon to match, on your Home Screen"
            case .vessels: "Your own cups and bottles, named by you"
            case .caffeine: "Counted from coffee and tea, with a limit and a cut-off"
            }
        }

        private var captionKey: String? {
            switch self {
            case .monthView: "Month view"
            case .patterns: "Patterns"
            // History's own word for the mode, so the card and the switch name it alike.
            case .insights: "Insights"
            case .recap: nil
            // D10 (spec `2026-10-30-coaching-design.md`): the card keeps set A's three previews; four abreast
            // break at the ordinary sizes. The paywall names set B's in full.
            case .quietDays, .pace, .onlyWhenBehind, .export, .themes, .appIcons, .vessels, .caffeine: nil
            }
        }
    }

    /// What the set does, in the order the paywall lists it.
    var features: [Feature] {
        switch self {
        case .understand: [.monthView, .patterns, .insights, .recap]
        case .coached: [.quietDays, .pace, .onlyWhenBehind]
        case .portable: [.export]
        case .personal: [.themes, .appIcons, .vessels]
        case .mindful: [.caffeine]
        }
    }

    /// Whether every feature the set lists is built. **Set A went on sale in step 5**, with the recap
    /// (spec `2026-10-24-monthly-recap-design.md` §3.8); a Release build offers it only once the privacy
    /// policy's address is set (`PaywallView.isOffered(arguments:)`). **Set B went on sale with the pace
    /// line**, its last feature (spec `2026-10-30-coaching-design.md`). Export went on sale as it was built.
    /// **Set C went on sale with the icons**, its last feature (spec `2026-11-22-set-c-design.md`, D22). **Caffeine
    /// goes on sale as it is built**, as export did (spec `2026-11-28-caffeine-design.md` R5).
    var isOnSale: Bool {
        switch self {
        case .understand: true
        case .coached: true
        case .portable: true
        case .personal: true
        case .mindful: true
        }
    }

    /// The sets on sale, in declaration order: the paywall's.
    static let onSale: [PremiumSet] = allCases.filter(\.isOnSale)
}
