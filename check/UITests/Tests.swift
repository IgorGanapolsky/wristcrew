import Vision
import XCTest

@MainActor final class Tests: XCTestCase {
    private let app = XCUIApplication()
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    override func setUp() { continueAfterFailure = true }

    /// Reads the words on the screen from a picture. Asking Siri's window for them hangs some simulators.
    private func words() -> [(String, CGRect)] {
        guard let i = XCUIScreen.main.screenshot().image.cgImage else { return [] }
        let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate; r.usesLanguageCorrection = false
        try? VNImageRequestHandler(cgImage: i).perform([r])
        return (r.results ?? []).compactMap { o in o.topCandidates(1).first.map { ($0.string, o.boundingBox) } }
    }
    private func tapWord(_ w: String, seconds: Int = 8) async throws -> Bool {
        for _ in 0..<seconds {
            if let b = words().first(where: { $0.0.caseInsensitiveCompare(w) == .orderedSame })?.1 {
                home.coordinate(withNormalizedOffset: CGVector(dx: b.midX, dy: 1 - b.midY)).tap()
                print("RESULT tapped \(w)"); return true
            }
            try await Task.sleep(for: .seconds(1))
        }
        return false
    }
    private func say(_ phrase: String, _ round: String) async throws {
        app.terminate()
        XCUIDevice.shared.siriService.activate(voiceRecognitionText: phrase)
        var result = "nothing", seen = ""
        for _ in 0..<10 {
            try await Task.sleep(for: .seconds(1))
            seen = words().map(\.0).joined(separator: " / ")
            if app.state == .runningForeground {
                result = app.staticTexts["Talk started"].waitForExistence(timeout: 5) ? "TALK STARTED" : "only opened the app"; break
            }
            if seen.contains("What do you need") { result = "ASKED FOR THE QUESTION"; break }
            if seen.contains("Turn On") { result = "wants Turn On"; if try await tapWord("Turn On", seconds: 3) { try await Task.sleep(for: .seconds(4)); result += ", then: " + words().map(\.0).joined(separator: " / ").prefix(160) + (app.state == .runningForeground ? " [app open]" : "") }; break }
        }
        print("RESULT \(round) \"\(phrase)\": \(result) || \(seen.prefix(200))")
        XCUIDevice.shared.press(.home); try await Task.sleep(for: .seconds(2))
    }
    func test1Allow() async throws { for p in ["Ask Wristcrew", "Ask Wristcrew", "Ask Wristcrew"] { try await say(p, "allow") } }
    func test2Names() async throws { for r in ["A", "B"] { for p in ["Crew", "Wristcrew"] { try await say(p, r) } } }
    func test3Talk() async throws { for r in ["A", "B"] { for p in ["Talk to Crew", "Talk to Wristcrew"] { try await say(p, r) } } }
    func test4Ask() async throws { for r in ["A", "B"] { for p in ["Ask Crew", "Ask Wristcrew"] { try await say(p, r) } } }
    func test5Open() async throws { for r in ["A", "B"] { for p in ["Open Crew", "Open Wristcrew"] { try await say(p, r) } } }

    /// Downloads the ready-made shortcut, adds it, and says its name.
    func test6Shortcut() async throws {
        let web = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"), files = XCUIApplication(bundleIdentifier: "com.apple.DocumentsApp")
        func note(_ n: String) { print("RESULT \(n): " + words().map(\.0).joined(separator: " / ").prefix(300)) }
        web.open(URL(string: "http://127.0.0.1:8765/Crew.shortcut")!); try await Task.sleep(for: .seconds(5))
        _ = try await tapWord("Download"); try await Task.sleep(for: .seconds(4))
        files.launch(); try await Task.sleep(for: .seconds(4)); note("files")
        if try await !tapWord("Crew", seconds: 4) { _ = try await tapWord("Recents", seconds: 3); try await Task.sleep(for: .seconds(2)); if try await !tapWord("Crew", seconds: 4) { _ = try await tapWord("Browse", seconds: 3); _ = try await tapWord("Downloads", seconds: 4); try await Task.sleep(for: .seconds(2)); _ = try await tapWord("Crew", seconds: 4) } }
        try await Task.sleep(for: .seconds(5)); note("opened")
        _ = try await tapWord("Add Shortcut"); try await Task.sleep(for: .seconds(3)); note("added")
        XCUIDevice.shared.press(.home)
        try await say("Crew", "with the shortcut"); try await say("Crew", "with the shortcut")
    }
}
