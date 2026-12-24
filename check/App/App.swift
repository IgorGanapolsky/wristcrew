import AppIntents
import SwiftUI

/// Which short phrases start an action? The screen says whether the action ran or Siri only opened the app.
@main struct PhraseCheckApp: App {
    init() { CheckShortcuts.updateAppShortcutParameters() }
    var body: some Scene { WindowGroup { Text(Ran.shared.what).font(.title) } }
}
@MainActor @Observable final class Ran { static let shared = Ran(); var what = "Only opened" }

struct StartTalk: AppIntent {
    static let title: LocalizedStringResource = "Talk"
    static let supportedModes: IntentModes = .foreground
    @MainActor func perform() async throws -> some IntentResult { Ran.shared.what = "Talk started"; return .result() }
}
struct AskOne: AppIntent {
    static let title: LocalizedStringResource = "Ask"
    static let supportedModes: IntentModes = .background
    @Parameter(title: "Question", requestValueDialog: "What do you need?") var question: String
    func perform() async throws -> some IntentResult & ProvidesDialog { .result(dialog: "Asked.") }
}
struct CheckShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartTalk(), phrases: ["\(.applicationName)", "Talk to \(.applicationName)", "Start talking in \(.applicationName)"], shortTitle: "Talk", systemImageName: "waveform")
        AppShortcut(intent: AskOne(), phrases: ["Ask \(.applicationName)", "Question for \(.applicationName)"], shortTitle: "Ask", systemImageName: "sparkles")
    }
}
