//
//  VolumeUnitTests.swift
//  WaterBuddyTests
//

import Foundation
import Testing
@testable import WaterBuddy

/// Fluid ounces as a reading of millilitres (spec `2026-12-15-release-1-7-design.md` §3.2, §3.3): one converter, in
/// whole numbers, whose roundings agree with each other. Every expected figure here is worked by hand from 1 US fl oz
/// = 29.5735295625 ml, never read back from the code under test.
///
/// **Not `@MainActor`, on purpose:** a compile-time canary that `VolumeUnit` stays `nonisolated` (rule `43-concurrency`).
struct VolumeUnitTests {

    private let ounces = VolumeUnit.fluidOunces
    private let millilitres = VolumeUnit.millilitres

    /// 231 cubic inches ÷ 128, a cubic inch 16.387064 ml: 29.5735295625 ml, which is 473,176,473 ⁄ 16,000,000.
    @Test func aFluidOunceIsExactlyTheUSOunce() {
        #expect(VolumeUnit.numerator == 473_176_473)
        #expect(VolumeUnit.denominator == 16_000_000)
        #expect(VolumeUnit.numerator * 128 * 1_000_000 == 231 * 16_387_064 * VolumeUnit.denominator)
    }

    /// The codes are the stored ones, and the region decides only where the US measures: the UK's millilitres too.
    /// A figure on a menu of whole steps is rounded once, half up — never to the ounce and then to the step, which can land
    /// a step away. The welcome's suggestion did this in arithmetic of its own, outside the converter (the 1.7 review).
    @Test func aFigureLandsOnItsMenusStepInOneRounding() {
        #expect(VolumeUnit.fluidOunces.shown(2_485, toTheNearest: 4) == 84)
        // 2,543 ml is 85.99 fl oz: to the ounce it is 86, which a second rounding takes to 88; once, it is 84.
        #expect(VolumeUnit.fluidOunces.shown(2_543, toTheNearest: 4) == 84)
        #expect(VolumeUnit.fluidOunces.shown(1_980, toTheNearest: 4) == 68)
        #expect(VolumeUnit.millilitres.shown(2_470, toTheNearest: 100) == 2_500)
        #expect(VolumeUnit.millilitres.shown(2_449, toTheNearest: 100) == 2_400)
        #expect(VolumeUnit.millilitres.shown(2_450, toTheNearest: 100) == 2_500, "half up")
        #expect(VolumeUnit.fluidOunces.shown(-1_980, toTheNearest: 4) == -68, "its sign kept")
        #expect(VolumeUnit.fluidOunces.shown(Int.max, toTheNearest: 4) > 0, "saturating, never a trap")
        #expect(VolumeUnit.millilitres.shown(Int.max, toTheNearest: 100) > 0, "saturating, never a trap")
        #expect(VolumeUnit.fluidOunces.shown(250, toTheNearest: 1) == VolumeUnit.fluidOunces.shown(250))
    }

    @Test func theCodesAndTheRegions() {
        #expect(VolumeUnit.millilitres.code == "ml")
        #expect(VolumeUnit.fluidOunces.code == "floz")
        #expect(VolumeUnit(code: "ml") == .millilitres)
        #expect(VolumeUnit(code: "floz") == .fluidOunces)
        #expect(VolumeUnit(code: nil) == nil)
        #expect(VolumeUnit(code: "gallons") == nil)
        #expect(VolumeUnit(code: "") == nil)
        #expect(VolumeUnit(measurementSystem: .us) == .fluidOunces)
        #expect(VolumeUnit(measurementSystem: .metric) == .millilitres)
        #expect(VolumeUnit(measurementSystem: .uk) == .millilitres)
    }

    /// 250 ml is 8.45 fl oz, 2,000 ml 67.63, 150 ml 5.07 and 500 ml 16.91; 8 fl oz is 236.59 ml, 68 fl oz 2,011.00001,
    /// 5 fl oz 147.87 and 17 fl oz 502.75.
    @Test func theWorkedFiguresConvert() {
        #expect(ounces.shown(250) == 8)
        #expect(ounces.shown(2_000) == 68)
        #expect(ounces.shown(150) == 5)
        #expect(ounces.shown(500) == 17)
        #expect(ounces.shown(0) == 0)
        #expect(ounces.kept(8) == 237)
        #expect(ounces.kept(68) == 2_012, "68 fl oz is 2,011.00001 ml, so 2,011 does not hold it")
        #expect(ounces.kept(5) == 148)
        #expect(ounces.kept(17) == 503)
        #expect(ounces.kept(0) == 0)
        #expect(millilitres.shown(250) == 250)
        #expect(millilitres.kept(250) == 250)
    }

