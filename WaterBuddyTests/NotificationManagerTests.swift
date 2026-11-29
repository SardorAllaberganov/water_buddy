//
//  NotificationManagerTests.swift
//  WaterBuddyTests
//
//  Created by Sardor Allaberganov on 28/08/26.
//

import Foundation
import Testing
import UserNotifications
@testable import WaterBuddy

// MARK: - Fixtures

private func gregorian(in timeZone: String) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: timeZone)!
    calendar.locale = Locale(identifier: "en_US_POSIX")
    return calendar
}

private let utcDay = gregorian(in: "UTC")

private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12) -> Date {
    utcDay.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

/// A stand-in for the notification centre.
///
/// `UNUserNotificationCenter` cannot be faked by subclassing — its `init` is `NS_UNAVAILABLE`, so a
/// subclass compiles and then cannot be constructed — and `UNNotificationSettings` cannot be built
/// either. That is why ``ReminderScheduler`` is a struct of closures rather than a protocol: the
/// seam is the only thing a test can stand behind.
private final class SchedulerSpy {
    /// What the centre holds, as the seam reads it back: each request with the words it was filed in.
    var held: [PendingReminder] = []
    /// The identifiers in ``held``, for the tests that only ask what is filed.
    var pending: [String] { held.map(\.identifier) }
    var added: [String] = []
    var removedPending: [String] = []
    var removedDelivered: [String] = []
    /// The hour each pending request's trigger names, as the centre would fire it.
    var fireHours: [String: Int] = [:]
    var pendingReads = 0
    var status: UNAuthorizationStatus = .authorized
    /// Identifiers whose `add` should fail, and with what.
    var failures: [String: Error] = [:]

    func scheduler() -> ReminderScheduler {
        ReminderScheduler(
            pending: { [self] in
                pendingReads += 1
                return held
            },
            add: { [self] request in
                if let error = failures[request.identifier] { throw error }
                added.append(request.identifier)
                // As the centre does: a request under an identifier already pending replaces it.
                held.removeAll { $0.identifier == request.identifier }
                held.append(PendingReminder(request))
                fireHours[request.identifier] = (request.trigger as? UNCalendarNotificationTrigger)?.dateComponents.hour
            },
            removePending: { [self] ids in
                removedPending.append(contentsOf: ids)
                held.removeAll { ids.contains($0.identifier) }
                ids.forEach { fireHours[$0] = nil }
            },
            removeDelivered: { [self] ids in removedDelivered.append(contentsOf: ids) },
            setCategories: { _ in },
            authorizationStatus: { [self] in status },
            requestAuthorization: { true }
        )
    }
}

/// Whether `identifier` names a caffeine cut-off: the prefix, a day, *caffeine* and a two-digit hour (rule
/// `80-notifications`).
private func namesACutoff(_ identifier: String) -> Bool {
    identifier.hasPrefix(ReminderPlan.identifierPrefix)
        && identifier.dropFirst(ReminderPlan.identifierPrefix.count)
            .range(of: #"^\d{8}\.caffeine\.\d{2}$"#, options: .regularExpression) != nil
}

private func plan(
    now: Date = utc(2026, 8, 28, 12),
    water: Int = 0,
    caffeineCutoff: Int? = nil,
    horizonDays: Int = 1
) -> [ReminderPlan.Slot] {
    ReminderPlan.slots(
        enabled: true,
        currentWater: water,
        dailyGoal: 2_000,
        lastDrink: nil,
        now: now,
        calendar: utcDay,
        caffeineCutoff: caffeineCutoff,
        horizonDays: horizonDays
    )
}

/// A centre two reconciles can reach at the same time.
///
/// ``SchedulerSpy`` stays a plain class on purpose: the suite that uses it calls `reconcile` one
/// pass at a time. ``ReconcileQueueTests`` hands each pass to another task — and against the
/// one-`Task`-per-call shape the queue replaced, two passes genuinely overlap — so this one keeps
/// its state behind a lock. `@unchecked` because the lock, not the compiler, is what makes it safe.
private final class SharedCentre: @unchecked Sendable {
    private let lock = NSLock()
    private var pending: [PendingReminder] = []
    private var added: [String] = []

    var pendingNow: [String] { lock.withLock { pending.map(\.identifier) } }
    var addedSoFar: [String] { lock.withLock { added } }

    /// - Parameter readDelay: how long *this* scheduler's read of the pending set takes. It answers
    ///   with whatever is pending once the delay is over, so a slow read can come back after a later
    ///   pass has already changed the set — the overtaking this exists to stage.
    func scheduler(readDelay: Duration = .zero) -> ReminderScheduler {
        ReminderScheduler(
            pending: { [self] in
                if readDelay > .zero { try? await Task.sleep(for: readDelay) }
                return lock.withLock { pending }
            },
            add: { [self] request in
                lock.withLock {
                    added.append(request.identifier)
                    pending.removeAll { $0.identifier == request.identifier }
                    pending.append(PendingReminder(request))
                }
            },
            removePending: { [self] identifiers in
                lock.withLock { pending.removeAll { identifiers.contains($0.identifier) } }
            },
            removeDelivered: { _ in },
            setCategories: { _ in },
            authorizationStatus: { .authorized },
            requestAuthorization: { true }
        )
    }
}

// MARK: - Tests

/// Applying a plan to the notification centre.
///
/// Not `@MainActor`: ``NotificationManager/reconcile(_:calendar:strings:using:)`` has to be callable from
/// `AddWaterIntent.perform()` in the widget extension, which is the whole reason it is `async` and
/// awaits its adds.
struct NotificationManagerTests {

    @Test func reconcileSchedulesEveryPlannedSlot() async {
        let spy = SchedulerSpy()
        let slots = plan()

        let outcome = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.added.sorted() == slots.map(\.identifier).sorted())
        #expect(outcome.added.sorted() == slots.map(\.identifier).sorted())
        #expect(outcome.failed.isEmpty)
    }

    /// The property that makes it safe to call from `refresh()` on every foreground.
    @Test func reconcileIsIdempotent() async {
        let spy = SchedulerSpy()
        let slots = plan()

        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())
        spy.added.removeAll()
        let second = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.added.isEmpty, "a second run with an unchanged plan must schedule nothing")
        #expect(second.added.isEmpty)
        #expect(spy.removedPending.isEmpty)
    }

    @Test func reconcileRemovesSlotsThatHaveDroppedOutOfThePlan() async {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(now: utc(2026, 8, 28, 12)), calendar: utcDay, strings: .main, using: spy.scheduler())
        spy.added.removeAll()

        // Two hours later the 13:00 slot is in the past and must come off.
        let dropped = "\(ReminderPlan.identifierPrefix)20260828.13"
        _ = await NotificationManager.reconcile(plan(now: utc(2026, 8, 28, 14)), calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.removedPending.contains(dropped))
        #expect(!spy.pending.contains(dropped))
    }

    /// A delivered banner lives in a **separate** list from the pending one. Clearing only pending
    /// leaves a nag sitting in Notification Center after the user has already drunk.
    @Test func reconcileAlsoClearsDeliveredNotificationsForDroppedSlots() async {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(now: utc(2026, 8, 28, 12)), calendar: utcDay, strings: .main, using: spy.scheduler())

        let dropped = "\(ReminderPlan.identifierPrefix)20260828.13"
        _ = await NotificationManager.reconcile(plan(now: utc(2026, 8, 28, 14)), calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.removedDelivered.contains(dropped))
    }

    /// From the widget process `removeAllPendingNotificationRequests()` would clear the **app's**
    /// entire set — the centre an extension resolves is the containing app's, not its own.
    @Test func reconcileNeverTouchesRequestsItDoesNotOwn() async {
        let spy = SchedulerSpy()
        spy.held = [
            PendingReminder(identifier: "com.someone.else.request", title: "", body: "", category: ""),
            PendingReminder(identifier: "\(ReminderPlan.identifierPrefix)19990101.09", title: "", body: "", category: ""),
        ]

        _ = await NotificationManager.reconcile(plan(), calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.pending.contains("com.someone.else.request"), "a foreign request was removed")
        #expect(spy.removedPending == ["\(ReminderPlan.identifierPrefix)19990101.09"])
    }

    @Test func anEmptyPlanRemovesEverythingOfOurs() async {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(), calendar: utcDay, strings: .main, using: spy.scheduler())
        let ours = spy.pending

        _ = await NotificationManager.reconcile([], calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.removedPending.sorted() == ours.sorted())
        #expect(spy.pending.isEmpty)
    }

    /// `removePendingNotificationRequests(withIdentifiers:)` has no completion handler and no async
    /// form, yet Apple documents it as executing asynchronously on another thread. A widget process
    /// torn down straight after `perform()` returns can lose it. When a reconcile only removes,
    /// it therefore ends on an awaited read, which forces a round trip the removal is ordered
    /// behind.
    @Test func aRemoveOnlyReconcileEndsOnAnAwaitedRoundTrip() async {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(), calendar: utcDay, strings: .main, using: spy.scheduler())
        let readsAfterFirst = spy.pendingReads

        _ = await NotificationManager.reconcile([], calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.pendingReads >= readsAfterFirst + 2, "a remove-only pass must await a read behind it")
    }

    // MARK: Failure

    @Test func aDeniedAuthorizationIsReportedRatherThanSwallowed() async {
        let spy = SchedulerSpy()
        let slots = plan()
        let first = slots[0].identifier
        spy.failures[first] = NSError(
            domain: UNErrorDomain,
            code: Int(UNError.Code.notificationsNotAllowed.rawValue)
        )

        let outcome = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(outcome.deniedAuthorization)
        #expect(outcome.failed.contains(first))
    }

    /// One bad request must not abandon the rest of the day.
    @Test func oneFailedAddDoesNotStopTheRemainingSlots() async {
        let spy = SchedulerSpy()
        let slots = plan()
        spy.failures[slots[0].identifier] = NSError(domain: UNErrorDomain, code: 1_000)

        let outcome = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(outcome.failed == [slots[0].identifier])
        #expect(outcome.added.count == slots.count - 1)
    }

    // MARK: Content

    /// Rule `70-privacy`: a delivered banner renders on a locked screen, outside the App Group
    /// boundary. The copy names no total, no goal and no serving.
    @Test func theReminderCopyCarriesNoUserValues() {
        let content = NotificationManager.reminderContent(in: .main)
        let button = NotificationManager.reminderCategory(in: .main, glyph: "mug.fill").actions.map(\.title)

        let text = ([content.title, content.body] + button).joined(separator: " ")
        let carriesAFigure = text.contains { $0.isNumber }
        #expect(!carriesAFigure, "reminder copy must not carry a figure: \(text)")
        #expect(content.interruptionLevel == .active, ".timeSensitive would need an entitlement")
    }

    /// So a reminder the widget extension files carries the button too: iOS looks the category up
    /// among the app's registered ones when it shows the notification.
    @Test func theReminderCarriesTheButtonsCategory() {
        let content = NotificationManager.reminderContent(in: .main)

        #expect(content.categoryIdentifier == NotificationManager.reminderCategoryIdentifier)
    }

    /// One button, and a press that runs where the user is: not `.foreground`, which would open the
    /// app; not `.authenticationRequired`, which would ask for the passcode (rule `70-privacy`); not
    /// `.destructive`.
    @Test func theCategoryOffersOneButtonThatLogsWithoutOpeningTheApp() throws {
        let category = NotificationManager.reminderCategory(in: .main, glyph: "mug.fill")

        #expect(category.identifier == NotificationManager.reminderCategoryIdentifier)
        #expect(category.options.isEmpty, "no category option — a dismissal must not reach the app")
        #expect(category.actions.count == 1)
        let action = try #require(category.actions.first)
        #expect(action.identifier == NotificationManager.logTheGlassActionIdentifier)
        #expect(action.options.isEmpty, "not .foreground, .authenticationRequired or .destructive")
        #expect(action.icon != nil, "the Glass's glyph")
    }

    /// The title follows the bundle passed — never `Bundle.main` — so the button is in the language
    /// the reminder beside it was filed in.
    @Test func theButtonsTitleIsComposedInTheBundlePassed() throws {
        let russian = try #require(Bundle.main.url(forResource: "ru", withExtension: "lproj").flatMap(Bundle.init(url:)))
        let expected = russian.localizedString(forKey: "Log a Glass", value: nil, table: nil)
        try #require(expected != "Log a Glass", "the Russian bundle must translate it, or this proves nothing")

        let action = try #require(NotificationManager.reminderCategory(in: russian, glyph: "mug.fill").actions.first)

        #expect(action.title == expected)
    }

    /// The glyph is handed in, never compiled in: the middle vessel can be any vessel (D3, D19).
    @Test func theButtonWearsWhicheverGlyphItIsHanded() throws {
        for glyph in VesselGlyph.allCases {
            let category = NotificationManager.reminderCategory(in: .main, glyph: glyph.symbol)
            #expect(try #require(category.actions.first).icon != nil, "\(glyph.symbol)")
        }
    }

    /// Only the button logs. A tap on the reminder itself opens the app, as it always did, and logs
    /// nothing; a dismissal never reaches the app, but would log nothing either.
    @Test func onlyTheButtonLogsTheGlass() {
        #expect(ReminderResponder.logsTheGlass(for: NotificationManager.logTheGlassActionIdentifier))
        #expect(!ReminderResponder.logsTheGlass(for: UNNotificationDefaultActionIdentifier))
        #expect(!ReminderResponder.logsTheGlass(for: UNNotificationDismissActionIdentifier))
    }

    // MARK: Wording

    /// What the seam reads back: the identifier and the three things a reminder shows.
    @Test func aPendingReminderIsReadOffItsRequest() {
        let identifier = "\(ReminderPlan.identifierPrefix)20260828.09"
        let content = UNMutableNotificationContent()
        content.title = "Title"
        content.body = "Body"
        content.categoryIdentifier = "category"

        let read = PendingReminder(UNNotificationRequest(identifier: identifier, content: content, trigger: nil))

        #expect(read == PendingReminder(identifier: identifier, title: "Title", body: "Body", category: "category"))
        #expect(read.isWorded(like: content))
        content.body = "Other"
        #expect(!read.isWorded(like: content), "a reminder in other words must not read as filed")
        content.body = "Body"
        content.categoryIdentifier = ""
        #expect(!read.isWorded(like: content), "a reminder under another category must not read as filed")
    }

    /// A reminder pending in other words is filed again under its own identifier — which replaces
    /// it — rather than skipped because its identifier is pending. Nothing is removed and no slot
    /// moves (spec 2026-10-15 §3.7).
    @Test func aPendingReminderInOtherWordsIsFiledAgainInPlace() async throws {
        let spy = SchedulerSpy()
        let slots = plan()
        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())
        let filed = spy.pending
        try #require(spy.held.count >= 2)
        let otherTitle = spy.held[0].identifier
        let otherBody = spy.held[1].identifier
        spy.held[0].title = "Old words"
        spy.held[1].body = "Old words"
        spy.added.removeAll()

        let outcome = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.added.sorted() == [otherTitle, otherBody].sorted())
        #expect(outcome.added.sorted() == [otherTitle, otherBody].sorted())
        #expect(spy.removedPending.isEmpty, "a re-file replaces; it never removes")
        #expect(spy.pending.sorted() == filed.sorted(), "no slot moved")
        let content = NotificationManager.reminderContent(in: .main)
        #expect(spy.held.allSatisfy { $0.isWorded(like: content) })
    }

    /// What the language setter's re-plan does: every pending reminder, filed in English, is filed
    /// again in Russian.
    @Test func aReconcileInAnotherLanguageFilesEveryPendingReminderAgainInIt() async throws {
        let english = try #require(Bundle.main.url(forResource: "en", withExtension: "lproj").flatMap(Bundle.init(url:)))
        let russian = try #require(Bundle.main.url(forResource: "ru", withExtension: "lproj").flatMap(Bundle.init(url:)))
        let inRussian = NotificationManager.reminderContent(in: russian)
        try #require(
            inRussian.title != NotificationManager.reminderContent(in: english).title,
            "the two languages must differ, or this proves nothing"
        )
        let spy = SchedulerSpy()
        let slots = plan()
        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: english, using: spy.scheduler())
        let filed = spy.pending
        spy.added.removeAll()

        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: russian, using: spy.scheduler())

        #expect(spy.added.sorted() == filed.sorted())
        #expect(spy.removedPending.isEmpty)
        #expect(spy.held.allSatisfy { $0.isWorded(like: inRussian) })
    }

    /// The update from 1.1: up to 28 reminders pending in the same words with no category. Skipped
    /// by identifier, they would show no button for up to four days — in the release whose notes
    /// announce it. The first reconcile after the update files every one again, with it.
    @Test func aReminderFiledBeforeTheButtonIsFiledAgainWithIt() async {
        let spy = SchedulerSpy()
        let slots = plan()
        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())
        let filed = spy.pending
        // As 1.1 filed them: the same words, no category.
        for index in spy.held.indices { spy.held[index].category = "" }
        spy.added.removeAll()

        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.added.sorted() == filed.sorted())
        #expect(spy.removedPending.isEmpty)
        #expect(spy.held.allSatisfy { $0.category == NotificationManager.reminderCategoryIdentifier })
    }

    // MARK: The caffeine cut-off (spec 2026-11-28-caffeine-design.md §5)

    /// Each kind in its own words, under the one category, so the cut-off carries *Log a Glass* too.
    @Test func theCutoffIsFiledInItsOwnWordsUnderTheOneCategory() async throws {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(caffeineCutoff: 14), calendar: utcDay, strings: .main, using: spy.scheduler())

        let cutoff = try #require(spy.held.first { namesACutoff($0.identifier) })
        let water = try #require(spy.held.first { !namesACutoff($0.identifier) })
        #expect(cutoff.isWorded(like: NotificationManager.reminderContent(for: .caffeineCutoff, in: .main)))
        #expect(water.isWorded(like: NotificationManager.reminderContent(in: .main)))
        #expect(cutoff.title != water.title)
        #expect(cutoff.category == NotificationManager.reminderCategoryIdentifier)
    }

    @Test func theCutoffsWordsAreItsOwn() {
        let english = AppLanguage.english.bundle
        let cutoff = NotificationManager.reminderContent(for: .caffeineCutoff, in: english)
        #expect(cutoff.title == "Caffeine cut-off")
        #expect(cutoff.body == "Switch to water for the rest of the day.")
        #expect(cutoff.interruptionLevel == .active)

        // Water's words are unchanged, and `reminderContent(in:)` still files them.
        let water = NotificationManager.reminderContent(for: .water, in: english)
        let unchanged = NotificationManager.reminderContent(in: english)
        #expect(water.title == "Time for water")
        #expect(water.title == unchanged.title && water.body == unchanged.body)
        #expect(water.categoryIdentifier == unchanged.categoryIdentifier)
    }

    /// Rule `70-privacy`: the cut-off lands on a locked screen too, so it names no figure either.
    @Test func theCutoffCopyCarriesNoUserValues() {
        let content = NotificationManager.reminderContent(for: .caffeineCutoff, in: .main)
        let text = [content.title, content.body].joined(separator: " ")
        let carriesAFigure = text.contains { $0.isNumber }
        #expect(!carriesAFigure, "the cut-off must not carry a figure: \(text)")
    }

    /// A cut-off filed in water's words — as a reconcile that knew one wording would have filed it — is filed
    /// again in its own, in place.
    @Test func aCutoffInOtherWordsIsFiledAgainInPlace() async throws {
        let spy = SchedulerSpy()
        let slots = plan(caffeineCutoff: 14)
        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())
        let index = try #require(spy.held.firstIndex { namesACutoff($0.identifier) })
        let identifier = spy.held[index].identifier
        let water = NotificationManager.reminderContent(in: .main)
        spy.held[index].title = water.title
        spy.held[index].body = water.body
        spy.added.removeAll()

        _ = await NotificationManager.reconcile(slots, calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(spy.added == [identifier])
        #expect(spy.removedPending.isEmpty, "a re-file replaces; it never removes")
    }

    @Test func turningTheCutoffOffRemovesItByName() async {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(caffeineCutoff: 14), calendar: utcDay, strings: .main, using: spy.scheduler())
        _ = await NotificationManager.reconcile(plan(), calendar: utcDay, strings: .main, using: spy.scheduler())

        #expect(!spy.removedPending.isEmpty)
        #expect(spy.removedPending.allSatisfy(namesACutoff))
        #expect(spy.removedDelivered.sorted() == spy.removedPending.sorted())
        #expect(!spy.pending.contains(where: namesACutoff))
    }

    /// The walk's find (2026-11-28): a cut-off moved to another hour fires at that hour. `reconcile` skips a request
    /// pending under its own name in its own words, so a name that left the hour out kept the first hour's trigger —
    /// the cut-off turned on at 14:00 and moved to 11:00 stayed at 14:00. Named by its day and hour, as a water slot is,
    /// the old hour's request goes with the plan that dropped it and the new one is filed.
    @Test func aCutoffMovedToAnotherHourFiresAtThatHour() async throws {
        let spy = SchedulerSpy()
        _ = await NotificationManager.reconcile(plan(caffeineCutoff: 14), calendar: utcDay, strings: .main, using: spy.scheduler())
        _ = await NotificationManager.reconcile(plan(caffeineCutoff: 16), calendar: utcDay, strings: .main, using: spy.scheduler())

        // Found by what it is, not by how it is named, so the test reads the hour whatever the name's shape.
        let today = spy.pending.filter { $0.hasPrefix("\(ReminderPlan.identifierPrefix)20260828.") && $0.contains("caffeine") }
        #expect(today.count == 1, "one cut-off a day: \(today)")
        let identifier = try #require(today.first)
        #expect(spy.fireHours[identifier] == 16, "today's cut-off fires at \(String(describing: spy.fireHours[identifier]))")
    }
}

