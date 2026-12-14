//
//  WelcomeUITests.swift
//  WaterBuddyUITests
//
//  Created by Sardor Allaberganov on 14/10/26.
//

import XCTest

/// Taps a button of the welcome's bar once its step has arrived.
///
/// The bar's buttons are disabled while a step turns (`WelcomeView`'s `turning`), so a tap made the
/// moment after another lands on nothing — which is the point for a person's double tap, and a
/// trap for a test that taps as fast as it can. XCUITest's own wait for the app to idle does not
/// cover the slide.
@MainActor
func tapWhenReady(_ element: XCUIElement, timeout: TimeInterval = 5) {
    let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == true AND enabled == true"), object: element)
    XCTAssertEqual(XCTWaiter().wait(for: [ready], timeout: timeout), .completed, "\(element) never became ready to tap")
    element.tap()
}

/// Walks the welcome to Home if it is showing, choosing *Not now*.
///
/// Every UI test but the welcome's own runs against the device as it is. A gate simulator finished
/// its welcome long ago, so this does nothing there; a fresh one is walked with the welcome's
/// defaults and asks for nothing, so no permission prompt appears in a run (rule `85-testing`). It
/// replaced eleven copies of a *Get Started* tap, one per test, when the welcome grew from one
/// screen to four.
@MainActor
func completeWelcomeIfShown(_ app: XCUIApplication) {
    let getStarted = app.buttons["Get Started"]
    guard getStarted.waitForExistence(timeout: 5) else { return }
    getStarted.tap()

    for _ in 0..<2 {
        let next = app.buttons["Continue"]
        XCTAssertTrue(next.waitForExistence(timeout: 5), "the welcome's Continue did not appear")
        tapWhenReady(next)
    }

    let notNow = app.buttons["Not now"]
    XCTAssertTrue(notNow.waitForExistence(timeout: 5), "the welcome's last step did not appear")
    tapWhenReady(notNow)
}

/// The share of an element's own picture that is near white. What tells a control that is
/// drawn from one that is only present: the Glass's disc is a white surface, and a disc that
/// has not been drawn is a patch of the aurora with no white in it at all.
@MainActor
func whiteShare(of element: XCUIElement) -> Double {
    guard let image = element.screenshot().image.cgImage else { return 0 }
    let width = image.width
    let height = image.height
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    guard let context = CGContext(
        data: &pixels,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return 0 }
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

    var white = 0
    for index in stride(from: 0, to: pixels.count, by: 4)
    where pixels[index] > 215 && pixels[index + 1] > 215 && pixels[index + 2] > 215 {
        white += 1
    }
    return Double(white) / Double(max(width * height, 1))
}

/// Waits until a control is drawn and has stopped moving, so a tap made next can reach it.
///
/// The tree is no evidence of either. A control in a pane that is still opening is present, placed
/// where it will come to rest and reported hittable — but a pane on Apple's glass answers a touch
/// only inside its own shape (`LiquidGlassModifier`'s `.contentShape(shape)`), and while the pane
/// grows, a tap at the control's resting place reaches nothing. Under load the opening runs late
/// and a test's next tap lands inside it: the touch reached the app with no SwiftUI gesture on it
/// (#140). So this looks at the picture: white in it, and the white and the frame the same on two
/// reads in a row, which they are not while the pane's edge crosses the control.
@MainActor
func waitUntilDrawn(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
    let deadline = Date().addingTimeInterval(timeout)
    var last: (share: Double, frame: CGRect)?
    while Date() < deadline {
        let share = whiteShare(of: element)
        let frame = element.frame
        // A tolerance, not equality: the label's soft edge sits over the moving aurora.
        if share > 0, let last, frame == last.frame, abs(share - last.share) <= last.share * 0.05 {
            return true
        }
        last = (share, frame)
        Thread.sleep(forTimeInterval: 0.1)
    }
    return false
}

