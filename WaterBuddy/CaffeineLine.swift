//
//  CaffeineLine.swift
//  WaterBuddy
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import SwiftUI

/// A day's caffeine against the limit (spec `2026-11-28-caffeine-design.md` R3, §7): *Caffeine 140 of 400 mg*, or
/// past the limit *Caffeine 460 mg, 60 over*. Home draws it under the pace line and History under its heading, for
/// Premium on a day with caffeine — two screens, so it is a file of its own (rule `50-views`).
///
/// **Over is said in words**, never by colour alone (rule `65-accessibility`): the line keeps the pace line's white,
/// and only its words change. One element, labelled *Caffeine* and spoken in milligrams with their plural forms; the
/// drawn figures are grouped, the spoken ones counted (rule `50-views`).
struct CaffeineLine: View {

    /// The day's caffeine, from the model (``DataManager/caffeineToday`` or ``DataManager/caffeine(onDay:)``).
    let milligrams: Int
    let limit: Int

    @Environment(\.strings) private var strings
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: PremiumSet.Feature.caffeine.symbol)
                .accessibilityHidden(true)
            Text(drawn)
        }
        // The pace line's measured style: full white, the screen's smallest text.
        .font(.footnote.weight(.medium))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .legibleOnBackdrop()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Caffeine", bundle: strings))
        .accessibilityValue(spoken)
    }

    private var over: Int { milligrams - limit }

    private var drawn: String {
        over > 0
            ? strings.figure("Caffeine %1$@ mg, %2$@ over", milligrams, over, locale: locale)
            : strings.figure("Caffeine %1$@ of %2$@ mg", milligrams, limit, locale: locale)
    }

    private var spoken: String {
        over > 0
            ? strings.localized("%1$d milligrams, %2$d over your limit", milligrams, over, locale: locale)
            : strings.localized("%1$d of %2$d milligrams", milligrams, limit, locale: locale)
    }
}
