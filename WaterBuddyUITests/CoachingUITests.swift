//
//  CoachingUITests.swift
//  WaterBuddyUITests
//
//  Created by Sardor Allaberganov on 30/10/26.
//

import XCTest

/// Set B's controls for a Premium holder (spec `2026-10-30-coaching-design.md` D13): the DEBUG fresh start,
/// cleared at every launch, with `-WaterBuddyPremiumHeld`'s lifetime purchase from no store (rule
/// `85-testing`) — and for a lapsed holder, with `-WaterBuddyCoachingSeed`'s settings left behind and
/// `-WaterBuddyPremium`'s offer (spec `2026-10-31-finish-set-b-design.md` D8). Only `testThePaceLineIsPremiums`
/// needs the clock; the pace's arithmetic is pinned by unit tests.
final class CoachingUITests: XCTestCase {

    /// The paywall's headline: it is open while this is on screen.
    private static let paywallHeadline = "Make WaterBuddy yours, and drink with a plan."

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// A fresh start with `arguments` beside it, past the welcome, on Settings or left on Home.
    @MainActor
    private func launch(_ arguments: [String], toSettings: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyFreshStart", "YES"] + arguments
        app.launch()
        completeWelcomeIfShown(app)
        guard toSettings else { return app }
        // Straight after the welcome the tab's button can be listed twice while the step leaves; the first
        // match is the bar's (set A's step 4 met this on History, `docs/AI_CONTEXT.md`).
        let settings = app.buttons["Settings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        tapWhenReady(settings)
        return app
    }

    @MainActor
    private func launchHoldingPremium() -> XCUIApplication {
        launch(["-WaterBuddyPremiumHeld", "YES"])
    }

    /// The pace line, by its label, whatever type XCUITest gives the element.
    @MainActor
    private func paceLine(in app: XCUIApplication) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(identifier: "Pace")
    }

    @MainActor
    private func scheduleRow(in app: XCUIApplication) -> XCUIElement {
        let row = app.buttons["Schedule"]
        XCTAssertTrue(row.waitForExistence(timeout: 10), "no Schedule row")
        for _ in 0..<5 where !row.isHittable { app.swipeUp() }
        return row
    }

    /// *Only when behind*, scrolled clear of the tab bar, whichever bar is drawn (``scrollClearOfTheBar(_:in:)``):
    /// it is the switch whose taps the bar took, on iOS 27.0 and on 18.6 (`docs/AI_CONTEXT.md` #209).
    @MainActor
    private func behindSwitch(in app: XCUIApplication) -> XCUIElement {
        let behind = app.switches["Only when behind"]
        XCTAssertTrue(behind.waitForExistence(timeout: 5))
        scrollClearOfTheBar(behind, in: app)
        return behind
    }

