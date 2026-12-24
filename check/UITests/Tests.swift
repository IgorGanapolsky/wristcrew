import XCTest

final class Tests: XCTestCase {
    private func open(_ args: [String]) -> XCUIApplication { let a = XCUIApplication(); a.launchArguments = args; a.launch(); return a }
    private func swipe(_ args: [String]) {
        let app = open(args), row = app.buttons["First row"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.swipeLeft()
        let delete = app.buttons["Delete"]
        if delete.waitForExistence(timeout: 3) { delete.tap() }
        XCTAssertTrue(row.waitForNonExistence(timeout: 5), "still there after the swipe")
        XCTAssertTrue(app.buttons["Second row"].exists)
    }
    func testSwipeAsShipped() { swipe(["--interactive"]) }
    func testSwipePlainGlass() { swipe([]) }
    func testSwipeInScrollingList() { swipe(["--interactive", "--scrolls"]) }
    func testHoldAsShipped() {
        let app = open(["--interactive"]), row = app.buttons["First row"]
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.press(forDuration: 1.5)
        XCTAssertTrue(app.buttons["Delete"].waitForExistence(timeout: 3)); app.buttons["Delete"].tap()
        XCTAssertTrue(row.waitForNonExistence(timeout: 5))
    }
    func testClearAsksFirst() {
        let app = open(["--interactive"]); let clear = app.buttons["Clear"]
        XCTAssertTrue(clear.waitForExistence(timeout: 10)); clear.tap()
        let sure = app.buttons["Clear Recent"]
        XCTAssertTrue(sure.waitForExistence(timeout: 3)); XCTAssertTrue(app.buttons["First row"].exists); sure.tap()
        XCTAssertTrue(app.buttons["First row"].waitForNonExistence(timeout: 5))
    }
}