/// Scrolls a control up until it is hittable and clear of the floating tab bar, so the tap made next reaches the
/// control (`docs/AI_CONTEXT.md` #209). The bar floats over the page's foot. XCUITest reads a control under it as
/// hittable and taps the part of it the tree shows uncovered; the touch goes to the bar, and nothing changes.
///
/// **Either bar.** From iOS 26 the bar is Apple's, which XCUITest lists as a tab bar with its whole frame: on
/// iOS 27.0 a switch at y 781–809, under a bar from y 791, was tapped at (328.5, 795.3) in the bar's corner
/// (2026-11-01). Below iOS 26 it is the app's own, and XCUITest lists its three buttons but not the glass around
/// them: on iOS 18.6 *Only when behind*, at y 760–791 under buttons from y 764, was tapped at (74.7, 763.0), inside
/// the glass, and stayed on, in both of two runs (2026-11-26). The copies this replaced knew Apple's bar alone, or
/// no bar. The store capture keeps its own: it runs on iOS 27 alone, and how far it scrolls frames its pictures.
///
/// **A drag, not a swipe.** The page moves by the drag's own length, three tenths of the screen, from the margin
/// where no control stands, held still before it lifts so nothing flings on. A swipe flings: on 18.6 one carried
/// *Only when behind* from under the bar to the top of the screen, and the control above it under the status bar,
/// where its tap reached nothing (2026-11-26). A drag leaves the control in the screen's lower part, with what
/// stands above it still in view.
@MainActor
func scrollClearOfTheBar(_ element: XCUIElement, in app: XCUIApplication) {
    for _ in 0..<8 where !element.isHittable || element.frame.maxY > barTop(in: app) {
        let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.04, dy: 0.7))
        let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.04, dy: 0.4))
        from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.3)
    }
}

/// The top of the bar drawn over the page: Apple's, as XCUITest lists it, or the app's own, six points above its
/// *Home* button — `GlassTabBar`'s `.padding(6)`, how far its glass reaches past its buttons, so the two change
/// together. With no bar there is nothing to clear.
@MainActor
private func barTop(in app: XCUIApplication) -> CGFloat {
    let apples = app.tabBars.firstMatch
    if apples.exists { return apples.frame.minY }
    let home = app.buttons["Home"].firstMatch
    return home.exists ? home.frame.minY - 6 : .infinity
}

/// A volume as the welcome speaks it: *2,000 millilitres* — grouped by the device's own region, as
/// the app groups it on *Follow device*, the language a fresh start has (spec 2026-10-16 §6.3). The
/// gate devices are in `en_UZ`, which groups with a space: a figure written with a comma here would
/// be a test of one region, not of the app.
private func spoken(_ millilitres: Int) -> String {
    "\(millilitres.formatted(.number)) millilitres"
}

/// Drags a slider to its top end. XCUITest's drag can stop a step or more short of the end on a slider with many
/// steps — the vessels' menu has thirty-nine since set C (D12), and one drag read 1,800 for 2,000 — so it drags
/// again while the slider reads short, three times at most. The assertion after it still demands the top exactly.
@MainActor
private func dragToTop(_ slider: XCUIElement, reading top: String) {
    for _ in 0..<3 where slider.value as? String != top {
        slider.adjust(toNormalizedSliderPosition: 1)
    }
}