    @MainActor
    func testTheScheduleSheetsControlsAreOneElementEach() throws {
        let app = launchHoldingPremium()
        XCTAssertEqual(app.buttons.matching(identifier: "Schedule").count, 1)
        XCTAssertEqual(app.switches.matching(identifier: "Only when behind").count, 1)
        tapWhenReady(scheduleRow(in: app))

        XCTAssertTrue(app.buttons["Every 2 hours"].waitForExistence(timeout: 5), "no schedule sheet")
        // A `Menu` is listed as a button on iOS 27. Should XCUITest type it otherwise on a runtime, count it by
        // that type — never narrow the query to make one pass (rule `65-accessibility`).
        for label in ["First reminder", "Last reminder", "Every hour", "Every 2 hours", "Every 3 hours"] {
            XCTAssertEqual(app.buttons.matching(identifier: label).count, 1, "\(label) is not one element")
        }
        XCTAssertFalse(app.buttons["Standard schedule"].exists, "the standard schedule offers itself")
        XCTAssertFalse(app.buttons["Remind me every day"].exists, "a holder was offered a locked user's way back")
        for day in ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"] {
            XCTAssertEqual(app.buttons.matching(identifier: day).count, 1, "\(day) is not one element")
            XCTAssertTrue(app.buttons[day].isSelected, "\(day) does not keep its reminders")
            XCTAssertNotEqual(app.buttons[day].value as? String, "Premium", "a holder's \(day) is spoken as locked")
        }
        XCTAssertTrue(app.buttons["Every 2 hours"].isSelected)
        XCTAssertEqual(app.buttons.matching(identifier: "Done").count, 1)
    }

    @MainActor
    func testAChangeInTheSheetShowsInTheRow() throws {
        let app = launchHoldingPremium()
        tapWhenReady(scheduleRow(in: app))

        tapWhenReady(app.buttons["Every 3 hours"])
        XCTAssertTrue(app.buttons["Every 3 hours"].isSelected)
        tapWhenReady(app.buttons["Saturday"])
        XCTAssertFalse(app.buttons["Saturday"].isSelected, "Saturday kept its reminders")
        XCTAssertTrue(app.buttons["Standard schedule"].waitForExistence(timeout: 3))
        app.buttons["Done"].tap()

        let row = scheduleRow(in: app)
        XCTAssertTrue((row.value as? String ?? "").contains("every 3 hours"), "the row says \(row.value ?? "nothing")")
        // Named in full, as the sheet's discs speak it (spec `2026-10-31-finish-set-b-design.md` D5).
        XCTAssertTrue((row.value as? String ?? "").contains("Not on Saturday"), "the row says \(row.value ?? "nothing")")
    }

    /// The last day keeping its reminders cannot be turned off, and says so: dimmed, still selected (D6).
    @MainActor
    func testTheLastDayKeepingRemindersCannotBeTurnedOff() throws {
        let app = launchHoldingPremium()
        tapWhenReady(scheduleRow(in: app))
        XCTAssertTrue(app.buttons["Sunday"].waitForExistence(timeout: 5), "no schedule sheet")

        XCTAssertTrue(app.buttons["Saturday"].isEnabled, "a day was dimmed while six kept their reminders")
        for day in ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday"] {
            tapWhenReady(app.buttons[day])
            XCTAssertFalse(app.buttons[day].isSelected, "\(day) kept its reminders")
        }
        let last = app.buttons["Saturday"]
        XCTAssertTrue(last.isSelected, "the last day lost its reminders")
        XCTAssertFalse(last.isEnabled, "the last day keeping reminders can still be tapped")
        XCTAssertTrue(app.buttons["Friday"].isEnabled, "a quiet day cannot come back")
    }

    /// Since 1.6 the hours and the interval are anyone's (spec `2026-12-14-after-the-competitor-report-design.md`
    /// §5.1): a free user changes them in the sheet, which offers no way back to a schedule they can still edit.
    /// The fresh start, so the change never outlives the test.
    @MainActor
    func testAFreeUserChangesTheInterval() throws {
        let app = launch(["-WaterBuddyPremium", "YES"])
        let row = scheduleRow(in: app)
        XCTAssertFalse((row.value as? String ?? "").contains("Premium"), "the free row is spoken as locked")
        tapWhenReady(row)
        XCTAssertTrue(app.buttons["Every 3 hours"].waitForExistence(timeout: 5), "the row opened no sheet")
        XCTAssertFalse(app.staticTexts[Self.paywallHeadline].exists, "the row opened the paywall")

        tapWhenReady(app.buttons["Every 3 hours"])
        XCTAssertTrue(app.buttons["Every 3 hours"].isSelected, "a free user could not change the interval")
        XCTAssertFalse(app.buttons["Remind me every day"].exists, "offered with no quiet day to clear")
        app.buttons["Done"].tap()
        let value = scheduleRow(in: app).value as? String ?? ""
        XCTAssertTrue(value.contains("every 3 hours"), "the row says \(value)")
    }

    /// A lapsed holder (D2, D8): what was set keeps working; the switch turns off for free and on only through the
    /// paywall. Since 1.6 the row opens the sheet for anyone and is not spoken as locked: the quiet days are, and
    /// *Remind me every day* turns them back on for free, keeping the hours.
    @MainActor
    func testALapsedHoldersSettingsKeepWorkingAndTurnOffForFree() throws {
        let app = launch(["-WaterBuddyCoachingSeed", "YES", "-WaterBuddyPremium", "YES"])

        let value = scheduleRow(in: app).value as? String ?? ""
        XCTAssertTrue(value.contains("every 2 hours"), "the row says \(value)")
        XCTAssertTrue(value.contains("Not on Saturday"), "the lapse lost the quiet day: \(value)")
        XCTAssertFalse(value.contains("Premium"), "the free row is spoken as locked: \(value)")
        XCTAssertFalse(app.buttons["Use the standard schedule"].exists, "Settings kept the old way back")

        let behind = behindSwitch(in: app)
        XCTAssertEqual(behind.value as? String, "1", "the lapse lost what was set")
        tapWhenReady(behind)
        XCTAssertFalse(app.staticTexts[Self.paywallHeadline].waitForExistence(timeout: 2),
                       "turning the switch off opened the paywall")
        XCTAssertEqual(app.switches["Only when behind"].value as? String, "0", "turning it off is not free")
        tapWhenReady(app.switches["Only when behind"])
        XCTAssertTrue(app.staticTexts[Self.paywallHeadline].waitForExistence(timeout: 5),
                      "turning it back on did not open the paywall")
        app.buttons["Not now"].tap()
        XCTAssertEqual(app.switches["Only when behind"].value as? String, "0", "a lapsed holder's switch turned on")

        tapWhenReady(scheduleRow(in: app))
        let saturday = app.buttons["Saturday"]
        XCTAssertTrue(saturday.waitForExistence(timeout: 5), "the row opened no sheet")
        XCTAssertFalse(saturday.isSelected, "the lapse lost the quiet day")
        XCTAssertEqual(saturday.value as? String, "Premium", "the locked day is not spoken as locked")
        XCTAssertEqual(app.buttons.matching(identifier: "Remind me every day").count, 1)
        tapWhenReady(app.buttons["Remind me every day"])
        XCTAssertTrue(app.buttons["Remind me every day"].waitForNonExistence(timeout: 3),
                      "the way back stayed after it was taken")
        XCTAssertTrue(app.buttons["Saturday"].isSelected, "Saturday did not get its reminders back")
        app.buttons["Done"].tap()

        let everyDay = scheduleRow(in: app).value as? String ?? ""
        XCTAssertFalse(everyDay.contains("Not on"), "a quiet day stayed: \(everyDay)")
        XCTAssertTrue(everyDay.contains("every 2 hours"), "the interval moved: \(everyDay)")
        // 9 AM and 9 PM, in either clock the device writes; the seed's 5 and 23 carry no "9:00", and keep it.
        XCTAssertFalse(everyDay.contains("9:00"), "the hours went back to the standard ones: \(everyDay)")
    }

    /// The row takes a tap, not only its switch (#229, #232). On iOS 27.0 a switch drops a quick tap its app
    /// reads late, so a clear `Button` laid over each of Settings' three switch rows takes their taps, and a tap
    /// on the title reaches the binding only through it. That is the part of the fix a test sees without loading
    /// the Mac, and this is the one row whose tap changes something here with no system prompt: *Smart reminders*
    /// asks for notifications (rule `85-testing`), and the fresh start's Health never grants.
    @MainActor
    func testATapOnTheTitleTurnsTheSwitch() throws {
        let app = launchHoldingPremium()
        let behind = behindSwitch(in: app)
        XCTAssertEqual(behind.value as? String, "0", "the fresh start's switch is on")

        // A quarter of the way across the window, on the title: the switch sits at the row's trailing edge.
        let window = app.windows.firstMatch
        let title = window.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: window.frame.width * 0.25, dy: behind.frame.midY))
        title.tap()
        XCTAssertTrue(reads("1", app.switches["Only when behind"]), "a tap on the title did not turn the switch on")
        title.tap()
        XCTAssertTrue(reads("0", app.switches["Only when behind"]), "a tap on the title did not turn the switch off")
    }

    /// Whether `element`'s value reads `value` within three seconds, so a slow redraw is not taken for a lost tap.
    @MainActor
    private func reads(_ value: String, _ element: XCUIElement) -> Bool {
        let settled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", value), object: element)
        return XCTWaiter().wait(for: [settled], timeout: 3) == .completed
    }

    /// The pace line is Premium's (D4): drawn for a holder, absent for a lapsed one on the same settings.
    /// Only inside the seed's window: before 05:00 nothing is due and from 23:00 every share is, and either
    /// way the line is absent by design (W1) — an absence then would prove nothing.
    @MainActor
    func testThePaceLineIsPremiums() throws {
        let hour = Calendar.current.component(.hour, from: Date())
        try XCTSkipUnless((5..<23).contains(hour),
                          "the seed's pace runs from 05:00 to 23:00, and it is \(hour):00")

        let holder = launch(["-WaterBuddyCoachingSeed", "YES", "-WaterBuddyPremiumHeld", "YES"], toSettings: false)
        XCTAssertTrue(paceLine(in: holder).firstMatch.waitForExistence(timeout: 5), "a holder has no pace line")
        XCTAssertEqual(paceLine(in: holder).count, 1, "the pace line is not one element")
        holder.terminate()

        let lapsed = launch(["-WaterBuddyCoachingSeed", "YES", "-WaterBuddyPremium", "YES"], toSettings: false)
        XCTAssertTrue(lapsed.buttons["Settings"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(paceLine(in: lapsed).firstMatch.waitForExistence(timeout: 3), "a lapsed holder has a pace line")
    }
}