// MARK: - One reconcile at a time

/// ``ReconcileQueue``: reconciles run one at a time, in the order they were asked for.
///
/// Not `@MainActor`, like ``NotificationManagerTests``: the queue's one production caller,
/// `DataManager.requestReminderReschedule`, is `nonisolated`, so a queue only the main actor could
/// reach would not compile there — and this suite fails to compile first (rule `43-concurrency`).
///
/// **The first `Task.sleep`s in this target, so their job is stated.** Each only gives an operation
/// asked for *later* the time to overtake one asked for earlier. A queue that keeps call order
/// spends that time waiting, and nothing it does then can fail an assertion; only the
/// one-`Task`-per-call shape the queue replaced is exposed by it. The time limit is for a queue that
/// loses an operation: cancelling the test ends its wait, because an `AsyncStream` stops iterating
/// when its task is cancelled, so the gate fails in minutes rather than hanging. Minutes, not one:
/// on Xcode 27 `xcodebuild` reads a time limit as a test timeout and relaunches the host for the
/// tests after it, so three tests that each time out cost three runs (measured: 647 seconds).
@Suite(.timeLimit(.minutes(1)))
struct ReconcileQueueTests {

    @Test func aSlowOperationAskedForFirstStillFinishesFirst() async {
        let queue = ReconcileQueue()
        let (finished, finish) = AsyncStream<String>.makeStream()

        queue.enqueue {
            try? await Task.sleep(for: .milliseconds(100))
            finish.yield("older")
        }
        queue.enqueue { finish.yield("newer") }

        let order = await finished.prefix(2).reduce(into: [String]()) { $0.append($1) }
        #expect(order == ["older", "newer"])
    }