/// The welcome, from outside the process (spec 2026-10-14 §10).
///
/// **The only class that launches with the fresh start.** A DEBUG build given
/// `-WaterBuddyFreshStart` runs on a throwaway suite, cleared as it launches, and an in-memory store
/// (`WaterBuddyApp.freshStartManager(arguments:)`). Every test here sees a new install, and none of
/// them touches the device's own state. Nothing here taps *Turn on reminders*: on a simulator its
/// answer is whatever the device last gave, so the prompt is a device check.
final class WelcomeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// A new install, on the welcome's first step.
    ///
    /// The flag is followed by a value: a `-key` argument takes the next one as its value, and
    /// alone it would swallow whatever argument came after it (decision P7).
    @MainActor
    private func launchedFresh(_ more: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-WaterBuddyFreshStart", "YES"] + more
        app.launch()
        XCTAssertTrue(
            app.buttons["Get Started"].waitForExistence(timeout: 10),
            "the fresh start did not open on the welcome"
        )
        return app
    }

    @MainActor
    private func step(_ number: Int, of app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["Step \(number) of 4"]
    }

    /// Forward and back through every step, and *Not now* opens the app on Home.
    @MainActor
    func testTheWelcomeWalksForwardAndBack() throws {
        let app = launchedFresh()
        XCTAssertTrue(step(1, of: app).exists, "the dots do not say which step this is")

        tapWhenReady(app.buttons["Get Started"])
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5), "Get Started did not bring the goal step")
        XCTAssertTrue(step(2, of: app).exists)

        tapWhenReady(app.buttons["Back"])
        XCTAssertTrue(app.buttons["Get Started"].waitForExistence(timeout: 5), "Back did not return to the first step")
        XCTAssertFalse(app.buttons["Back"].exists, "the first step offers Back")

        tapWhenReady(app.buttons["Get Started"])
        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.sliders["Bottle"].waitForExistence(timeout: 5), "Continue did not bring the vessels step")
        XCTAssertTrue(step(3, of: app).exists)

        tapWhenReady(app.buttons["Back"])
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5), "Back did not return to the goal step")

        tapWhenReady(app.buttons["Continue"])
        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.buttons["Turn on reminders"].waitForExistence(timeout: 5), "the last step did not appear")
        XCTAssertTrue(app.buttons["Not now"].exists)
        XCTAssertTrue(step(4, of: app).exists)

        tapWhenReady(app.buttons["Not now"])
        XCTAssertTrue(app.otherElements["Today's hydration"].waitForExistence(timeout: 5), "Not now did not open the app on Home")
        XCTAssertFalse(app.buttons["Get Started"].exists, "the welcome is still in the tree")
    }

    /// Each control is one element, by the label VoiceOver speaks, on every step — and a step that is
    /// not shown is not in the tree (rule `65-accessibility`, *Proving it*).
    @MainActor
    func testEveryWelcomeControlIsOneElement() throws {
        let app = launchedFresh()
        XCTAssertEqual(app.buttons.matching(identifier: "Get Started").count, 1)
        XCTAssertEqual(app.sliders.count, 0, "a step that is not shown is in the tree")

        tapWhenReady(app.buttons["Get Started"])
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.sliders.matching(identifier: "Daily water goal").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Continue").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Back").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Work it out for me").count, 1)
        app.buttons["Work it out for me"].tap()
        for name in ["Light, Mostly sitting", "Moderate, Exercise some days", "Active, Exercise most days", "kg", "lb",
                     "Hot weather or heavy sweating"] {
            XCTAssertEqual(app.buttons.matching(identifier: name).count, 1, "\(name) is not one button")
        }
        XCTAssertEqual(app.pickerWheels.count, 1, "the weight wheel is not one element")

        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.sliders["Bottle"].waitForExistence(timeout: 5))
        for name in ["Cup", "Glass", "Bottle"] {
            XCTAssertEqual(app.sliders.matching(identifier: name).count, 1, "\(name) is not one slider")
        }
        XCTAssertEqual(app.sliders.matching(identifier: "Daily water goal").count, 0, "the goal step is still in the tree")

        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.buttons["Turn on reminders"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons.matching(identifier: "Turn on reminders").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Not now").count, 1)
        XCTAssertEqual(app.buttons.matching(identifier: "Back").count, 1)
    }

    /// At the largest text size every step can still be walked: the bar's controls answer a tap,
    /// and what a step asks can be scrolled to above the bar (Review Focus 3).
    @MainActor
    func testTheWelcomeIsWalkableAtTheLargestTextSize() throws {
        // The category's real name: an unknown one is ignored without a word (rule `65-accessibility`).
        let app = launchedFresh(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
        XCTAssertTrue(app.buttons["Get Started"].isHittable)
        tapWhenReady(app.buttons["Get Started"])

        XCTAssertTrue(app.buttons["Continue"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Continue"].isHittable, "Continue is out of reach on the goal step")
        XCTAssertTrue(app.buttons["Back"].isHittable)
        tapWhenReady(app.buttons["Continue"])

        let bottle = app.sliders["Bottle"]
        XCTAssertTrue(bottle.waitForExistence(timeout: 5))
        for _ in 0..<4 where !bottle.isHittable { app.swipeUp() }
        XCTAssertTrue(bottle.isHittable, "the last vessel cannot be scrolled out from under the bar")
        tapWhenReady(app.buttons["Continue"])

        XCTAssertTrue(app.buttons["Turn on reminders"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Turn on reminders"].isHittable)
        XCTAssertTrue(app.buttons["Not now"].isHittable, "Not now is out of reach at the largest size")
        tapWhenReady(app.buttons["Not now"])
        XCTAssertTrue(app.otherElements["Today's hydration"].waitForExistence(timeout: 5))
    }

    /// The walk every other test makes lands on Home.
    @MainActor
    func testTheWalkEveryOtherTestMakesLandsOnHome() throws {
        let app = launchedFresh()
        completeWelcomeIfShown(app)
        XCTAssertTrue(app.otherElements["Today's hydration"].waitForExistence(timeout: 5), "the helper did not finish the welcome")
    }

    /// A vessel set in the welcome is the one Home pours.
    @MainActor
    func testAVesselSetInTheWelcomeIsTheOneHomePours() throws {
        let app = launchedFresh()
        tapWhenReady(app.buttons["Get Started"])
        tapWhenReady(app.buttons["Continue"])

        // The top of the vessels' menu: two litres since set C (D12), one before.
        let bottle = app.sliders["Bottle"]
        XCTAssertTrue(bottle.waitForExistence(timeout: 5))
        dragToTop(bottle, reading: spoken(2_000))
        XCTAssertEqual(bottle.value as? String, spoken(2_000))

        tapWhenReady(app.buttons["Continue"])
        tapWhenReady(app.buttons["Not now"])
        XCTAssertTrue(
            app.buttons["Bottle, add \(spoken(2_000))"].waitForExistence(timeout: 5),
            "Home does not pour the bottle the welcome set"
        )
    }

    /// Settings' vessel rows still save as their slider is let go, now that they are
    /// `VesselSliders` (decision P8): a fresh start, so no gate device's own vessels change.
    @MainActor
    func testAVesselEditedInSettingsIsSavedAsBefore() throws {
        let app = launchedFresh()
        completeWelcomeIfShown(app)
        // Home first, for the reason `testAStepsTitleStandsWhereATabsTitleDoes` gives.
        XCTAssertTrue(app.otherElements["Today's hydration"].waitForExistence(timeout: 5))
        app.buttons["Settings"].tap()

        let bottle = app.sliders["Bottle"]
        XCTAssertTrue(bottle.waitForExistence(timeout: 5), "Settings did not appear")
        for _ in 0..<3 where !bottle.isHittable { app.swipeUp() }
        // The top of the vessels' menu: two litres since set C (D12), one before.
        dragToTop(bottle, reading: spoken(2_000))
        XCTAssertEqual(bottle.value as? String, spoken(2_000))

        app.buttons["Home"].tap()
        XCTAssertTrue(
            app.buttons["Bottle, add \(spoken(2_000))"].waitForExistence(timeout: 5),
            "a vessel edited in Settings was not saved"
        )
    }

    /// A step's title stands where a tab's does, read off the tree (`tasks/lessons.md`, 2026-10-11).
    @MainActor
    func testAStepsTitleStandsWhereATabsTitleDoes() throws {
        let app = launchedFresh()
        tapWhenReady(app.buttons["Get Started"])
        tapWhenReady(app.buttons["Continue"])
        let title = app.staticTexts["Quick-add vessels"].firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        // Let the slide end before reading where it stands.
        Thread.sleep(forTimeInterval: 1)
        let welcome = title.frame

        tapWhenReady(app.buttons["Continue"])
        tapWhenReady(app.buttons["Not now"])
        // Home first: while the root cross-fades to the tabs, Apple's bar draws each item twice, and
        // a tap then finds two *Settings*.
        XCTAssertTrue(app.otherElements["Today's hydration"].waitForExistence(timeout: 5))
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 1)
        // The app's own bar draws a caption that also reads *Settings*; the heading is the higher
        // (`GoalSetupUITests.assertTheTitleHoldsItsPlace(in:)`).
        let settings = app.staticTexts.matching(identifier: "Settings").allElementsBoundByIndex
            .map(\.frame)
            .min { $0.minY < $1.minY } ?? .zero

        XCTAssertEqual(welcome.minX, settings.minX, accuracy: 0.5, "a step's title starts elsewhere: \(welcome) against \(settings)")
        XCTAssertEqual(welcome.minY, settings.minY, accuracy: 0.5, "a step's title stands at another height: \(welcome) against \(settings)")
    }

    /// A second tap during a page turn is not a tap on the step arriving: a double tap moves one
    /// step. From Vessels it once landed on the arriving *Not now* and finished the welcome before
    /// Reminders was seen (the final review, 2026-10-14).
    @MainActor
    func testADoubleTapMovesOneStep() throws {
        let app = launchedFresh()
        app.buttons["Get Started"].doubleTap()
        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5), "a double tap on Get Started did not bring the goal step")
        Thread.sleep(forTimeInterval: 1)
        XCTAssertFalse(app.sliders["Bottle"].exists, "a double tap on Get Started skipped the goal step")

        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.sliders["Bottle"].waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 1)
        app.buttons["Continue"].doubleTap()
        Thread.sleep(forTimeInterval: 1)
        XCTAssertFalse(app.otherElements["Today's hydration"].exists, "a double tap on the vessels' Continue finished the welcome")
        XCTAssertTrue(app.buttons["Turn on reminders"].exists, "a double tap on the vessels' Continue left the reminders step")
        XCTAssertTrue(app.buttons["Not now"].exists)
    }

    // MARK: The calculator

    /// On the goal step, the calculator open — and done opening. *Use*, its last control, is drawn
    /// where it will stay before anything in the panel is tapped (`waitUntilDrawn(_:timeout:)`): the
    /// card grows to it, and a tap that came first was lost on *Use* and on *Active* alike (#140).
    /// At the starting 70 kg or 155 lb and *Moderate*, both units suggest 2,500.
    @MainActor
    private func calculatorOpen() -> XCUIApplication {
        let app = launchedFresh()
        tapWhenReady(app.buttons["Get Started"])
        let row = app.buttons["Work it out for me"]
        XCTAssertTrue(row.waitForExistence(timeout: 5), "the goal step has no calculator")
        XCTAssertEqual(app.buttons.matching(identifier: "Work it out for me").count, 1)
        row.tap()
        let use = app.buttons["Use \(spoken(2_500))"]
        XCTAssertTrue(use.waitForExistence(timeout: 5), "the calculator did not suggest 2,500 at its starting weight")
        XCTAssertTrue(waitUntilDrawn(use), "the calculator never finished opening")
        return app
    }

    /// *Use* moves the goal to the suggestion, and then says so instead of offering it again. At
    /// the starting 70 kg or 155 lb and *Moderate*, both units suggest 2,500.
    @MainActor
    func testUseSetsTheGoalItSuggests() throws {
        let app = calculatorOpen()
        let use = app.buttons["Use \(spoken(2_500))"]
        XCTAssertTrue(use.waitForExistence(timeout: 5), "the calculator did not suggest 2,500 at its starting weight")
        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(2_000), "the goal moved before Use was tapped")

        use.tap()

        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(2_500))
        XCTAssertFalse(app.buttons["Use \(spoken(2_500))"].exists, "Use is still offered for the goal it already set")
    }

    /// The activity moves the suggestion, and nothing else (decision W1). Both units' starts agree
    /// at every level: 2,100 light, 2,800 active.
    @MainActor
    func testTheActivityMovesOnlyTheSuggestion() throws {
        let app = calculatorOpen()
        let moderate = app.buttons["Moderate, Exercise some days"]
        XCTAssertTrue(moderate.waitForExistence(timeout: 5))
        XCTAssertTrue(moderate.isSelected, "the calculator does not start at Moderate")

        app.buttons["Active, Exercise most days"].tap()
        XCTAssertTrue(app.buttons["Use \(spoken(2_800))"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Active, Exercise most days"].isSelected)

        app.buttons["Light, Mostly sitting"].tap()
        XCTAssertTrue(app.buttons["Use \(spoken(2_100))"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(2_000), "picking an activity moved the goal")
    }

    /// Since 1.6 the heat adds half a litre to the suggestion, and nothing else (spec
    /// `2026-12-14-after-the-competitor-report-design.md` §5.5): both units' starts agree at *Moderate* — 70 kg in the
    /// heat is 2,950 and 155 lb 2,959, both 3,000 — and the choice turns back off.
    @MainActor
    func testHotWeatherMovesOnlyTheSuggestion() throws {
        let app = calculatorOpen()
        let hot = app.buttons["Hot weather or heavy sweating"]
        XCTAssertTrue(hot.waitForExistence(timeout: 5), "the calculator has no hot-weather choice")
        XCTAssertFalse(hot.isSelected, "the calculator starts in the heat")

        hot.tap()
        XCTAssertTrue(app.buttons["Use \(spoken(3_000))"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Hot weather or heavy sweating"].isSelected)
        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(2_000), "the heat moved the goal")

        app.buttons["Hot weather or heavy sweating"].tap()
        XCTAssertTrue(app.buttons["Use \(spoken(2_500))"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Hot weather or heavy sweating"].isSelected)
    }

    /// The unit switch converts the weight shown, whichever unit the region started in: kilograms
    /// give 70, pounds give 154 — and 154 lb at *Moderate* suggests 2,400.
    @MainActor
    func testTheUnitSwitchConvertsTheWeight() throws {
        let app = calculatorOpen()
        let wheel = app.pickerWheels.firstMatch
        XCTAssertTrue(wheel.waitForExistence(timeout: 5), "the calculator has no weight wheel")

        app.buttons["kg"].tap()
        XCTAssertEqual(wheel.value as? String, "70 kg")
        XCTAssertTrue(app.buttons["kg"].isSelected)

        app.buttons["lb"].tap()
        XCTAssertEqual(app.pickerWheels.firstMatch.value as? String, "154 lb")
        XCTAssertTrue(app.buttons["Use \(spoken(2_400))"].waitForExistence(timeout: 5))
    }

    /// Use, then the goal moved away: *Use* comes back with the same figure (Review Focus 1).
    @MainActor
    func testUseComesBackWhenTheGoalIsMovedAway() throws {
        let app = calculatorOpen()
        app.buttons["Use \(spoken(2_500))"].tap()
        XCTAssertFalse(app.buttons["Use \(spoken(2_500))"].exists)

        app.sliders["Daily water goal"].adjust(toNormalizedSliderPosition: 1)
        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(4_000))
        XCTAssertTrue(app.buttons["Use \(spoken(2_500))"].waitForExistence(timeout: 5), "Use did not come back")
    }

    /// Continue and Back keep a step as it was left: the panel open, the pick, the goal
    /// (Review Focus 2).
    @MainActor
    func testAStepIsAsItWasLeftWhenBackReturnsToIt() throws {
        let app = calculatorOpen()
        app.buttons["Active, Exercise most days"].tap()
        app.buttons["Use \(spoken(2_800))"].tap()

        tapWhenReady(app.buttons["Continue"])
        XCTAssertTrue(app.sliders["Bottle"].waitForExistence(timeout: 5))
        tapWhenReady(app.buttons["Back"])

        XCTAssertTrue(app.sliders["Daily water goal"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.sliders["Daily water goal"].value as? String, spoken(2_800))
        XCTAssertTrue(app.buttons["Active, Exercise most days"].isSelected, "the pick was lost")
    }
}
