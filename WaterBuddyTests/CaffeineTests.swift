//
//  CaffeineTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import Foundation
import Testing
@testable import WaterBuddy

/// Caffeine as a pure value (spec `2026-11-28-caffeine-design.md` §3, R1, R2): a serving's milligrams from its amount
/// and its drink, a day's from its servings, and the stored settings validated whole.
///
/// Deliberately **not** `@MainActor`: `Caffeine` lives in `DataManager.swift`, which every target compiles, so this
/// suite stops compiling if it ever needs the main actor (rule `43-concurrency`).
struct CaffeineTests {

    /// R1, R2: the FDA's and EFSA's 400 mg, and USDA's brewed coffee and black tea per 100 g.
    @Test func theStandardIsTheFDAsLimitAndUSDAsAverages() {
        #expect(Caffeine.standard.limit == 400)
        #expect(Caffeine.standard.coffee == 40)
        #expect(Caffeine.standard.tea == 20)
    }

    @Test func theMenusAreTheSpecs() {
        #expect(Caffeine.limits == Array(stride(from: 50, through: 600, by: 50)))
        #expect(Caffeine.coffeeStrengths == Array(stride(from: 0, through: 250, by: 5)))
        #expect(Caffeine.teaStrengths == Array(stride(from: 0, through: 100, by: 5)))
        #expect(Caffeine.cutoffHours == 10...20)
        #expect(Caffeine.suggestedCutoff == 14)
        #expect(Caffeine.cutoffHours.contains(Caffeine.suggestedCutoff))
        #expect(Caffeine.limits.contains(Caffeine.standard.limit))
        #expect(Caffeine.coffeeStrengths.contains(Caffeine.standard.coffee))
        #expect(Caffeine.teaStrengths.contains(Caffeine.standard.tea))
    }

    @Test func onlyCoffeeAndTeaCarryCaffeine() {
        let standard = Caffeine.standard
        #expect(standard.strength(of: .coffee) == 40)
        #expect(standard.strength(of: .tea) == 20)
        for drink in [Drink.water, .juice, .milk, .other] {
            #expect(standard.strength(of: drink) == 0, "\(drink) carries no caffeine")
            #expect(standard.milligrams(in: 500, of: drink) == 0)
        }
    }

    @Test func aServingCarriesItsAmountTimesItsStrength() throws {
        let standard = Caffeine.standard
        #expect(standard.milligrams(in: 250, of: .coffee) == 100)
        #expect(standard.milligrams(in: 200, of: .tea) == 40)
        #expect(standard.milligrams(in: 330, of: .tea) == 66)

        let espresso = try #require(Caffeine(limit: 400, coffee: 210, tea: 20))
        #expect(espresso.milligrams(in: 30, of: .coffee) == 63)
    }

    /// `(amount × strength + 50) / 100`, in `Int`: to the nearest milligram, a half up.
    @Test func aServingsMilligramsRoundToTheNearest() {
        let standard = Caffeine.standard
        #expect(standard.milligrams(in: 1, of: .coffee) == 0, "0.4 mg")
        #expect(standard.milligrams(in: 2, of: .coffee) == 1, "0.8 mg")
        #expect(standard.milligrams(in: 13, of: .coffee) == 5, "5.2 mg")
        #expect(standard.milligrams(in: 14, of: .coffee) == 6, "5.6 mg")
        #expect(standard.milligrams(in: 25, of: .tea) == 5, "5.0 mg")
        #expect(standard.milligrams(in: 0, of: .coffee) == 0)
        #expect(standard.milligrams(in: -250, of: .coffee) == 0, "a refused amount carries none")
    }

    /// The store clamps a serving to `maximumDailyIntake`; the arithmetic does too, so nothing it is handed traps.
    @Test func anAbsurdServingSaturatesRatherThanTrapping() throws {
        let strongest = try #require(Caffeine(limit: 600, coffee: 250, tea: 100))
        #expect(strongest.milligrams(in: .max, of: .coffee) == DataManager.maximumDailyIntake * 250 / 100)
    }

    @Test func aDaysCaffeineIsItsCoffeeAndTea() {
        let servings: [(amount: Int, drink: Drink)] = [(250, .coffee), (200, .tea), (500, .water), (300, .juice), (250, .milk)]
        #expect(Caffeine.standard.total(of: servings) == 140)
        #expect(Caffeine.standard.total(of: []) == 0)
    }

    /// Each serving is rounded on its own, as its row draws it, so the day's line is the sum of its rows.
    @Test func aDaysCaffeineIsTheSumOfItsRows() {
        let servings: [(amount: Int, drink: Drink)] = [(13, .coffee), (13, .coffee)]
        #expect(Caffeine.standard.total(of: servings) == 10, "5 + 5, never 10.4 rounded once")
    }

    @Test func theStoredFormRoundTrips() throws {
        let custom = try #require(Caffeine(limit: 300, coffee: 60, tea: 15))
        #expect(custom.stored == [300, 60, 15])
        #expect(Caffeine(stored: [300, 60, 15]) == custom)
        #expect(Caffeine(stored: Caffeine.standard.stored) == .standard)
    }

    /// Validated whole, never repaired — `Key.reminderSchedule`'s reason: settings nobody chose are worse than
    /// the standard ones (rule `25-shared-storage`).
    @Test(arguments: [
        [], [400, 40], [400, 40, 20, 1],
        [0, 40, 20], [650, 40, 20], [425, 40, 20],
        [400, -5, 20], [400, 255, 20], [400, 41, 20],
        [400, 40, -5], [400, 40, 105], [400, 40, 22],
    ])
    func anyAnomalyDiscardsTheWhole(stored: [Int]) {
        #expect(Caffeine(stored: stored) == nil, "\(stored) was read as caffeine")
    }

    @Test func onlyWhatTheMenusOfferIsCaffeine() {
        #expect(Caffeine(limit: 50, coffee: 0, tea: 0) != nil)
        #expect(Caffeine(limit: 600, coffee: 250, tea: 100) != nil)
        #expect(Caffeine(limit: 25, coffee: 40, tea: 20) == nil)
        #expect(Caffeine(limit: 400, coffee: 260, tea: 20) == nil)
        #expect(Caffeine(limit: 400, coffee: 40, tea: 110) == nil)
    }

    /// What `.sheet(item:)` tells one opening from another (rule `50-views`).
    @Test func itsIdentityIsItsStoredForm() {
        #expect(Caffeine.standard.id == [400, 40, 20])
    }

    /// The sheet's steppers move one step along the menu, and stop at its ends.
    @Test func eachSettingStepsAlongItsMenu() {
        let standard = Caffeine.standard
        #expect(standard.with(limit: 450).limit == 450)
        #expect(standard.with(coffee: 45).coffee == 45)
        #expect(standard.with(tea: 25).tea == 25)
        #expect(standard.with(limit: 700).limit == 600, "past the menu's end, its end")
        #expect(standard.with(coffee: -5).coffee == 0)
        #expect(standard.with(tea: 7).tea == 5, "off a step, the step below")
        #expect(standard.with(limit: 300) == Caffeine(limit: 300, coffee: 40, tea: 20))
    }
}
