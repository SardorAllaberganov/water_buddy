//
//  PremiumUITests.swift
//  WaterBuddyUITests
//
//  Created by Sardor Allaberganov on 21/10/26.
//

import XCTest

/// Premium's card and sheet (spec `2026-10-21-premium-foundation-design.md` §6). The only class that
/// launches with `-WaterBuddyPremium` (rule `85-testing`). It asserts nothing that needs a product to
/// load: a gate run has no StoreKit configuration, so the plans read as unavailable.
final class PremiumUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// One element by its label, whether SwiftUI exposes it as a button or a link.
    private func count(_ label: String, in app: XCUIApplication) -> Int {
        app.buttons.matching(identifier: label).count + app.links.matching(identifier: label).count
    }

    /// Set B's locked parts (spec `2026-10-30-coaching-design.md` D4): each one element, each opening the paywall;
    /// turning *Only when behind* on leaves it off. Since 1.6 the schedule itself is free and its quiet days are
    /// the locked part, opening the paywall over the sheet (spec `2026-12-14-after-the-competitor-report-design.md`
    /// §5.1). A locked tap writes nothing, so this run, on the device's own data, changes none of it.
    @MainActor
    func testAFreeUsersCoachingRowsAreLockedAndOpenThePaywall() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyPremium", "YES"]
        app.launch()
        completeWelcomeIfShown(app)
        app.buttons["Settings"].tap()

        let row = app.buttons["Schedule"]
        XCTAssertTrue(row.waitForExistence(timeout: 10), "no Schedule row")
        for _ in 0..<5 where !row.isHittable { app.swipeUp() }
        XCTAssertEqual(app.buttons.matching(identifier: "Schedule").count, 1)
        XCTAssertFalse((row.value as? String ?? "").contains("Premium"), "the free row is spoken as locked")
        tapWhenReady(row)
        let sunday = app.buttons["Sunday"]
        XCTAssertTrue(sunday.waitForExistence(timeout: 5), "Schedule opened no sheet")
        XCTAssertEqual(sunday.value as? String, "Premium", "the locked day is not spoken as locked")
        let kept = sunday.isSelected
        tapWhenReady(sunday)
        XCTAssertTrue(app.staticTexts["Make WaterBuddy yours, and drink with a plan."].waitForExistence(timeout: 5),
                      "a quiet day did not open the paywall")
        app.buttons["Not now"].tap()
        XCTAssertEqual(app.buttons["Sunday"].isSelected, kept, "a locked tap changed the day")
        app.buttons["Done"].tap()

        let behind = app.switches["Only when behind"]
        XCTAssertTrue(behind.waitForExistence(timeout: 5))
        XCTAssertEqual(app.switches.matching(identifier: "Only when behind").count, 1)
        tapWhenReady(behind)
        XCTAssertTrue(app.staticTexts["Make WaterBuddy yours, and drink with a plan."].waitForExistence(timeout: 5),
                      "the switch did not open the paywall")
        app.buttons["Not now"].tap()
        XCTAssertEqual(app.switches["Only when behind"].value as? String, "0", "a free user's switch turned on")
    }

    /// A run not offering the paywall draws nothing of Premium's, but since 1.6 the schedule is free: its row and its
    /// hours, with no quiet days and no *Only when behind* (spec `2026-12-14-after-the-competitor-report-design.md`
    /// §5.1).
    @MainActor
    func testAnOrdinaryRunHasNoCoachingRows() throws {
        let app = XCUIApplication()
        app.launch()
        completeWelcomeIfShown(app)
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        let row = app.buttons["Schedule"]
        XCTAssertTrue(row.waitForExistence(timeout: 5), "the free schedule has no row")
        XCTAssertFalse(app.switches["Only when behind"].exists, "a run not offering the paywall drew a locked row")
        for _ in 0..<5 where !row.isHittable { app.swipeUp() }
        tapWhenReady(row)
        XCTAssertTrue(app.buttons["Every hour"].waitForExistence(timeout: 5), "Schedule opened no sheet")
        XCTAssertFalse(app.buttons["Sunday"].exists, "the quiet days were drawn with no Premium on offer")
        app.buttons["Done"].tap()
    }

    /// The export card for a free user (spec `2026-11-01-export-design.md` D10): one element, locked, opening the
    /// paywall, which lists it. XCUITest lists the row's two texts on their own and the card's beneath the sheet, so
    /// the count is of the label that joins them, and of what the sheet adds (rule `65-accessibility`).
    @MainActor
    func testAFreeUsersExportIsLockedAndTheOfferListsIt() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyPremium", "YES"]
        app.launch()
        completeWelcomeIfShown(app)
        app.buttons["Settings"].tap()

        let card = app.buttons["Export your servings"]
        XCTAssertTrue(card.waitForExistence(timeout: 10), "no export card")
        scrollClearOfTheBar(card, in: app)
        XCTAssertEqual(app.buttons.matching(identifier: "Export your servings").count, 1)
        XCTAssertEqual(card.value as? String, "Premium", "the lock is not spoken")
        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", "Export your servings, Every serving as a CSV file, yours to keep"))
        XCTAssertEqual(row.count, 0, "the row is already on screen")
        tapWhenReady(card)
        XCTAssertTrue(app.staticTexts["Make WaterBuddy yours, and drink with a plan."].waitForExistence(timeout: 5),
                      "the card did not open the paywall")
        XCTAssertEqual(row.count, 1, "the paywall does not list export once")
    }

    @MainActor
    func testAnOrdinaryRunHasNoExportCard() throws {
        let app = XCUIApplication()
        app.launch()
        completeWelcomeIfShown(app)
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Export your servings"].waitForExistence(timeout: 3),
                       "a run not offering the paywall drew a locked row")
    }

    @MainActor
    func testAnOrdinaryRunHasNoPremiumCard() throws {
        let app = XCUIApplication()
        app.launch()
        completeWelcomeIfShown(app)

        app.buttons["Settings"].tap()
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        // The card waits for the first StoreKit read; give it the time it would take to come.
        XCTAssertFalse(app.buttons["See Premium"].waitForExistence(timeout: 3),
                       "the card showed in a run not launched to offer it")
    }

    @MainActor
    func testTheCardLeadsSettingsAndOpensThePaywall() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyPremium", "YES"]
        app.launch()
        completeWelcomeIfShown(app)

        app.buttons["Settings"].tap()
        let see = app.buttons["See Premium"]
        XCTAssertTrue(see.waitForExistence(timeout: 10), "no Premium card")
        XCTAssertEqual(app.buttons.matching(identifier: "See Premium").count, 1)
        let goal = app.sliders["Daily water goal"]
        XCTAssertTrue(goal.waitForExistence(timeout: 5))
        XCTAssertLessThan(see.frame.minY, goal.frame.minY, "the Premium card is not first")
        // What Settings already carries under these labels — its own *Privacy Policy* link — read
        // before the sheet opens: XCUITest lists the screen beneath a sheet with the sheet, so the
        // paywall's footer is counted as what the sheet adds (spec
        // `2026-10-24-privacy-policy-design.md` §4.5; the owner's ruling, 2026-10-24). Settings' own
        // link is pinned to one by `testSettingsLinksThePrivacyPolicyForEveryone`.
        let footer = ["Restore Purchases", "Terms of Use", "Privacy Policy", "Not now"]
        let onSettings = Dictionary(uniqueKeysWithValues: footer.map { ($0, count($0, in: app)) })
        tapWhenReady(see)

        XCTAssertTrue(app.staticTexts["Make WaterBuddy yours, and drink with a plan."].waitForExistence(timeout: 5),
                      "no paywall")
        XCTAssertTrue(app.staticTexts["Logging water is free, always."].exists)
        // Each row is one element carrying its title and its line. Counted by the whole row's label:
        // XCUITest also lists the row's own title beneath it, which VoiceOver does not stop on
        // (`tasks/lessons.md`, 2026-10-17; the owner's ruling, 2026-10-22).
        for title in ["Month view and full history", "Your patterns", "Personal insights", "A monthly recap",
                      "Quiet days", "A pace line", "Reminders only when behind"] {
            let row = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", title + ", "))
            XCTAssertEqual(row.count, 1, "\(title) is not one element")
        }
        for label in footer {
            XCTAssertEqual(count(label, in: app) - (onSettings[label] ?? 0), 1, "\(label) is not one element")
        }

        app.buttons["Not now"].tap()
        XCTAssertTrue(see.waitForExistence(timeout: 5), "Not now did not close the paywall")
    }

    /// Step 2 (spec `2026-10-22-month-view-design.md` §6, plan M1): an ordinary run's History has no
    /// *Week · Month* switch.
    @MainActor
    func testAnOrdinaryRunsHistoryHasNoMonthSwitch() throws {
        let app = XCUIApplication()
        app.launch()
        completeWelcomeIfShown(app)

        app.buttons["History"].tap()
        XCTAssertTrue(app.buttons["Add a serving"].waitForExistence(timeout: 5))
        // The switch waits for the first StoreKit read; give it the time it would take to come.
        XCTAssertFalse(app.buttons["Month"].waitForExistence(timeout: 3),
                       "the switch showed in a run not launched to offer it")
    }

    /// A free user's Month is the locked month: *See Premium* opens the paywall and *Back to this week*
    /// returns to the week. A holder's month has no UI test (spec §6): holding Premium here would take
    /// a StoreKit testing purchase.
    @MainActor
    func testAFreeUsersMonthIsLockedAndOpensThePaywall() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyPremium", "YES"]
        app.launch()
        completeWelcomeIfShown(app)

        app.buttons["History"].tap()
        let week = app.buttons["Week"]
        let month = app.buttons["Month"]
        XCTAssertTrue(month.waitForExistence(timeout: 10), "no Week · Month switch")
        XCTAssertEqual(app.buttons.matching(identifier: "Week").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Month").count, 1)
        XCTAssertEqual(month.value as? String, "Premium")
        XCTAssertTrue(week.isSelected)
        tapWhenReady(month)

        let locked = app.staticTexts["Your whole month at a glance"]
        XCTAssertTrue(locked.waitForExistence(timeout: 5), "no locked month")
        XCTAssertTrue(month.isSelected)
        XCTAssertEqual(count("See Premium", in: app), 1, "See Premium is not one element")
        XCTAssertEqual(count("Back to this week", in: app), 1, "Back to this week is not one element")
        tapWhenReady(app.buttons["See Premium"])

        let paywall = app.staticTexts["Make WaterBuddy yours, and drink with a plan."]
        XCTAssertTrue(paywall.waitForExistence(timeout: 5), "See Premium opened no paywall")
        app.buttons["Not now"].tap()
        XCTAssertTrue(paywall.waitForNonExistence(timeout: 5), "Not now did not close the paywall")

        tapWhenReady(app.buttons["Back to this week"])
        XCTAssertTrue(locked.waitForNonExistence(timeout: 5), "Back to this week left the locked month up")
        XCTAssertTrue(week.isSelected)
    }

    /// Step 4 (spec `2026-10-23-insights-design.md` §3.4, §3.11): the switch's third segment, and a free
    /// user's Insights locked as Month is — *See Premium* opens the paywall, *Back to this week* returns.
    /// A holder's Insights has no UI test, for the month's reason.
    @MainActor
    func testAFreeUsersInsightsAreLockedAndOpenThePaywall() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyPremium", "YES"]
        app.launch()
        completeWelcomeIfShown(app)

        // The first match: run first in the class, straight after the welcome closed, the tap found two
        // *History* buttons for a moment, and passed alone (the gate of 2026-10-24). The tab bar is not
        // what this test is for.
        app.buttons["History"].firstMatch.tap()
        let week = app.buttons["Week"]
        let insights = app.buttons["Insights"]
        XCTAssertTrue(insights.waitForExistence(timeout: 10), "no Insights segment")
        XCTAssertEqual(app.buttons.matching(identifier: "Insights").count, 1)
        XCTAssertEqual(insights.value as? String, "Premium")
        tapWhenReady(insights)

        let locked = app.staticTexts["A few lines each week on how you drank"]
        XCTAssertTrue(locked.waitForExistence(timeout: 5), "no locked Insights")
        XCTAssertTrue(insights.isSelected)
        XCTAssertEqual(count("See Premium", in: app), 1, "See Premium is not one element")
        tapWhenReady(app.buttons["See Premium"])

        let paywall = app.staticTexts["Make WaterBuddy yours, and drink with a plan."]
        XCTAssertTrue(paywall.waitForExistence(timeout: 5), "See Premium opened no paywall")
        app.buttons["Not now"].tap()
        XCTAssertTrue(paywall.waitForNonExistence(timeout: 5), "Not now did not close the paywall")

        tapWhenReady(app.buttons["Back to this week"])
        XCTAssertTrue(locked.waitForNonExistence(timeout: 5), "Back to this week left the locked Insights up")
        XCTAssertTrue(week.isSelected)
    }
}