    /// Known issue #46, through the real `reconcile`. A mutation plans twice — `refresh()` on the
    /// rows from before a drink, `recomputeToday()` on the rows after — and a drink at 12:20 drops
    /// the 13:00 slot. If the older pass reads the pending set after the newer one has removed that
    /// slot, it files it again: the one reminder the drink was meant to skip.
    @Test func anOlderPlanCannotRefileTheSlotANewerPlanDropped() async throws {
        let drink = utcDay.date(from: DateComponents(year: 2026, month: 8, day: 28, hour: 12, minute: 20))!
        let older = ReminderPlan.slots(
            enabled: true, currentWater: 0, dailyGoal: 2_000, lastDrink: nil, now: drink, calendar: utcDay
        )
        let newer = ReminderPlan.slots(
            enabled: true, currentWater: 250, dailyGoal: 2_000, lastDrink: drink, now: drink, calendar: utcDay
        )
        // Before the drink, the app had already filed the older plan.
        let centre = SharedCentre()
        await NotificationManager.reconcile(older, calendar: utcDay, strings: .main, using: centre.scheduler())
        let filedBeforeTheDrink = centre.addedSoFar

        // Without a slot the drink drops there is nothing to refile, and the expectations below
        // would pass for any queue at all. Checked through what each plan files rather than off the
        // slots themselves: a `Slot`'s members are main-actor-isolated in the app target, and this
        // suite is not.
        let thirteen = "\(ReminderPlan.identifierPrefix)20260828.13"
        let newerAlone = SharedCentre()
        await NotificationManager.reconcile(newer, calendar: utcDay, strings: .main, using: newerAlone.scheduler())
        try #require(filedBeforeTheDrink.contains(thirteen))
        try #require(!newerAlone.pendingNow.contains(thirteen))

        let queue = ReconcileQueue()
        let (finished, finish) = AsyncStream<Void>.makeStream()

        queue.enqueue {
            await NotificationManager.reconcile(
                older, calendar: utcDay, strings: .main, using: centre.scheduler(readDelay: .milliseconds(100))
            )
            finish.yield()
        }
        queue.enqueue {
            await NotificationManager.reconcile(newer, calendar: utcDay, strings: .main, using: centre.scheduler())
            finish.yield()
        }
        for await _ in finished.prefix(2) {}

        #expect(!centre.pendingNow.contains(thirteen), "the older plan filed the dropped slot again")
        #expect(centre.addedSoFar.dropFirst(filedBeforeTheDrink.count).isEmpty)
    }

    /// The worker outlives an empty queue: a reconcile asked for after the last one has finished
    /// still runs. It cannot fail against the one-`Task`-per-call shape, which had no worker to lose,
    /// so it is proven by mutation instead.
    @Test func anOperationAskedForAfterTheQueueWentIdleStillRuns() async {
        let queue = ReconcileQueue()
        let (finished, finish) = AsyncStream<String>.makeStream()
        var arrivals = finished.makeAsyncIterator()

        queue.enqueue { finish.yield("first") }
        let first = await arrivals.next()
        #expect(first == "first")

        queue.enqueue { finish.yield("second") }
        let second = await arrivals.next()
        #expect(second == "second")
    }
}
