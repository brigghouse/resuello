import AppIntents

struct Respirar: AppIntent {
    static let title: LocalizedStringResource = "Respirar"
    static let description = IntentDescription("Abre Resuello y empieza una sesión.")
    static let supportedModes: IntentModes = .foreground(.immediate)
    @MainActor
    func perform() async throws -> some IntentResult { Estado.compartido.respirando = true; return .result() }
}

struct AtajosDeResuello: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: Respirar(), phrases: ["Respirar con \(.applicationName)", "Empieza \(.applicationName)"], shortTitle: "Respirar", systemImageName: "wind")
    }
}
