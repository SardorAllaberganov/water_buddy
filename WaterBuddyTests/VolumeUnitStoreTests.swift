//
//  VolumeUnitStoreTests.swift
//  WaterBuddyTests
//

import Foundation
import SwiftData
import Testing
@testable import WaterBuddy

private func withTempDefaults<T>(_ body: (UserDefaults) throws -> T) rethrows -> T {
    let name = "test.waterbuddy.unit.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    defer {
        defaults.removePersistentDomain(forName: name)
        UserDefaults.standard.removeSuite(named: name)
    }
    return try body(defaults)
}

private final class Counter: @unchecked Sendable {
    var count = 0
}

@MainActor
private func makeManager(
    _ defaults: UserDefaults,
    region: Locale.MeasurementSystem = .metric,
    onReload: @escaping () -> Void = {},
    onReschedule: @escaping () -> Void = {},
    onPublish: @escaping () -> Void = {}
) -> DataManager {
    DataManager(
        defaults: defaults,
        modelContainer: try! ModelContainer(for: WaterLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)),
        calendar: .waterBuddyDay,
        now: { Date(timeIntervalSince1970: 1_795_000_000) },
        measurementSystem: { region },
        reloadWidgets: onReload,
        rescheduleReminders: { _ in onReschedule() },
        publishWrist: { _ in onPublish() }
    )
}

/// The unit in the store and on its way to the widgets, the Live Activity and the watch (spec
/// `2026-12-15-release-1-7-design.md` §3.1, §3.5).
@MainActor
struct VolumeUnitStoreTests {

    /// Until the user chooses, the region decides, and nothing is written: the absence is the state (D7).
    @Test func aFreshInstallFollowsTheRegion() {
        withTempDefaults { defaults in
            #expect(makeManager(defaults, region: .us).volumeUnit == .fluidOunces)
            #expect(makeManager(defaults, region: .metric).volumeUnit == .millilitres)
            #expect(makeManager(defaults, region: .uk).volumeUnit == .millilitres)
            #expect(defaults.object(forKey: DataManager.Key.volumeUnit) == nil, "nothing materialises the unit")
        }
    }

    /// Either choice is written, the region's own included: once chosen, a change of region changes nothing.
    @Test func choosingAUnitWritesItsCodeForEitherChoice() {
        withTempDefaults { defaults in
            let manager = makeManager(defaults, region: .metric)
            manager.volumeUnit = .millilitres
            #expect(defaults.string(forKey: DataManager.Key.volumeUnit) == "ml")
            manager.volumeUnit = .fluidOunces
            #expect(defaults.string(forKey: DataManager.Key.volumeUnit) == "floz")
            #expect(makeManager(defaults, region: .metric).volumeUnit == .fluidOunces, "the choice outlives the region")
        }
    }

    /// The widgets and the watch draw the unit, so both hear of it; no reminder carries a figure, so nothing is planned.
    @Test func aUnitRingsTheWidgetsAndTheWristOnceAndPlansNothing() {
        withTempDefaults { defaults in
            let reloads = Counter(), reschedules = Counter(), publishes = Counter()
            let manager = makeManager(defaults, onReload: { reloads.count += 1 },
                                      onReschedule: { reschedules.count += 1 }, onPublish: { publishes.count += 1 })
            (reloads.count, reschedules.count, publishes.count) = (0, 0, 0)

            manager.volumeUnit = .fluidOunces
            manager.volumeUnit = .fluidOunces

            #expect(reloads.count == 1)
            #expect(publishes.count == 1)
            #expect(reschedules.count == 0, "a unit moves no reminder")
        }
    }

    /// A code this build does not know reads as the region's unit, and the read writes nothing back.
    @Test func anUnknownUnitReadsAsTheRegionsAndIsLeftAsItIs() {
        withTempDefaults { defaults in
            defaults.set("gallons", forKey: DataManager.Key.volumeUnit)
            #expect(makeManager(defaults, region: .us).volumeUnit == .fluidOunces)
            #expect(DataManager.snapshot(defaults: defaults, measurementSystem: .metric).unit == .millilitres)
            #expect(DataManager.resolveVolumeUnit(in: defaults, measurementSystem: .us) == .fluidOunces)
            #expect(defaults.string(forKey: DataManager.Key.volumeUnit) == "gallons", "a read is never written back")
        }
    }

    @Test func aSecondInstanceReadsTheNewUnitOnRefresh() {
        withTempDefaults { defaults in
            let app = makeManager(defaults)
            let other = makeManager(defaults)
            app.volumeUnit = .fluidOunces
            other.refresh()
            #expect(other.volumeUnit == .fluidOunces)
        }
    }

