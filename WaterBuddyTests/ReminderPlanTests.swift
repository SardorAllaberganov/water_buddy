//
//  ReminderPlanTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 28/08/26.
//

import Foundation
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

private func slots(
    enabled: Bool = true,
    water: Int = 0,
    goal: Int = 2_000,
    lastDrink: Date? = nil,
    now: Date = utc(2026, 8, 28, 12),
    calendar: Calendar = utcDay,
    schedule: ReminderPlan.Schedule = .standard,
    onlyWhenBehind: Bool = false,
    caffeineCutoff: Int? = nil,
    horizonDays: Int? = nil
) -> [ReminderPlan.Slot] {
    ReminderPlan.slots(
        enabled: enabled,
        currentWater: water,
        dailyGoal: goal,
        lastDrink: lastDrink,
        now: now,
        calendar: calendar,
        schedule: schedule,
        onlyWhenBehind: onlyWhenBehind,
        caffeineCutoff: caffeineCutoff,
        horizonDays: horizonDays
    )
}

/// Today's planned hours, 2026-08-28 (a Friday) unless told otherwise.
private func hoursToday(_ planned: [ReminderPlan.Slot], day: Int = 20_260_828) -> [Int] {
    planned.filter { $0.dayOrdinal == day }.map(\.hour)
}

// MARK: - Tests

/// The reminder schedule as a **pure value** — no `UserNotifications`, no clock, no actor.
///
/// This suite is deliberately **not** `@MainActor`, and it deliberately does not import
/// `UserNotifications`. That is the same load-bearing canary `WaterSnapshotTests` carries: if
/// ``ReminderPlan`` ever needs the main actor or the notification framework to decide *when* to
/// remind, this file stops compiling — and it should, because a plan that cannot be computed
/// without the system is a plan that cannot be tested without the system.
struct ReminderPlanTests {

    // MARK: The shape of a day

    @Test func aFullDayIsSevenSlotsTwoHoursApartFromNineToNine() {
        #expect(ReminderPlan.hours == [9, 11, 13, 15, 17, 19, 21])

        // 21:00 is inclusive — the literal reading of "every 2 hours between 9 AM and 9 PM".
        #expect(ReminderPlan.hours.first == 9)
        #expect(ReminderPlan.hours.last == 21)
        #expect(zip(ReminderPlan.hours, ReminderPlan.hours.dropFirst()).allSatisfy { $1 - $0 == 2 })
    }

    /// The property a rolling "two hours after your last log" timer cannot hold: a log at 20:50
    /// would fire at 22:50, outside the window the user asked for. A fixed grid makes that
    /// arithmetically impossible, and this is the test that says so.
    @Test func noSlotEverFallsOutsideTheWindow() {
        for slot in slots(now: utc(2026, 8, 28, 20, 50), horizonDays: 3) {
            #expect(ReminderPlan.hours.contains(slot.hour), "a slot at \(slot.hour):00 is outside 09–21")
        }
    }

    // MARK: Today

