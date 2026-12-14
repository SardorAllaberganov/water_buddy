//
//  PremiumSetTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 21/10/26.
//

import Foundation
import Testing
import UIKit
@testable import WaterBuddy

/// Set A as the paywall and the card draw it (spec `2026-10-21-premium-paywall-and-monthly-design.md`
/// §3.6). The suite is not `@MainActor`: the switch reads the sets from off it.
struct PremiumSetTests {

    /// The paywall's order since 1.6, by what people pay for: make it yours, caffeine, coached, understand, export (spec
    /// `2026-12-14-after-the-competitor-report-design.md` §5.2, D3).
    @Test func setAListsItsFourFeaturesInOrder() {
        #expect(PremiumSet.allCases == [.personal, .mindful, .coached, .understand, .portable])
        #expect(PremiumSet.understand.features == [.monthView, .patterns, .insights, .recap])
    }

    /// Set B (spec `2026-10-30-coaching-design.md` §3.4). Since 1.6 its first row is the quiet days: the hours and the
    /// interval are free (spec `2026-12-14-after-the-competitor-report-design.md` §5.1).
    @Test func setBListsItsThreeFeaturesInOrder() {
        #expect(PremiumSet.coached.features == [.quietDays, .pace, .onlyWhenBehind])
    }

    /// Set A went on sale with the recap (spec `2026-10-24-monthly-recap-design.md` §3.8), set B with its last
    /// feature (spec `2026-10-30-coaching-design.md`), set C with the icons (spec `2026-11-22-set-c-design.md`, D22).
    @Test func everySetIsOnSaleNowEveryFeatureIsBuilt() {
        #expect(PremiumSet.understand.isOnSale)
        #expect(PremiumSet.coached.isOnSale)
        #expect(PremiumSet.portable.isOnSale)
        #expect(PremiumSet.personal.isOnSale)
        #expect(PremiumSet.mindful.isOnSale)
        #expect(PremiumSet.onSale == [.personal, .mindful, .coached, .understand, .portable])
    }

    /// D10: Settings' Premium card keeps its three previews — four abreast break at the ordinary sizes.
    @Test func setBsFeaturesAreNotPreviewedOnTheCard() {
        for feature in PremiumSet.coached.features {
            #expect(feature.caption(in: Bundle.main) == nil, "\(feature) would join the card's previews")
        }
    }

