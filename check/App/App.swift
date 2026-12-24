import AppIntents
import SwiftUI

/// Which short phrases start an action? The screen says whether the action ran or Siri only opened the app.
@main struct PhraseCheckApp: App {
    init() { CheckShortcuts.updateAppShortcutParameters() }
    var body: some Scene { WindowGroup { Text(Ran.shared.what).font(.title) } }
}
@MainActor @Observable final class Ran { static let shared = Ran(); var what = "Only opened. Asked: " + (UserDefaults.standard.string(forKey: "asked") ?? "nothing") }

struct StartTalk: AppIntent {
    static let title: LocalizedStringResource = "Talk"
    static let supportedModes: IntentModes = .foreground
    @MainActor func perform() async throws -> some IntentResult { Ran.shared.what = "Talk started"; return .result() }
}
struct AskGemini: AppIntent {
    static let title: LocalizedStringResource = "Ask"
    static let supportedModes: IntentModes = .background
    @Parameter(title: "Question", requestValueDialog: "What do you need?") var question: String
    func perform() async throws -> some IntentResult & ProvidesDialog {
        await MainActor.run { UserDefaults.standard.set(question, forKey: "asked") }
        return .result(dialog: "Heard: \(question)")
    }
}
struct CheckShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartTalk(), phrases: ["\(.applicationName)", "Talk to \(.applicationName)", "Start talking in \(.applicationName)"], shortTitle: "Talk", systemImageName: "waveform")
        AppShortcut(intent: AskGemini(), phrases: ["Ask \(.applicationName)", "Question for \(.applicationName)"], shortTitle: "Ask", systemImageName: "sparkles")
    }
}