    @Test func todayKeepsOnlyTheSlotsStillAhead() {
        let today = slots(now: utc(2026, 8, 28, 12)).filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [13, 15, 17, 19, 21])
    }

    /// Strictly ahead: a slot at exactly `now` has already had its moment.
    @Test func aSlotExactlyAtNowIsNotScheduled() {
        let today = slots(now: utc(2026, 8, 28, 13)).filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [15, 17, 19, 21])
    }

    @Test func afterTheLastSlotTodayContributesNothing() {
        let today = slots(now: utc(2026, 8, 28, 22)).filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.isEmpty)
    }

    // MARK: The "smart" half

    /// Reaching the goal silences the rest of today — and *only* today. There is no fire-time hook
    /// for a local notification, so this can only be done by not scheduling in the first place.
    @Test func reachingTheGoalSilencesTheRestOfTodayButNotTomorrow() {
        let planned = slots(water: 2_000, goal: 2_000, now: utc(2026, 8, 28, 12))

        #expect(planned.allSatisfy { $0.dayOrdinal != 20_260_828 }, "today must be silent")
        #expect(planned.contains { $0.dayOrdinal == 20_260_829 }, "tomorrow starts empty and must still remind")
    }

    @Test func overshootingTheGoalAlsoSilencesToday() {
        let planned = slots(water: 3_000, goal: 2_000, now: utc(2026, 8, 28, 12))
        #expect(planned.allSatisfy { $0.dayOrdinal != 20_260_828 })
    }

    @Test func fallingShortOfTheGoalKeepsTodaysRemainingSlots() {
        let planned = slots(water: 1_999, goal: 2_000, now: utc(2026, 8, 28, 12))
        #expect(planned.contains { $0.dayOrdinal == 20_260_828 })
    }

    @Test func disabledPlansNothingAtAll() {
        #expect(slots(enabled: false).isEmpty)
    }

    // MARK: A drink in the hour before a slot

    /// The complaint this answers, from a review of a competing app: "not prompt me to drink more
    /// when you know that I had a drink moments ago". 11:00 is 45 minutes after a 10:15 drink.
    @Test func aDrinkSilencesASlotDueWithinTheHour() {
        let today = slots(lastDrink: utc(2026, 8, 28, 10, 15), now: utc(2026, 8, 28, 10, 15))
            .filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [13, 15, 17, 19, 21])
    }

    /// Ninety minutes is not "moments ago" — the rhythm the user asked for still holds.
    @Test func aDrinkMoreThanAnHourBeforeASlotLeavesItPlanned() {
        let today = slots(lastDrink: utc(2026, 8, 28, 9, 30), now: utc(2026, 8, 28, 9, 30))
            .filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [11, 13, 15, 17, 19, 21])
    }

    /// Strictly under an hour: a drink at exactly 10:00 leaves 11:00 in place, and one a minute
    /// later does not. Any quiet longer than the hour fails the first half.
    @Test func theQuietHourEndsExactlyAnHourAfterTheDrink() {
        let atTen = slots(lastDrink: utc(2026, 8, 28, 10), now: utc(2026, 8, 28, 10))
        let aMinuteLater = slots(lastDrink: utc(2026, 8, 28, 10, 1), now: utc(2026, 8, 28, 10, 1))

        #expect(atTen.contains { $0.dayOrdinal == 20_260_828 && $0.hour == 11 })
        #expect(!aMinuteLater.contains { $0.dayOrdinal == 20_260_828 && $0.hour == 11 })
    }

    /// 09:00 has no slot before it, so only the drink's own distance from it can silence it.
    @Test func aDrinkBeforeNineSilencesTheFirstSlot() {
        let today = slots(lastDrink: utc(2026, 8, 28, 8, 30), now: utc(2026, 8, 28, 8, 30))
            .filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [11, 13, 15, 17, 19, 21])
    }

    /// A watch pour carries the watch's own clock, and `ingest(_:)` folds it in as stamped, so a
    /// drink can sit *ahead* of `now`. Unclamped, a pour stamped 20:00 and read at 10:15 would
    /// silence every slot until 21:00; clamped, it counts as a drink at 10:15.
    @Test func aDrinkStampedAheadOfTheClockSilencesOnlyTheNextHour() {
        let today = slots(lastDrink: utc(2026, 8, 28, 20), now: utc(2026, 8, 28, 10, 15))
            .filter { $0.dayOrdinal == 20_260_828 }
        #expect(today.map(\.hour) == [13, 15, 17, 19, 21])
    }

    /// The latest drink is one of today's rows, and tomorrow's first slot is hours past any of them.
    @Test func aLateDrinkLeavesTomorrowUntouched() {
        let planned = slots(lastDrink: utc(2026, 8, 28, 21, 30), now: utc(2026, 8, 28, 21, 30))
        #expect(planned.contains { $0.dayOrdinal == 20_260_829 && $0.hour == 9 })
    }

    /// The plan with a drink is the plan without one, minus at most one slot — dropped, never moved,
    /// so nothing can fire outside the window. Swept every five minutes across a day, with each drink
    /// logged at `now` and again stamped three hours ahead of it (a watch clock running fast).
    @Test func oneDrinkSilencesAtMostOneSlot() {
        var silencedAnything = false
        for step in 0..<(24 * 12) {
            let now = utc(2026, 8, 28, 0).addingTimeInterval(TimeInterval(step * 5 * 60))
            let unsilenced = Set(slots(now: now))
            for drink in [now, now.addingTimeInterval(3 * 60 * 60)] {
                let silenced = Set(slots(lastDrink: drink, now: now))
                let dropped = unsilenced.subtracting(silenced)

                #expect(silenced.isSubset(of: unsilenced), "a drink at \(drink) moved a slot")
                #expect(dropped.count <= 1, "a drink at \(drink) silenced \(dropped.count) slots")
                silencedAnything = silencedAnything || !dropped.isEmpty
            }
        }
        #expect(silencedAnything, "a sweep that never silences anything proves nothing")
    }

    // MARK: The horizon, and the cap that silently truncates

    /// A user who only ever taps the widget still gets reminded, so the plan runs ahead. The
    /// arithmetic is asserted rather than assumed because iOS caps an app at 64 pending requests
    /// and drops the excess **silently**.
    @Test func theHorizonStaysWellInsideTheSixtyFourRequestCap() {
        let planned = slots(now: utc(2026, 8, 28, 0, 1))

        #expect(planned.count == ReminderPlan.hours.count * (ReminderPlan.horizonDays + 1))
        #expect(planned.count <= ReminderPlan.maximumPendingRequests)
    }

    @Test func theHorizonCoversTheNextWholeDays() {
        let days = Set(slots(now: utc(2026, 8, 28, 12), horizonDays: 3).map(\.dayOrdinal))
        #expect(days == [20_260_828, 20_260_829, 20_260_830, 20_260_831])
    }

    // MARK: Identifiers

    /// Stability is what makes rescheduling safe: `add` **replaces** a request with the same
    /// identifier, so an unchanged slot is re-planted rather than duplicated — and a stale slot can
    /// be removed by name instead of by `removeAllPendingNotificationRequests()`, which from the
    /// widget process would clear the app's entire set.
    @Test func identifiersAreStableAcrossAReplan() {
        let first = slots(now: utc(2026, 8, 28, 12)).map(\.identifier)
        let second = slots(now: utc(2026, 8, 28, 12)).map(\.identifier)
        #expect(first == second)
        #expect(Set(first).count == first.count, "duplicate identifiers would collapse two slots into one")
    }

    @Test func identifiersAreNamespacedAndCarryTheDayAndHour() {
        let slot = try! #require(slots(now: utc(2026, 8, 28, 12)).first { $0.dayOrdinal == 20_260_828 })

        #expect(slot.identifier.hasPrefix(ReminderPlan.identifierPrefix))
        #expect(slot.identifier == "\(ReminderPlan.identifierPrefix)20260828.13")
    }

    // MARK: Time

    @Test func aSlotFiresAtItsHourInTheGivenCalendar() {
        let slot = try! #require(slots(now: utc(2026, 8, 28, 12)).first)
        let parts = utcDay.dateComponents([.year, .month, .day, .hour, .minute], from: slot.fireDate)

        #expect(parts.hour == 13)
        #expect(parts.minute == 0)
        #expect(parts.day == 28)
    }

    /// The rollover's own calendar decides when a day ends, here as everywhere else
    /// (rule `30-rollover`). A DST day is the case where a naive "add 86,400 seconds" horizon
    /// drifts an hour and starts reminding at 08:00 or 10:00.
    @Test func everySlotKeepsItsLocalHourAcrossADstTransition() {
        // 2026-03-08 is the US spring-forward.
        let newYork = gregorian(in: "America/New_York")
        let start = newYork.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 8))!

        for slot in slots(now: start, calendar: newYork, horizonDays: 3) {
            let hour = newYork.component(.hour, from: slot.fireDate)
            #expect(hour == slot.hour, "slot \(slot.identifier) drifted to \(hour):00 local")
        }
    }

    // MARK: Set B — the schedule (spec `2026-10-30-coaching-design.md`)

    @Test func aChosenSchedulePlantsItsOwnHours() throws {
        let schedule = try #require(ReminderPlan.Schedule(first: 7, last: 22, every: 3))
        #expect(hoursToday(slots(now: utc(2026, 8, 28, 6), schedule: schedule)) == [7, 10, 13, 16, 19, 22])
    }

    /// 2026-08-28 is a Friday; Saturday is weekday 7 and Sunday 1 on the Gregorian calendar. The weekend plants
    /// nothing, and the horizon's three days beyond today are reminder days — Monday to Wednesday.
    @Test func aQuietWeekdayPlantsNothingAndLeavesTheOthers() throws {
        let weekend = try #require(ReminderPlan.Schedule(first: 9, last: 21, every: 2, quietWeekdays: [7, 1]))
        let days = Set(slots(now: utc(2026, 8, 28, 12), schedule: weekend).map(\.dayOrdinal))
        #expect(days == [20_260_828, 20_260_831, 20_260_901, 20_260_902])
    }

    /// The final review's Important 1: quiet days use none of the horizon, so a user who set them to need the
    /// app less still has reminders filed after them. 2026-08-27 is a Thursday; Friday to Sunday are quiet.
    @Test func aQuietStretchDoesNotUseUpTheHorizon() throws {
        let longWeekend = try #require(ReminderPlan.Schedule(first: 9, last: 21, every: 2, quietWeekdays: [6, 7, 1]))
        let days = Set(slots(now: utc(2026, 8, 27, 20), schedule: longWeekend).map(\.dayOrdinal))
        #expect(days == [20_260_827, 20_260_831, 20_260_901, 20_260_902])
    }

    /// One day of reminders a week, at the fullest schedule: still today and two more reminder days, and still
    /// inside iOS's 64 — quiet days plant nothing, so they cost no requests.
    @Test func aScheduleWithOneDayAWeekStillPlantsItsHorizonInsideTheCap() throws {
        let mondays = try #require(ReminderPlan.Schedule(first: 5, last: 23, every: 1, quietWeekdays: [1, 3, 4, 5, 6, 7]))
        let planned = slots(now: utc(2026, 8, 28, 0, 1), schedule: mondays)
        #expect(Set(planned.map(\.dayOrdinal)) == [20_260_831, 20_260_907], "two Mondays: Friday today is quiet")
        #expect(planned.count <= ReminderPlan.maximumPendingRequests)
        #expect(hoursToday(slots(now: utc(2026, 8, 31, 0, 1), schedule: mondays, horizonDays: 0), day: 20_260_831).count == 19,
                "a horizon of 0 is still today alone")
    }

    @Test func aQuietTodayPlantsNothingToday() throws {
        let fridays = try #require(ReminderPlan.Schedule(first: 9, last: 21, every: 2, quietWeekdays: [6]))
        #expect(hoursToday(slots(now: utc(2026, 8, 28, 8), schedule: fridays)).isEmpty)
        #expect(hoursToday(slots(now: utc(2026, 8, 28, 8), schedule: fridays), day: 20_260_829).count == 7)
    }

    @Test func theFullestScheduleThePlanCanFileStaysInsideTheCap() throws {
        let fullest = try #require(ReminderPlan.Schedule(first: 5, last: 23, every: 1))
        let planned = slots(now: utc(2026, 8, 28, 0, 1), schedule: fullest)
        #expect(planned.count == 19 * 3)
        #expect(planned.count <= ReminderPlan.maximumPendingRequests)
    }

    /// The standard grid's other intervals keep the one-slot bound the two-hour grid has: no interval is
    /// shorter than `quietAfterDrink`.
    @Test func oneDrinkSilencesAtMostOneSlotOnEveryInterval() {
        for every in ReminderPlan.Schedule.intervals {
            // From 06:00, on each interval's own grid: 6–20 every 1 and 2, 6–18 every 3.
            let schedule = ReminderPlan.Schedule.standard.with(first: 6).with(every: every)
            #expect(schedule.every == every && schedule.first == 6)
            // Each slot as its day and hour: `Slot`'s own `Hashable` is main-actor-isolated, and this suite is not.
            let keys = { (planned: [ReminderPlan.Slot]) in Set(planned.map { [$0.dayOrdinal, $0.hour] }) }
            for step in 0..<(24 * 4) {
                let now = utc(2026, 8, 28, 0).addingTimeInterval(TimeInterval(step * 15 * 60))
                let unsilenced = keys(slots(now: now, schedule: schedule))
                let silenced = keys(slots(lastDrink: now, now: now, schedule: schedule))
                #expect(silenced.isSubset(of: unsilenced))
                #expect(unsilenced.subtracting(silenced).count <= 1, "every \(every) h, a drink at \(now)")
            }
        }
    }

    // MARK: Set B — only when behind

    /// Goal 2,100 over seven slots: 300 is due by 09:00, 600 by 11:00, 900 by 13:00.
    @Test func onlyWhenBehindDropsTheSlotsWhoseShareIsCovered() {
        let planned = slots(water: 700, goal: 2_100, now: utc(2026, 8, 28, 8), onlyWhenBehind: true)
        #expect(hoursToday(planned) == [13, 15, 17, 19, 21])
    }

    @Test func aShareCoveredExactlyDropsItsSlot() {
        let planned = slots(water: 600, goal: 2_100, now: utc(2026, 8, 28, 8), onlyWhenBehind: true)
        #expect(hoursToday(planned) == [13, 15, 17, 19, 21])
    }

    @Test func onlyWhenBehindNeverTouchesTomorrow() {
        let planned = slots(water: 2_000, goal: 2_100, now: utc(2026, 8, 28, 8), onlyWhenBehind: true)
        #expect(hoursToday(planned, day: 20_260_829) == ReminderPlan.hours)
    }

    @Test func withNothingDrunkOnlyWhenBehindDropsNothing() {
        let now = utc(2026, 8, 28, 8)
        #expect(slots(goal: 2_100, now: now, onlyWhenBehind: true) == slots(goal: 2_100, now: now))
    }

    /// `due` never falls through a day, so what it drops is always a run at the front of today's slots —
    /// "you're ahead until 15:00" — never a hole in the middle. Swept through every amount short of the goal.
    @Test func onlyWhenBehindDropsARunAtTheFrontOfToday() {
        let now = utc(2026, 8, 28, 8)
        let all = hoursToday(slots(goal: 2_100, now: now))
        for water in stride(from: 0, to: 2_100, by: 50) {
            let kept = hoursToday(slots(water: water, goal: 2_100, now: now, onlyWhenBehind: true))
            #expect(Array(all.suffix(kept.count)) == kept, "\(water) ml left a hole: \(kept)")
        }
    }

    // MARK: Set B — the pace

    @Test func theDueAmountRisesAShareAtEachReminderHour() {
        let due = { (hour: Int, minute: Int) in
            ReminderPlan.due(goal: 2_100, schedule: .standard, at: utc(2026, 8, 28, hour, minute), calendar: utcDay)
        }
        #expect(due(8, 59) == 0)
        #expect(due(9, 0) == 300)
        #expect(due(10, 59) == 300)
        #expect(due(11, 0) == 600)
        #expect(due(21, 0) == 2_100)
        #expect(due(23, 30) == 2_100)
    }

    @Test func theDueAmountRoundsToTheNearestMillilitreAndEndsOnTheGoal() {
        let due = { (hour: Int) in
            ReminderPlan.due(goal: 2_000, schedule: .standard, at: utc(2026, 8, 28, hour), calendar: utcDay)
        }
        #expect(due(9) == 286, "2,000 ÷ 7 = 285.7")
        #expect(due(21) == 2_000)
    }

    @Test func theDueAmountNeverFallsThroughTheDay() {
        var previous = 0
        for step in 0..<(24 * 12) {
            let instant = utc(2026, 8, 28, 0).addingTimeInterval(TimeInterval(step * 5 * 60))
            let due = ReminderPlan.due(goal: 2_500, schedule: .standard, at: instant, calendar: utcDay)
            #expect(due >= previous)
            previous = due
        }
        #expect(previous == 2_500)
    }

    /// 2026-03-08 is New York's spring-forward day: 09:00 is still 09:00 on the wall.
    @Test func theDueAmountFollowsTheWallClockOnADaylightSavingDay() {
        let newYork = gregorian(in: "America/New_York")
        let at = { (hour: Int) in
            newYork.date(from: DateComponents(year: 2026, month: 3, day: 8, hour: hour, minute: 30))!
        }
        #expect(ReminderPlan.due(goal: 2_100, schedule: .standard, at: at(8), calendar: newYork) == 0)
        #expect(ReminderPlan.due(goal: 2_100, schedule: .standard, at: at(9), calendar: newYork) == 300)
        #expect(ReminderPlan.due(goal: 2_100, schedule: .standard, at: at(12), calendar: newYork) == 600)
    }

    @Test func thePaceIsNothingBeforeTheFirstShareAndOnceTheGoalIsMet() {
        let pace = { (water: Int, hour: Int, minute: Int) in
            ReminderPlan.pace(water: water, goal: 2_100, schedule: .standard,
                              now: utc(2026, 8, 28, hour, minute), calendar: utcDay)
        }
        #expect(pace(0, 8, 0) == nil, "nothing is due before 09:00")
        #expect(pace(2_100, 12, 10) == nil, "the goal is met")
        #expect(pace(450, 12, 10) == .behind(150))
        #expect(pace(600, 12, 10) == .onTrack)
    }

    /// Once every share is due — from the last reminder hour to midnight — *behind* is exactly what Home's
    /// status already says is *to go*, so the pace has nothing of its own to add (the walk, W1).
    @Test func thePaceIsNothingOnceEveryShareIsDue() {
        let pace = { (water: Int, hour: Int, minute: Int) in
            ReminderPlan.pace(water: water, goal: 2_100, schedule: .standard,
                              now: utc(2026, 8, 28, hour, minute), calendar: utcDay)
        }
        #expect(pace(450, 20, 59) == .behind(1_350), "1,800 is due before the last share")
        #expect(pace(450, 21, 0) == nil)
        #expect(pace(450, 23, 30) == nil)
    }

    /// Quiet days silence reminders, not the goal.
    @Test func thePaceRunsOnAQuietDayToo() throws {
        let fridays = try #require(ReminderPlan.Schedule(first: 9, last: 21, every: 2, quietWeekdays: [6]))
        #expect(ReminderPlan.pace(water: 450, goal: 2_100, schedule: fridays,
                                  now: utc(2026, 8, 28, 12, 10), calendar: utcDay) == .behind(150))
    }

    // MARK: The caffeine cut-off (spec 2026-11-28-caffeine-design.md R4, §5)

    @Test func theCutoffIsPlantedOnceADayAtItsHour() throws {
        let cutoffs = slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 14).filter { $0.kind == .caffeineCutoff }

        #expect(cutoffs.map(\.dayOrdinal) == [20_260_828, 20_260_829, 20_260_830, 20_260_831])
        #expect(cutoffs.allSatisfy { $0.hour == 14 })
        let first = try #require(cutoffs.first)
        let parts = utcDay.dateComponents([.hour, .minute], from: first.fireDate)
        #expect(parts.hour == 14 && parts.minute == 0)
    }

    /// It names its day and its hour, as a water slot names its own: a cut-off moved to another hour is another slot,
    /// because `reconcile` keeps a request pending under its own name (the walk's find, 2026-11-28). The *caffeine*
    /// between them means it never meets a water slot's name.
    @Test func theCutoffsIdentifierNamesItsDayAndHour() throws {
        let cutoff = try #require(slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 14).first { $0.kind == .caffeineCutoff })
        #expect(cutoff.identifier == "\(ReminderPlan.identifierPrefix)20260828.caffeine.14")
        let moved = try #require(slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 15).first { $0.kind == .caffeineCutoff })
        #expect(moved.identifier == "\(ReminderPlan.identifierPrefix)20260828.caffeine.15")

        let planned = slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 15)
        #expect(Set(planned.map(\.identifier)).count == planned.count, "two slots under one name would collapse into one")
    }

    @Test func aSlotIsWaterUnlessPlantedAsTheCutoff() {
        #expect(slots(now: utc(2026, 8, 28, 12)).allSatisfy { $0.kind == .water })
    }

    /// R4: at an hour the grid reminds at too, the cut-off takes the hour's place — the water slot dropped, never moved.
    @Test func theCutoffTakesItsHoursPlaceAmongTheWater() {
        let today = slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 13).filter { $0.dayOrdinal == 20_260_828 }

        #expect(today.map(\.hour) == [13, 15, 17, 19, 21])
        #expect(today.first?.kind == .caffeineCutoff)
        #expect(today.dropFirst().allSatisfy { $0.kind == .water })
    }

    /// `nextReminder` reads the first slot, so the cut-off stands among the hours in time order.
    @Test func theCutoffStandsInTimeOrder() {
        let planned = slots(now: utc(2026, 8, 28, 12), caffeineCutoff: 14)

        #expect(hoursToday(planned) == [13, 14, 15, 17, 19, 21])
        #expect(planned.map(\.fireDate) == planned.map(\.fireDate).sorted())
    }

    @Test func theGoalSilencesTheWaterAndKeepsTheCutoff() {
        let today = slots(water: 2_000, goal: 2_000, now: utc(2026, 8, 28, 12), caffeineCutoff: 14)
            .filter { $0.dayOrdinal == 20_260_828 }

        #expect(today.map(\.kind) == [.caffeineCutoff])
        #expect(today.map(\.hour) == [14])
    }

    /// 12:05's serving would quiet a water reminder at 13:00; the cut-off answers caffeine, not a drink.
    @Test func aDrinkInTheHourBeforeKeepsTheCutoff() {
        let planned = slots(lastDrink: utc(2026, 8, 28, 12, 5), now: utc(2026, 8, 28, 12, 10), caffeineCutoff: 13)

        #expect(planned.first { $0.dayOrdinal == 20_260_828 }?.kind == .caffeineCutoff)
        #expect(hoursToday(planned).first == 13)
    }

    /// 1,500 of 2,100 at noon covers every share through 17:00, so only 19 and 21 remind of water.
    @Test func onlyWhenBehindKeepsTheCutoff() {
        let planned = slots(water: 1_500, goal: 2_100, now: utc(2026, 8, 28, 12), onlyWhenBehind: true, caffeineCutoff: 14)

        #expect(hoursToday(planned) == [14, 19, 21])
    }

    @Test func aQuietDayPlantsNeitherKind() throws {
        let fridays = try #require(ReminderPlan.Schedule(first: 9, last: 21, every: 2, quietWeekdays: [6]))
        let planned = slots(now: utc(2026, 8, 28, 8), schedule: fridays, caffeineCutoff: 14)

        #expect(hoursToday(planned).isEmpty, "2026-08-28 is a Friday")
        #expect(planned.contains { $0.dayOrdinal == 20_260_829 && $0.kind == .caffeineCutoff })
    }

    @Test func todaysCutoffIsPlantedOnlyWhileItsHourIsAhead() {
        let atTheHour = slots(now: utc(2026, 8, 28, 14), caffeineCutoff: 14)
        #expect(!atTheHour.contains { $0.dayOrdinal == 20_260_828 && $0.kind == .caffeineCutoff })
        #expect(atTheHour.contains { $0.dayOrdinal == 20_260_829 && $0.kind == .caffeineCutoff })

        let aMinuteBefore = slots(now: utc(2026, 8, 28, 13, 59), caffeineCutoff: 14)
        #expect(aMinuteBefore.contains { $0.dayOrdinal == 20_260_828 && $0.kind == .caffeineCutoff })
    }

    /// D8: the cut-off rides on *Smart reminders*, so switching them off clears it too.
    @Test func theCutoffNeedsSmartReminders() {
        #expect(slots(enabled: false, caffeineCutoff: 14).isEmpty)
    }

    @Test func withoutACutoffThePlanIsUnchanged() {
        #expect(slots(now: utc(2026, 8, 28, 12), caffeineCutoff: nil) == slots(now: utc(2026, 8, 28, 12)))
    }

    /// D7: eight a day on the standard grid while the cut-off is on, and still inside the cap.
    @Test func theHorizonCountsTheCutoff() {
        let planned = slots(now: utc(2026, 8, 28, 0, 1), caffeineCutoff: 14)

        #expect(planned.count == (ReminderPlan.hours.count + 1) * (ReminderPlan.horizonDays + 1))
        #expect(planned.count <= ReminderPlan.maximumPendingRequests)
    }

    /// The densest schedule, nineteen a day: with the cut-off on, today and two days more.
    @Test func theDensestScheduleWithTheCutoffStaysInsideTheCap() throws {
        let hourly = try #require(ReminderPlan.Schedule(first: 5, last: 23, every: 1))
        let planned = slots(now: utc(2026, 8, 28, 0, 1), schedule: hourly, caffeineCutoff: 14)

        #expect(planned.count <= ReminderPlan.maximumPendingRequests)
        #expect(Set(planned.map(\.dayOrdinal)).count == 3)
    }
}