    @Test func setBsRowsAreWordedInEveryLanguage() {
        for language in [AppLanguage.english, .russian, .uzbek, .spanish] {
            let strings = language.bundle
            #expect(strings.bundleURL.lastPathComponent == "\(language.code ?? "").lproj")
            for feature in PremiumSet.coached.features {
                let title = feature.title(in: strings), line = feature.line(in: strings)
                #expect(!title.isEmpty && !line.isEmpty)
                #expect(!title.contains { $0.isNumber } && !line.contains { $0.isNumber })
                #expect(language == .english || title != feature.title(in: AppLanguage.english.bundle),
                        "\(language.code ?? ""): \(title) was not translated")
            }
        }
        let english = AppLanguage.english.bundle
        #expect(PremiumSet.Feature.quietDays.title(in: english) == "Quiet days")
        #expect(PremiumSet.Feature.quietDays.line(in: english) == "No reminders on the days you choose")
    }

    /// Sold beside the sets (`docs/ROADMAP.md` §5; spec `2026-11-01-export-design.md` D11).
    @Test func exportStandsAloneOnTheList() {
        #expect(PremiumSet.portable.features == [.export])
        #expect(PremiumSet.Feature.export.caption(in: Bundle.main) == nil, "it would join the card's previews")
        #expect(PremiumSet.Feature.export.symbol == "square.and.arrow.up")
    }

    @Test func exportsRowIsWordedInEveryLanguage() {
        for language in [AppLanguage.english, .russian, .uzbek] {
            let strings = language.bundle
            #expect(strings.bundleURL.lastPathComponent == "\(language.code ?? "").lproj")
            let title = PremiumSet.Feature.export.title(in: strings), line = PremiumSet.Feature.export.line(in: strings)
            #expect(!title.isEmpty && !line.isEmpty)
            #expect(language == .english || title != PremiumSet.Feature.export.title(in: AppLanguage.english.bundle),
                    "\(language.code ?? ""): \(title) was not translated")
        }
        #expect(PremiumSet.Feature.export.title(in: AppLanguage.english.bundle) == "Export your servings")
    }

    /// An unknown symbol draws nothing at all (rule `65-accessibility`).
    @Test @MainActor func everyFeatureGlyphResolves() {
        for feature in PremiumSet.Feature.allCases {
            #expect(UIImage(systemName: feature.symbol) != nil, "\(feature.symbol) draws nothing")
        }
    }

    /// The insights row names Apple's on-device model nowhere, and never *Apple Intelligence*: Apple's
    /// marks are never part of a feature's name, and the model writes only English (spec
    /// `2026-10-23-insights-design.md` §3.9, the owner's ruling on #164).
    @Test func theInsightsRowCarriesNoAppleMark() {
        for language in [AppLanguage.english, .russian, .uzbek] {
            let code = language.code ?? ""
            let strings = language.bundle
            #expect(strings.bundleURL.lastPathComponent == "\(code).lproj", "the \(code) strings did not resolve")
            let feature = PremiumSet.Feature.insights
            for words in [feature.title(in: strings), feature.line(in: strings), feature.caption(in: strings) ?? ""] {
                #expect(!words.contains("Apple Intelligence"), "\(code): \(words)")
                #expect(!words.contains("AI") && !words.contains("ИИ"), "\(code): \(words)")
            }
        }
        #expect(PremiumSet.Feature.insights.title(in: AppLanguage.english.bundle) == "Personal insights")
    }

    @Test func theCardPreviewsEveryFeatureButTheRecap() {
        let strings = Bundle.main
        #expect(PremiumSet.Feature.recap.caption(in: strings) == nil)
        #expect(PremiumSet.Feature.allCases.filter { $0.caption(in: strings) != nil } == [.monthView, .patterns, .insights])
    }

    @Test func setCListsItsThreeFeaturesAndIsOnSale() {
        #expect(PremiumSet.personal.features == [.themes, .appIcons, .vessels])
        #expect(PremiumSet.personal.isOnSale, "on sale with its last step, the icons (D22)")
        #expect(PremiumSet.onSale.contains(.personal))
        #expect(PremiumSet.personal.features.allSatisfy { $0.caption(in: AppLanguage.english.bundle) == nil },
                "the Settings card's three previews are taken (set B's D10)")
    }

    @Test func setCsRowsAreWorded() {
        let english = AppLanguage.english.bundle
        #expect(PremiumSet.Feature.themes.title(in: english) == "Themes")
        #expect(PremiumSet.Feature.appIcons.title(in: english) == "App icons")
        #expect(PremiumSet.Feature.vessels.title(in: english) == "Your vessels")
    }

    /// Caffeine, a set of its own (spec `2026-11-28-caffeine-design.md` R5, D9).
    @Test func caffeineStandsAloneOnTheList() {
        #expect(PremiumSet.mindful.features == [.caffeine])
        #expect(PremiumSet.Feature.caffeine.caption(in: Bundle.main) == nil, "the Settings card's three previews are taken")
        #expect(PremiumSet.Feature.caffeine.symbol == "bolt.fill")
    }

    @Test func caffeinesRowIsWordedInEveryLanguage() {
        let english = AppLanguage.english.bundle
        for language in [AppLanguage.english, .russian, .uzbek, .spanish] {
            let strings = language.bundle
            #expect(strings.bundleURL.lastPathComponent == "\(language.code ?? "").lproj")
            let title = PremiumSet.Feature.caffeine.title(in: strings), line = PremiumSet.Feature.caffeine.line(in: strings)
            #expect(!title.isEmpty && !line.isEmpty)
            #expect(!title.contains { $0.isNumber } && !line.contains { $0.isNumber })
            #expect(language == .english || line != PremiumSet.Feature.caffeine.line(in: english),
                    "\(language.code ?? ""): \(line) was not translated")
        }
        #expect(PremiumSet.Feature.caffeine.title(in: english) == "Caffeine")
        #expect(PremiumSet.Feature.caffeine.line(in: english) == "Counted from coffee and tea, with a limit and a cut-off")
    }
}
