import XCTest

@MainActor final class Tests: XCTestCase {
    private let app = XCUIApplication()
    /// Says it to Siri, then prints what happened. A phrase that fails is a finding, not a broken run.
    private func say(_ phrase: String) async throws {
        app.terminate()
        let siri = XCUIDevice.shared.siriService
        siri.activate(voiceRecognitionText: phrase)
        let asked = NSPredicate(format: "label CONTAINS[c] 'What do you need' OR value CONTAINS[c] 'What do you need'")
        var result = "nothing within 20 s"
        let end = ContinuousClock.now + .seconds(20)
        while ContinuousClock.now < end {
            if app.state == .runningForeground {
                result = app.staticTexts["Talk started"].waitForExistence(timeout: 5) ? "TALK STARTED" : "only opened the app"
                break
            }
            if siri.staticTexts.matching(asked).firstMatch.exists || siri.textViews.matching(asked).firstMatch.exists { result = "ASKED FOR THE QUESTION"; break }
            try await Task.sleep(for: .milliseconds(400))
        }
        let seen = (siri.staticTexts.allElementsBoundByIndex + siri.textViews.allElementsBoundByIndex).prefix(12).map { $0.label + "|" + String(describing: $0.value ?? "") }
        print("RESULT \"\(phrase)\": \(result). Siri showed: \(seen)")
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = phrase; a.lifetime = .keepAlways; add(a)
        XCUIDevice.shared.press(.home)
        try await Task.sleep(for: .seconds(2))
    }
    func testPhrases() async throws {
        app.launch(); try await Task.sleep(for: .seconds(15)); XCUIDevice.shared.press(.home)   // time to register the phrases
        for round in 1...2 {
            print("RESULT round \(round)")
            for p in ["Talk to Wristcrew", "Talk to Crew", "Crew", "Wristcrew", "Ask Wristcrew", "Ask Crew", "Open Wristcrew", "Open Crew"] { try await say(p) }
        }
    }
}
