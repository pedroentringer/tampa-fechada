import AppIntents
import SwiftUI
import WidgetKit

@main
struct ControleBundle: WidgetBundle {
    var body: some Widget {
        ClosedLidControl()
    }
}

struct ClosedLidControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.pedroentringer.tampafechada.controle", provider: SleepStateProvider()) { isSleepDisabled in
            ControlWidgetToggle("Tampa fechada", isOn: isSleepDisabled, action: SetSleepDisabledIntent()) { isOn in
                Label(isOn ? "Fica acordado" : "Dorme", systemImage: isOn ? "laptopcomputer" : "moon.zzz.fill")
            }
        }
        .displayName("Tampa fechada")
        .description("Mantém o Mac acordado com a tampa fechada.")
    }
}

struct SleepStateProvider: ControlValueProvider {
    let previewValue = false

    func currentValue() async throws -> Bool {
        try SleepState.isSleepDisabled()
    }
}

struct SetSleepDisabledIntent: SetValueIntent {
    static let title: LocalizedStringResource = "Manter acordado com a tampa fechada"

    @Parameter(title: "Fica acordado")
    var value: Bool

    func perform() async throws -> some IntentResult {
        try await HelperClient.setSleepDisabled(value)
        return .result()
    }
}
