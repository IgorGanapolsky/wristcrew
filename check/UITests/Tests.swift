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
    func testPhrases() async throws {
        continueAfterFailure = true
        app.launch(); try await Task.sleep(for: .seconds(20)); XCUIDevice.shared.press(.home)   // time to register the phrases
        for round in 1...2 {
            for p in ["Talk to Wristcrew", "Talk to Crew", "Crew", "Wristcrew", "Ask Wristcrew", "Ask Crew", "Open Wristcrew", "Open Crew"] { try await say(p, round) }
        }
    }
}
