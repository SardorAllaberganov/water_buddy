//
//  WristUnitTests.swift
//  WaterBuddyWatchTests
//
//  The watch in fluid ounces (spec `2026-12-15-release-1-7-design.md` §3.5).
//

import Foundation
import Testing
@testable import WaterBuddyWatch

/// One language's strings as the watch ships them: `Bundle.main` here is `WaterBuddyWatch.app`, as in
/// `WristViewLogicTests`.
private func shipped(_ language: String) -> Bundle? {
    Bundle.main.url(forResource: language, withExtension: "lproj").flatMap(Bundle.init(url:))
}

/// A mirror from a phone that showed `unitCode`, or from one older than 1.7 when it is `nil`.
private func mirror(unitCode: String?, servings: [Int] = [148, 237, 503]) -> WristMirror {
    WristMirror(
        schemaVersion: WristMirror.currentSchemaVersion, currentWater: 0, dailyGoal: 2_000, servings: servings,
        languageCode: nil, isGoalSet: true, composedAt: Date(timeIntervalSince1970: 0),
        phoneDayStart: Date(timeIntervalSince1970: 0), phoneDayEnd: nil, acked: [], unitCode: unitCode
    )
}

/// The watch draws the phone's unit, as the mirror carries it; millilitres for an older phone's mirror, which it composed
/// in millilitres; and before its first mirror the watch's own region. Its row pours what it shows, and its line and its
/// faces never read the goal's figure early. Worked by hand: 2,000 ml shows 68 fl oz and 1,240 ml 42; the standard 150,
/// 250 and 500 ml pour 148, 237 and 503 ml — 5, 8 and 17 fl oz, kept. Not `@MainActor`, as `WristViewLogicTests` is not.
struct WristUnitTests {