    /// A figure set in ounces reads back the same, and is kept at the fewest millilitres that hold it: one fewer holds
    /// less than the figure. For every figure up to the daily cap's.
    @Test func aFigureSetInOuncesReadsBackTheSame() {
        for figure in 0...ounces.shown(DataManager.maximumDailyIntake) {
            let kept = ounces.kept(figure)
            #expect(ounces.shown(kept) == figure, "\(figure) fl oz kept as \(kept) ml reads \(ounces.shown(kept))")
            if figure > 0 {
                // (kept − 1) ml < figure fl oz  ⟺  (kept − 1) × 16,000,000 < figure × 473,176,473.
                #expect((kept - 1) * VolumeUnit.denominator < figure * VolumeUnit.numerator,
                        "\(figure) fl oz is held by fewer than \(kept) ml")
            }
        }
    }

    /// Each serving set in ounces keeps less than 1 ml over its figure, and half an ounce is 14.79 ml, so any day of up
    /// to 14 such servings shows the sum of their ounces (§3.3.1): every size on the sheet's menu, every count to 14,
    /// alone and mixed with the Glass.
    @Test func aDayOfWholeOunceServingsAddsUp() {
        for size in 2...33 {
            for count in 1...14 {
                let day = count * ounces.kept(size)
                #expect(ounces.shown(day) == count * size, "\(count) servings of \(size) fl oz read \(ounces.shown(day))")
                if count < 14 {
                    let mixed = day + ounces.kept(8)
                    #expect(ounces.shown(mixed) == count * size + 8, "\(count) of \(size) and a Glass")
                }
            }
        }
    }

    /// A goal set at G fl oz is reached exactly when the servings' ounces reach G, for up to 29 servings a day
    /// (§3.3.1): the day's millilitres are an integer, so they reach kept(G) exactly when they reach G × 29.57.
    @Test func aGoalSetInOuncesIsReachedExactlyWhenItsOuncesAre() {
        for goal in stride(from: 36, through: 132, by: 4) {
            let kept = ounces.kept(goal)
            for size in 2...33 {
                for count in 1...29 {
                    let day = count * ounces.kept(size)
                    #expect((day >= kept) == (count * size >= goal),
                            "\(count) × \(size) fl oz against a goal of \(goal) fl oz")
                }
            }
        }
    }

    /// Beside its goal a total never reads the goal's figure before the goal is reached, and what is left is the goal's
    /// figure less it (§3.3.3). 2,000 ml shows 68 fl oz, and 1,997 ml alone would show 68 too (67.53).
    @Test func aTotalBesideItsGoalNeverReadsTheGoalEarly() {
        #expect(ounces.shown(1_997) == 68, "the case the clamp exists for")
        #expect(ounces.total(1_997, against: 2_000) == 67)
        #expect(ounces.remaining(1_997, of: 2_000) == 1)
        #expect(ounces.total(1_999, against: 2_000) == 67)
        #expect(ounces.total(1_980, against: 2_000) == 67)
        #expect(ounces.total(2_000, against: 2_000) == 68)
        #expect(ounces.remaining(2_000, of: 2_000) == 0)
        #expect(ounces.total(2_500, against: 2_000) == 85)
        #expect(ounces.remaining(2_500, of: 2_000) == 0)
        #expect(ounces.total(0, against: 2_000) == 0)
        #expect(ounces.remaining(0, of: 2_000) == 68)
        #expect(millilitres.total(1_999, against: 2_000) == 1_999)
        #expect(millilitres.remaining(1_999, of: 2_000) == 1)
        #expect(millilitres.remaining(2_400, of: 2_000) == 0)

        for goal in [1_000, 2_000, 2_485, 3_904] {
            for water in stride(from: 0, to: goal, by: 7) {
                let total = ounces.total(water, against: goal)
                let left = ounces.remaining(water, of: goal)
                #expect(total < ounces.shown(goal), "\(water) of \(goal) ml reads the goal's figure early")
                #expect(left >= 1, "\(water) of \(goal) ml leaves nothing to go")
                #expect(total + left == ounces.shown(goal), "\(water) of \(goal) ml: \(total) and \(left) to go")
            }
        }
    }

    /// A serving is whole ounces exactly when it was kept from a whole figure: the Glass poured in ounces is, 250 ml is
    /// not (§3.3.4). In millilitres every serving is whole.
    @Test func aServingIsWholeOnlyWhenItWasKeptFromAWholeFigure() {
        #expect(ounces.isWhole(237))
        #expect(!ounces.isWhole(250))
        #expect(ounces.isWhole(148))
        #expect(!ounces.isWhole(150))
        #expect(ounces.isWhole(296), "10 fl oz is 295.74 ml")
        #expect(!ounces.isWhole(295))
        #expect(millilitres.isWhole(250))
        for figure in 1...200 {
            #expect(ounces.isWhole(ounces.kept(figure)), "\(figure) fl oz kept is not whole")
        }
    }

    /// A vessel shows its nearest ounce and pours that figure kept: the Glass 8 and 237 ml, the Cup 5 and 148, the
    /// Bottle 17 and 503 (§3.3.2, E4). Never less than one ounce: a stored 10 ml would show 0 and pour nothing.
    @Test func aVesselPoursWholeOunces() {
        #expect(ounces.poured(250) == 237)
        #expect(ounces.poured(150) == 148)
        #expect(ounces.poured(500) == 503)
        #expect(ounces.poured(10) == 30)
        #expect(ounces.shown(ounces.poured(10)) == 1)
        #expect(millilitres.poured(250) == 250)
        #expect(millilitres.poured(10) == 10)
        for stored in stride(from: 50, through: 2_000, by: 50) {
            #expect(ounces.shown(ounces.poured(stored)) == ounces.shown(stored), "a \(stored) ml vessel")
        }
    }

    /// A gap — behind, short of the goal, another this much — is never drawn as nothing while there is one.
    @Test func aGapIsNeverDrawnAsNothing() {
        #expect(ounces.gap(10) == 1)
        #expect(ounces.gap(0) == 0)
        #expect(ounces.gap(100) == 3)
        #expect(millilitres.gap(10) == 10)
        #expect(millilitres.gap(0) == 0)
    }

    /// Every key that draws or speaks millilitres has a fluid-ounce twin named after it (§3.6): *ml* becomes *fl oz*
    /// and *millilitres* *fluid ounces*. In millilitres the key is itself.
    @Test func eachMillilitreKeyNamesItsTwin() {
        #expect(ounces.key("%1$@ ml") == "%1$@ fl oz")
        #expect(ounces.key("ml") == "fl oz")
        #expect(ounces.key("%1$d millilitres") == "%1$d fluid ounces")
        #expect(ounces.key("%1$@ of %2$@ ml") == "%1$@ of %2$@ fl oz")
        #expect(ounces.key("An average day: %1$@ ml, against a goal of %2$@ ml.")
                == "An average day: %1$@ fl oz, against a goal of %2$@ fl oz.")
        #expect(ounces.key("%1$lld millilitres so far today — %2$lld millilitres to go.")
                == "%1$lld fluid ounces so far today — %2$lld fluid ounces to go.")
        #expect(ounces.key("+%1$d ml") == "+%1$d fl oz")
        #expect(millilitres.key("%1$@ ml") == "%1$@ ml")
    }

    /// Nothing handed in traps: the arithmetic saturates rather than overflowing, and a negative figure converts as its
    /// magnitude does, signed.
    @Test func theConversionSaturatesAndKeepsItsSign() {
        #expect(ounces.shown(Int.max) > 0)
        #expect(ounces.kept(Int.max) > 0)
        #expect(ounces.shown(Int.min) < 0)
        #expect(ounces.kept(Int.min) < 0)
        #expect(ounces.shown(-250) == -8)
        #expect(ounces.kept(-8) == -237)
        #expect(ounces.total(Int.max, against: 2_000) > 0)
        #expect(ounces.poured(Int.max) > 0)
    }
}
