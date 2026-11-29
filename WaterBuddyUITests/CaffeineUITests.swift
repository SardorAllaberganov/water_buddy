//
//  CaffeineUITests.swift
//  WaterBuddyUITests
//
//  Created by Sardor Allaberganov on 28/11/26.
//

import XCTest

/// Caffeine (spec `2026-11-28-caffeine-design.md`): Settings' card and its sheet, and Home's line, on the DEBUG fresh
/// start, cleared at every launch, so nothing set or poured here outlives its test (rule `85-testing`). A holder runs
/// with `-WaterBuddyPremiumHeld`'s lifetime purchase from no store; a free user with `-WaterBuddyPremium` alone, which
/// offers the paywall. The cut-off's delivery is proved by hand, set to the coming hour.
final class CaffeineUITests: XCTestCase {

    private static let card = "Caffeine"
    private static let offer = "See how you really drink, and what would help."

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// A fresh start past the welcome, on Home. The welcome's *Not now* leaves *Smart reminders* off. `seeded` opens with
    /// `-WaterBuddyCaffeineSeed`'s settings: 300 mg a day, coffee at 60, and the cut-off at 14:00.
    @MainActor
    private func launch(holding: Bool, seeded: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyFreshStart", "YES", "-WaterBuddyPremium", "YES"]
        if holding { app.launchArguments += ["-WaterBuddyPremiumHeld", "YES"] }
        if seeded { app.launchArguments += ["-WaterBuddyCaffeineSeed", "YES"] }
        app.launch()
        completeWelcomeIfShown(app)
        return app
    }

    @MainActor
    private func openTab(_ name: String, in app: XCUIApplication) {
        // Straight after the welcome a tab's button can be listed twice; the first match is the bar's.
        let tab = app.buttons[name].firstMatch
        XCTAssertTrue(tab.waitForExistence(timeout: 5))
        tapWhenReady(tab)
    }

    /// The card, scrolled clear of the floating bar (``scrollClearOfTheBar(_:in:)``).
    @MainActor
    private func card(in app: XCUIApplication) -> XCUIElement {
        let card = app.buttons[Self.card]
        XCTAssertTrue(card.waitForExistence(timeout: 10), "no caffeine card")
        scrollClearOfTheBar(card, in: app)
        return card
    }

    /// One button, its value the limit; the sheet opens on it, says why the cut-off waits for *Smart reminders*, and
    /// *Done* closes it.
    @MainActor
    func testAHoldersCardOpensTheSheet() throws {
        let app = launch(holding: true)
        openTab("Settings", in: app)
        let row = card(in: app)
        XCTAssertEqual(app.buttons.matching(identifier: Self.card).count, 1, "the card is not one element")
        XCTAssertEqual(row.value as? String, "400 milligrams a day")

        tapWhenReady(row)
        XCTAssertTrue(app.steppers["Daily limit"].waitForExistence(timeout: 5), "the sheet did not open")
        XCTAssertTrue(app.steppers["Coffee"].exists)
        XCTAssertTrue(app.steppers["Tea"].exists)
        let cutoff = app.switches["Cut-off reminder"]
        XCTAssertTrue(cutoff.exists)
        // Why it is dimmed is the switch's hint, which XCUITest cannot read; the line drawn under it says it too and is
        // hidden from VoiceOver, as the schedule sheet's dimmed day's is (rule `65-accessibility`). The walk sees it drawn.
        XCTAssertFalse(cutoff.isEnabled, "the cut-off needs Smart reminders, which the welcome left off")

        app.steppers["Daily limit"].buttons["Increment"].tap()
        XCTAssertEqual(app.steppers["Daily limit"].value as? String, "450 milligrams")

        tapWhenReady(app.buttons["Done"])
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertEqual(row.value as? String, "450 milligrams a day", "the change was not saved as it was made")
    }

    /// A coffee poured on Home draws the day's caffeine under the status, one element spoken in milligrams.
    @MainActor
    func testACoffeeOnHomeDrawsTheCaffeineLine() throws {
        let app = launch(holding: true)
        let caffeine = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", Self.card))
        XCTAssertEqual(caffeine.count, 0, "a day with no caffeine draws no line")

        tapWhenReady(app.buttons["Coffee"].firstMatch)
        let glass = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Glass,")).firstMatch
        XCTAssertTrue(glass.waitForExistence(timeout: 5), "no Glass on Home")
        tapWhenReady(glass)

        let line = caffeine.firstMatch
        XCTAssertTrue(line.waitForExistence(timeout: 5), "no caffeine line after a coffee")
        XCTAssertEqual(line.value as? String, "100 of 400 milligrams")
        XCTAssertEqual(caffeine.count, 1)
    }

    /// A free user's card is locked, says so, and opens the paywall, which lists caffeine.
    @MainActor
    func testAFreeUsersCardIsLockedAndOpensThePaywall() throws {
        let app = launch(holding: false)
        openTab("Settings", in: app)
        let row = card(in: app)
        XCTAssertEqual(row.value as? String, "400 milligrams a day, Premium", "the lock is not spoken")

        tapWhenReady(row)
        XCTAssertTrue(app.staticTexts[Self.offer].waitForExistence(timeout: 5), "the card did not open the paywall")
        let listed = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", "Caffeine, Counted from coffee and tea, with a limit and a cut-off"))
        XCTAssertEqual(listed.count, 1, "the paywall does not list caffeine once")
    }

    /// R5: a lapsed holder keeps what they set, locked, and can still turn the cut-off off — the one change a locked
    /// card offers, as set B's *Use the standard schedule* is.
    @MainActor
    func testALapsedHolderKeepsTheirSettingsAndCanTurnTheCutoffOff() throws {
        let app = launch(holding: false, seeded: true)
        openTab("Settings", in: app)
        let row = card(in: app)
        let value = try XCTUnwrap(row.value as? String)
        XCTAssertTrue(value.hasPrefix("300 milligrams a day, cut-off "), "the seed's settings are not drawn: \(value)")
        XCTAssertTrue(value.hasSuffix(", Premium"), "the lock is not spoken: \(value)")

        let turnOff = app.buttons["Turn off the cut-off"]
        XCTAssertTrue(turnOff.waitForExistence(timeout: 5), "a lapsed holder cannot stop the cut-off")
        tapWhenReady(turnOff)

        XCTAssertFalse(turnOff.waitForExistence(timeout: 2), "the button outlived the cut-off")
        XCTAssertEqual(row.value as? String, "300 milligrams a day, Premium", "the limit should stay as it was set")
    }
}
