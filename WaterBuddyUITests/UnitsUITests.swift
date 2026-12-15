//
//  UnitsUITests.swift
//  WaterBuddyUITests
//

import XCTest

/// Settings' *Units*, and Home, History and the serving sheet in fluid ounces (spec
/// `2026-12-15-release-1-7-design.md` §3), on DEBUG's fresh start launched in a unit through `-WaterBuddyUnit`, so
/// a unit chosen here never outlives its test (rule `85-testing`). One launch per test: a fresh start clears its own
/// suite and store. Worked by hand: the Glass's 250 ml shows 8 fl oz and pours 237 ml, whole; 250 ml itself is not
/// whole in fluid ounces and reads *about 8*.
final class UnitsUITests: XCTestCase {

    override func setUp() { continueAfterFailure = false }

    @MainActor
    private func launch(in unit: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-WaterBuddyFreshStart", "YES", "-WaterBuddyUnit", unit]
        app.launch()
        completeWelcomeIfShown(app)
        return app
    }

    /// Brings a control on Settings clear of the tab bar (``scrollClearOfTheBar(_:in:)``), and taps it.
    @MainActor
    private func tap(_ control: XCUIElement, in app: XCUIApplication) {
        XCTAssertTrue(control.waitForExistence(timeout: 5), "\(control) is not on Settings")
        scrollClearOfTheBar(control, in: app)
        control.tap()
    }

    /// *Units* is two buttons, each named for the unit it draws, the unit shown selected. A tap switches the app in
    /// place, and Home's Glass follows.
    @MainActor
    func testSettingsSwitchesTheUnitInPlace() {
        let app = launch(in: "ml")
        XCTAssertTrue(app.buttons["Glass, add 250 millilitres"].waitForExistence(timeout: 5), "Home is not in millilitres")

        app.buttons["Settings"].firstMatch.tap()
        let ounces = app.buttons["Fluid ounces"]
        XCTAssertTrue(ounces.waitForExistence(timeout: 5), "Settings has no Units")
        XCTAssertEqual(app.buttons.matching(identifier: "Millilitres").count, 1, "Millilitres is not one button")
        XCTAssertEqual(app.buttons.matching(identifier: "Fluid ounces").count, 1, "Fluid ounces is not one button")
        XCTAssertTrue(app.buttons["Millilitres"].isSelected, "the unit shown is not the selected one")

        tap(ounces, in: app)
        XCTAssertTrue(app.buttons["Fluid ounces"].isSelected, "Fluid ounces did not become the unit")
        XCTAssertFalse(app.buttons["Millilitres"].isSelected, "both units are selected")

        app.buttons["Home"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Glass, add 8 fluid ounces"].waitForExistence(timeout: 5), "Home's Glass did not follow the unit")
    }

    /// In fluid ounces the Glass pours what it shows: History speaks the serving as 8 fluid ounces, whole, and its
    /// sheet edits it in fluid ounces.
    @MainActor
    func testHomeHistoryAndTheSheetInFluidOunces() {
        let app = launch(in: "floz")
        let glass = app.buttons["Glass, add 8 fluid ounces"]
        XCTAssertTrue(glass.waitForExistence(timeout: 5), "Home is not in fluid ounces")
        glass.tap()

        app.buttons["History"].firstMatch.tap()
        let row = app.buttons["8 fluid ounces"]
        XCTAssertTrue(row.waitForExistence(timeout: 5), "History does not speak the Glass as 8 fluid ounces")
        row.tap()

        let amount = app.sliders["Serving amount"]
        XCTAssertTrue(amount.waitForExistence(timeout: 5), "the serving's sheet did not open")
        XCTAssertEqual(amount.value as? String, "8 fluid ounces", "the sheet does not edit the serving in fluid ounces")
    }

    /// A serving poured in millilitres before the switch is not whole in fluid ounces, and reads *about* (spec §3.3.4).
    @MainActor
    func testAServingFromBeforeTheSwitchReadsAbout() {
        let app = launch(in: "ml")
        let glass = app.buttons["Glass, add 250 millilitres"]
        XCTAssertTrue(glass.waitForExistence(timeout: 5), "Home is not in millilitres")
        glass.tap()

        app.buttons["Settings"].firstMatch.tap()
        tap(app.buttons["Fluid ounces"], in: app)

        app.buttons["History"].firstMatch.tap()
        XCTAssertTrue(app.buttons["about 8 fluid ounces"].waitForExistence(timeout: 5),
                      "a serving of 250 ml does not read about 8 fluid ounces")
    }
}
