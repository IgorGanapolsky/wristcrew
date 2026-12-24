import XCTest

@MainActor final class Tests: XCTestCase {
    private let app = XCUIApplication()
    private func shot(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
    /// Says it to Siri, then prints what happened. Siri's own words are in the pictures: reading its screen hangs this simulator.
    private func say(_ phrase: String, _ round: Int) async throws {
        app.terminate()
        XCUIDevice.shared.siriService.activate(voiceRecognitionText: phrase)
        var result = "app not opened within 14 s"
        for i in 0..<28 {
            if app.state == .runningForeground {
                result = app.staticTexts["Talk started"].waitForExistence(timeout: 5) ? "TALK STARTED" : "only opened the app"
                break
            }
            if i == 8 { shot("\(round) \(phrase) 4s") }
            try await Task.sleep(for: .milliseconds(500))
        }
        print("RESULT \(round) \"\(phrase)\": \(result)")
        shot("\(round) \(phrase) end")
        XCUIDevice.shared.press(.home)
        try await Task.sleep(for: .seconds(2))
    }
    override func setUp() { continueAfterFailure = true }
    func test1() async throws { try await say("Talk to Wristcrew", 1) }
    func test2() async throws { try await say("Talk to Crew", 1) }
    func test3() async throws { try await say("Crew", 1) }
    func test4() async throws { try await say("Wristcrew", 1) }
    func test5() async throws { try await say("Ask Wristcrew", 1) }
    func test6() async throws { try await say("Ask Crew", 1) }
    func test7() async throws { try await say("Open Wristcrew", 1) }
    func test8() async throws { try await say("Open Crew", 1) }
}
