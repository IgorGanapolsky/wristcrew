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

    /// The workflow has put Crew.shortcut in front of Shortcuts. Adds it, runs it by name, answers its question.
    func testZShortcut() async throws {
        let sc = XCUIApplication(bundleIdentifier: "com.apple.shortcuts"), web = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"), home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        func press(_ names: [String], _ apps: [XCUIApplication], _ wait: Int = 12) async throws -> Bool {
            for _ in 0..<wait { for a in apps { for n in names { let b = a.buttons[n].firstMatch; if b.exists && b.isHittable { b.tap(); print("RESULT pressed \(n)"); return true } } }; try await Task.sleep(for: .seconds(1)) }
            return false
        }
        web.launch(); web.open(URL(string: "http://127.0.0.1:8765/Crew.shortcut")!); try await Task.sleep(for: .seconds(6)); shot("z1 link")
        _ = try await press(["Download", "Allow"], [web, home]); try await Task.sleep(for: .seconds(4)); shot("z2 after")
        for i in 0..<4 { if try await press(["Add Shortcut", "Continue", "Open", "OK", "Set Up Shortcut"], [sc, web, home], 8) == false { break }; try await Task.sleep(for: .seconds(3)); shot("z3 step \(i)") }
        sc.open(URL(string: "shortcuts://run-shortcut?name=Crew")!); try await Task.sleep(for: .seconds(6)); shot("z4 run")
        for a in [home, sc] { let f = a.textFields.firstMatch; let v = a.textViews.firstMatch; if f.exists { f.tap(); f.typeText("name a boat"); break } else if v.exists { v.tap(); v.typeText("name a boat"); break } }
        shot("z5 typed"); _ = try await press(["Done", "Allow", "OK"], [home, sc]); try await Task.sleep(for: .seconds(4)); _ = try await press(["Allow", "Always Allow", "Done"], [home, sc], 6); shot("z6 answer")
        app.launch(); let t = app.staticTexts.firstMatch; _ = t.waitForExistence(timeout: 20); print("RESULT shortcut: \(t.label)")
    }
}