    @Test func theWatchDrawsThePhonesUnitOrItsOwnRegionBeforeTheFirstMirror() {
        #expect(WristPlan.unit(of: nil, measurementSystem: .us) == .fluidOunces)
        #expect(WristPlan.unit(of: nil, measurementSystem: .metric) == .millilitres)
        #expect(WristPlan.unit(of: mirror(unitCode: "floz"), measurementSystem: .metric) == .fluidOunces)
        #expect(WristPlan.unit(of: mirror(unitCode: "ml"), measurementSystem: .us) == .millilitres)
        #expect(WristPlan.unit(of: mirror(unitCode: nil, servings: [150, 250, 500]), measurementSystem: .us) == .millilitres,
                "an older phone's mirror is in millilitres, whatever the watch's region")
    }

    @Test func beforeTheFirstMirrorTheRowPoursTheStandardVesselsInTheWatchsUnit() {
        #expect(WristView.resolveServings(from: nil, unit: .millilitres) == [150, 250, 500])
        #expect(WristView.resolveServings(from: nil, unit: .fluidOunces) == [148, 237, 503])
        #expect(WristView.primary(from: nil, unit: .fluidOunces).amount == 237)
        #expect(WristView.pourRow(from: nil, unit: .fluidOunces).map(\.amount) == [148, 237, 503])
        // A mirror's amounts are the phone's, already poured in its unit, and pass through untouched.
        #expect(WristView.resolveServings(from: mirror(unitCode: "floz"), unit: .fluidOunces) == [148, 237, 503])
    }

    @Test func theFaceCarriesTheMirrorsUnit() throws {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try #require(TimeZone(identifier: "UTC"))
        let now = Date(timeIntervalSince1970: 0)
        let inOunces = WristPlan.face(mirror: mirror(unitCode: "floz"), outbox: [], now: now, calendar: utc,
                                      measurementSystem: .metric)
        #expect(inOunces.unit == .fluidOunces)
        let beforeAnyMirror = WristPlan.face(mirror: nil, outbox: [], now: now, calendar: utc, measurementSystem: .us)
        #expect(beforeAnyMirror.unit == .fluidOunces)
        #expect(beforeAnyMirror.goal == DataManager.defaultDailyGoal, "the unit changes the reading, never the figure kept")
    }

    /// The gallery and the placeholder show nothing stored, so their sample reads the watch's own region, as they read its
    /// own language (#250). Worked by hand: 1,240 of 2,000 ml is 62%, and reads 42 of 68 fl oz.
    @Test func theGallerysFaceDrawsInTheWatchsRegionsUnit() throws {
        let english = try #require(shipped("en"))
        let us = WristPlan.Face.sample(measurementSystem: .us)
        #expect(us.unit == .fluidOunces)
        #expect(us.volumeLine(in: english, locale: AppLanguage.english.locale) == "42 of 68 fl oz")
        #expect(WristPlan.Face.sample(measurementSystem: .metric).unit == .millilitres)
        #expect(WristPlan.Face.sample(measurementSystem: .uk).unit == .millilitres, "the UK measures water in millilitres")
        #expect(us.total == 1_240 && us.goal == 2_000 && us.percentage == 62, "the unit changes the reading, never the figures")
    }

    @Test func theLineAndTheLabelsSayFluidOunces() throws {
        let english = try #require(shipped("en"))
        let en = AppLanguage.english.locale
        let face = WristPlan.Face(total: 1_240, goal: 2_000, unit: .fluidOunces)
        #expect(face.volumeLine(in: english, locale: en) == "42 of 68 fl oz")
        #expect(face.spokenFigures(in: english, locale: en) == "62 percent. 42 of 68 fluid ounces.")
        // Short of the goal the line never reads its figure: 1,997 ml alone would show 68.
        #expect(WristPlan.Face(total: 1_997, goal: 2_000, unit: .fluidOunces).volumeLine(in: english, locale: en)
                == "67 of 68 fl oz")
        #expect(WristPlan.Face(total: 2_000, goal: 2_000, unit: .fluidOunces).volumeLine(in: english, locale: en)
                == "68 of 68 fl oz")

        let glass = WristServing(slot: 1, nameKey: "Glass", customName: nil, symbol: "mug.fill", amount: 237)
        #expect(WristView.amountLabel(glass.amount, unit: .fluidOunces, strings: english, locale: en) == "8 fl oz")
        #expect(WristView.pourLabel(for: glass, unit: .fluidOunces, strings: english, locale: en)
                == "Glass, add 8 fluid ounces")
    }

    /// The phone's own sentence in fluid ounces, in each language, in the form eight takes.
    @Test(arguments: ["en", "ru", "uz", "es-419"])
    func eachButtonSaysFluidOuncesInItsLanguage(language: String) throws {
        let strings = try #require(shipped(language))
        let glass = WristServing(slot: 1, nameKey: "Glass", customName: nil, symbol: "mug.fill", amount: 237)
        let expected = [
            "en": "Glass, add 8 fluid ounces",
            "ru": "Стакан, добавить 8 жидких унций",
            "uz": "Stakan, 8 suyuq unsiya qo‘shish",
            "es-419": "Vaso, agregar 8 onzas líquidas",
        ]
        #expect(WristView.pourLabel(for: glass, unit: .fluidOunces, strings: strings, locale: Locale(identifier: language))
                == expected[language])
    }
}

/// The model resolves the unit the screen and its pour buttons draw in, from the mirror it holds or, before one, from the
/// watch's own region, injected, so no test reads the simulator's.
@MainActor
struct WristModelUnitTests {

    @Test func theModelsUnitIsTheMirrorsOrTheWatchsOwnRegion() throws {
        let name = "test.waterbuddy.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let make = {
            WristModel(defaults: defaults, now: { Date(timeIntervalSince1970: 0) }, measurementSystem: { .us },
                       send: { _ in }, reloadComplication: {})
        }
        #expect(make().unit == .fluidOunces)
        defaults.set(try JSONEncoder().encode(mirror(unitCode: "ml", servings: [150, 250, 500])),
                     forKey: DataManager.Key.wristMirror)
        #expect(make().unit == .millilitres)
    }
}