    /// Every one-tap door logs the Glass as poured in the unit: 250 ml in millilitres, 8 fl oz kept — 237 ml — in
    /// ounces; a Glass of 300 ml shows 10 fl oz and pours 296 (§3.3.2).
    @Test func theUsualServingIsTheGlassPouredInTheUnit() {
        withTempDefaults { defaults in
            #expect(DataManager.usualServing(in: defaults, unit: .millilitres) == 250)
            #expect(DataManager.usualServing(in: defaults, unit: .fluidOunces) == 237)
            defaults.set([100, 300, 1_000], forKey: DataManager.Key.servings)
            #expect(DataManager.usualServing(in: defaults, unit: .fluidOunces) == 296)
            #expect(DataManager.usualServing(in: defaults, unit: .millilitres) == 300)
        }
    }

    /// The widgets' snapshot carries the unit and the Glass poured in it; the watch's mirror carries the unit and Home's
    /// three as poured, so the watch pours whole ounces too (§3.5).
    @Test func theSnapshotAndTheMirrorCarryTheUnit() {
        withTempDefaults { defaults in
            let manager = makeManager(defaults)
            manager.volumeUnit = .fluidOunces
            let snapshot = DataManager.snapshot(defaults: defaults)
            #expect(snapshot.unit == .fluidOunces)
            #expect(snapshot.serving == 237)
            let mirror = DataManager.composeWristMirror(from: defaults, calendar: .waterBuddyDay, now: Date())
            #expect(mirror.unitCode == "floz")
            #expect(mirror.servings == [148, 237, 503])

            manager.volumeUnit = .millilitres
            #expect(DataManager.snapshot(defaults: defaults).serving == 250)
            let metric = DataManager.composeWristMirror(from: defaults, calendar: .waterBuddyDay, now: Date())
            #expect(metric.unitCode == "ml")
            #expect(metric.servings == [150, 250, 500])
        }
    }

    /// With nothing chosen the snapshot and the mirror carry the unit the region resolves to, never the region itself.
    @Test func withNothingChosenTheyCarryTheRegionsUnit() {
        withTempDefaults { defaults in
            #expect(DataManager.snapshot(defaults: defaults, measurementSystem: .us).unit == .fluidOunces)
            #expect(DataManager.snapshot(defaults: defaults, measurementSystem: .us).serving == 237)
            #expect(DataManager.snapshot(defaults: defaults, measurementSystem: .metric).unit == .millilitres)
            let mirror = DataManager.composeWristMirror(
                from: defaults, calendar: .waterBuddyDay, now: Date(), measurementSystem: .us
            )
            #expect(mirror.unitCode == "floz")
            #expect(defaults.object(forKey: DataManager.Key.volumeUnit) == nil, "a read writes nothing")
        }
    }

    /// The Live Activity's content carries the unit, and one started before 1.7 — no `unitCode` — still decodes and
    /// draws in millilitres (§3.5).
    @Test func theLiveActivitysContentCarriesTheUnitAndAnOlderOneDecodes() throws {
        let snapshot = WaterSnapshot(currentWater: 1_300, dailyGoal: 2_012, serving: 237, unit: .fluidOunces)
        let content = LiveWaterAttributes.ContentState(snapshot: snapshot)
        #expect(content.unitCode == "floz")
        #expect(content.snapshot(stale: false).unit == .fluidOunces)

        let legacy = Data("""
            {"currentWater":500,"dailyGoal":2000,"serving":250,"servingGlyph":"mug.fill"}
            """.utf8)
        let decoded = try JSONDecoder().decode(LiveWaterAttributes.ContentState.self, from: legacy)
        #expect(decoded.unitCode == nil)
        #expect(decoded.snapshot(stale: false).unit == .millilitres)
    }

    /// A mirror from before 1.7 still decodes, with no unit; a change of unit is news to the watch (§3.5).
    @Test func aMirrorFromBefore17DecodesAndAUnitIsNews() throws {
        let legacy = Data("""
            {"schemaVersion":1,"currentWater":500,"dailyGoal":2000,"servings":[150,250,500],
             "isGoalSet":true,"composedAt":3000,"phoneDayStart":2900,"phoneDayEnd":90000,"acked":[]}
            """.utf8)
        let decoded = try JSONDecoder().decode(WristMirror.self, from: legacy)
        #expect(decoded.unitCode == nil)
        #expect(decoded.schemaVersion == WristMirror.currentSchemaVersion, "no bump: an older watch must keep reading")

        var ounces = decoded
        ounces.unitCode = "floz"
        ounces.composedAt = Date(timeIntervalSince1970: 3_060)
        #expect(ounces.isNews(since: decoded), "unitCode")
    }
}
