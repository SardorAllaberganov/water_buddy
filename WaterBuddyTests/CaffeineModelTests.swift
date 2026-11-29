//
//  CaffeineModelTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import WaterBuddy

// MARK: - Fixtures

private func gregorian(in timeZone: String) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: timeZone)!
    calendar.locale = Locale(identifier: "en_US_POSIX")
    return calendar
}

private let utcDay = gregorian(in: "UTC")

private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0) -> Date {
    utcDay.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

private final class Clock: @unchecked Sendable {
    var now: Date
    init(_ now: Date) { self.now = now }
}

private final class Rings {
    var reloads = 0
    var publishes = 0
    var plans: [[ReminderPlan.Slot]] = []
}

/// Every stored key's value, by name — to prove a setter wrote its own key and nothing else.
private func stored(in defaults: UserDefaults) -> [String: String] {
    DataManager.Key.all.reduce(into: [:]) { $0[$1] = defaults.object(forKey: $1).map { "\($0)" } ?? "<nil>" }
}

/// Managers over one throwaway suite and one in-memory store — the app's, and `make()` for a second instance
/// standing in for the widget extension's long-lived `DataManager.shared`. Every side effect is injected (rule
/// `85-testing`). 2026-11-28 is a Saturday.
@MainActor
private func withCaffeineStore<T>(
    clock: Clock,
    _ body: (DataManager, Rings, UserDefaults, () -> DataManager) throws -> T
) throws -> T {
    let name = "test.waterbuddy.caffeine.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    let container = try ModelContainer(
        for: WaterLog.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    defer {
        defaults.removePersistentDomain(forName: name)
        UserDefaults.standard.removeSuite(named: name)
    }
    let rings = Rings()
    let make = {
        DataManager(
            defaults: defaults,
            modelContainer: container,
            calendar: utcDay,
            now: { clock.now },
            reloadWidgets: { rings.reloads += 1 },
            rescheduleReminders: { rings.plans.append($0) },
            publishWrist: { _ in rings.publishes += 1 }
        )
    }
    return try body(make(), rings, defaults, make)
}

// MARK: - Tests

/// Caffeine's two settings and its count, on the model (spec `2026-11-28-caffeine-design.md` §3, §4, D1, D3).
@MainActor
struct CaffeineModelTests {

    @Test func aFreshStoreReadsTheStandardAndNoCutoff() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { manager, _, defaults, _ in
            #expect(manager.caffeine == .standard)
            #expect(manager.caffeineCutoff == nil)
            #expect(defaults.object(forKey: DataManager.Key.caffeine) == nil, "the standard is never materialised")
            #expect(defaults.object(forKey: DataManager.Key.caffeineCutoff) == nil)
        }
    }

    @Test func theCaffeineKeysAreOnTheRoster() {
        #expect(DataManager.Key.all.contains(DataManager.Key.caffeine))
        #expect(DataManager.Key.all.contains(DataManager.Key.caffeineCutoff))
        #expect(DataManager.Key.caffeine == "sardor.WaterBuddy.caffeine")
        #expect(DataManager.Key.caffeineCutoff == "sardor.WaterBuddy.caffeineCutoff")
    }

    /// §4: nothing outside the app draws a limit or a strength, and neither moves a reminder.
    @Test func settingCaffeineWritesItsKeyAloneAndMovesNothing() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { manager, rings, defaults, _ in
            let before = stored(in: defaults)
            let (plans, reloads, publishes) = (rings.plans.count, rings.reloads, rings.publishes)
            manager.caffeine = try #require(Caffeine(limit: 300, coffee: 60, tea: 20))

            let after = stored(in: defaults)
            #expect(Set(after.keys.filter { after[$0] != before[$0] }) == [DataManager.Key.caffeine])
            #expect(defaults.object(forKey: DataManager.Key.caffeine) as? [Int] == [300, 60, 20])
            #expect(rings.plans.count == plans, "a limit or a strength moves no reminder")
            #expect(rings.reloads == reloads, "no widget draws it")
            #expect(rings.publishes == publishes, "the watch never hears of it")
        }
    }

    @Test func choosingTheStandardRemovesItsKey() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { manager, _, defaults, make in
            manager.caffeine = try #require(Caffeine(limit: 300, coffee: 60, tea: 20))
            manager.caffeine = .standard

            #expect(defaults.object(forKey: DataManager.Key.caffeine) == nil)
            #expect(make().caffeine == .standard)
        }
    }

    @Test func settingTheCutoffWritesItsKeyAloneAndReplans() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 9))) { manager, rings, defaults, _ in
            manager.remindersEnabled = true
            let before = stored(in: defaults)
            let plans = rings.plans.count
            manager.caffeineCutoff = 14

            let after = stored(in: defaults)
            #expect(Set(after.keys.filter { after[$0] != before[$0] }) == [DataManager.Key.caffeineCutoff])
            #expect(defaults.object(forKey: DataManager.Key.caffeineCutoff) as? Int == 14)
            #expect(rings.plans.count == plans + 1, "the cut-off moves the plan")
            let cutoff = try #require(rings.plans.last?.first { $0.kind == .caffeineCutoff })
            #expect(cutoff.dayOrdinal == 20_261_128)
            #expect(cutoff.hour == 14)
        }
    }

    @Test func turningTheCutoffOffRemovesItsKeyAndItsSlots() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 9))) { manager, rings, defaults, _ in
            manager.remindersEnabled = true
            manager.caffeineCutoff = 14
            manager.caffeineCutoff = nil

            #expect(defaults.object(forKey: DataManager.Key.caffeineCutoff) == nil)
            #expect(rings.plans.last?.contains { $0.kind == .caffeineCutoff } == false)
        }
    }

    /// At 11:30 the next water reminder is 13:00, and the cut-off at noon comes first: the line says what iOS holds.
    @Test func theNextReminderMayBeTheCutoff() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 11, 30))) { manager, _, _, _ in
            manager.remindersEnabled = true
            #expect(manager.nextReminder.map { utcDay.component(.hour, from: $0) } == 13)

            manager.caffeineCutoff = 12
            #expect(manager.nextReminder.map { utcDay.component(.hour, from: $0) } == 12)
        }
    }

    @Test(arguments: [[Int](), [400, 40], [425, 40, 20], [400, 40, 22], [0, 0, 0], [400, 40, 20, 0]])
    func aCorruptCaffeineReadsAsTheStandard(corrupt: [Int]) throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { _, _, defaults, make in
            defaults.set(corrupt, forKey: DataManager.Key.caffeine)

            #expect(make().caffeine == .standard, "\(corrupt) was read as caffeine")
            #expect(DataManager.resolveCaffeine(in: defaults) == .standard)
        }
    }

    @Test func aCaffeineThatIsNotAListReadsAsTheStandard() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { _, _, defaults, make in
            defaults.set("400,40,20", forKey: DataManager.Key.caffeine)
            #expect(make().caffeine == .standard)
        }
    }

    @Test(arguments: [9, 21, 0, -1, 24, 1])
    func aCutoffOutsideItsHoursReadsAsOff(hour: Int) throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { _, _, defaults, make in
            defaults.set(hour, forKey: DataManager.Key.caffeineCutoff)

            #expect(make().caffeineCutoff == nil, "\(hour):00 was read as a cut-off")
            #expect(DataManager.resolveCaffeineCutoff(in: defaults) == nil)
        }
    }

    @Test func aCutoffThatIsNotAnHourReadsAsOff() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28))) { _, _, defaults, make in
            defaults.set("14", forKey: DataManager.Key.caffeineCutoff)
            #expect(make().caffeineCutoff == nil)
        }
    }

    /// D3: the widget extension's long-lived `DataManager.shared` reads the cut-off the app set, so a widget tap's
    /// reconcile keeps it rather than removing it.
    @Test func anotherInstanceFilesTheCutoffTheAppSet() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 9))) { manager, _, _, make in
            manager.remindersEnabled = true
            manager.caffeineCutoff = 14

            let extensionSide = make()
            #expect(extensionSide.caffeineCutoff == 14)
            #expect(extensionSide.currentReminderSlots().contains { $0.kind == .caffeineCutoff && $0.hour == 14 })
        }
    }

    /// D1: worked out when read, at the stored strengths — so a change of strength reads the day again.
    @Test func todaysCaffeineIsItsCoffeeAndTeaAtTheStoredStrengths() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 12))) { manager, _, _, _ in
            manager.addLog(amount: 250, drink: .coffee)
            manager.addLog(amount: 200, drink: .tea)
            manager.addLog(amount: 500)
            #expect(manager.caffeineToday == 140)

            manager.caffeine = try #require(Caffeine(limit: 400, coffee: 80, tea: 20))
            #expect(manager.caffeineToday == 240)
        }
    }

    @Test func aPastDaysCaffeineIsReadFromItsRows() throws {
        try withCaffeineStore(clock: Clock(utc(2026, 11, 28, 12))) { manager, _, _, _ in
            manager.addLog(amount: 250, at: utc(2026, 11, 27, 9), drink: .coffee)
            manager.addLog(amount: 250, drink: .tea)

            #expect(manager.caffeine(onDay: 20_261_127) == 100)
            #expect(manager.caffeine(onDay: 20_261_128) == 50)
            #expect(manager.caffeine(onDay: 20_261_126) == 0, "a day with no coffee or tea has none")
        }
    }
}
