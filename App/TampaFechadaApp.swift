import SwiftUI
import WidgetKit

@main
struct TampaFechadaApp: App {
    var body: some Scene {
        Window("Tampa Fechada", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var isSleepDisabled = false
    @State private var isChanging = false
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section {
                Toggle("Ficar acordado com a tampa fechada", isOn: Binding(get: { isSleepDisabled }, set: change))
                    .disabled(isChanging)
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
            } footer: {
                Text("Ligado, o Mac não dorme em nenhuma situação. Desligue antes de guardá-lo na mochila.")
            }
            Section("Colocar na Central de Controle") {
                Text("Abra a Central de Controle, clique em Editar Controles, procure por Tampa fechada e arraste para onde quiser.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 420)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: scenePhase, initial: true) { refresh() }
    }

    private func refresh() {
        do {
            isSleepDisabled = try SleepState.isSleepDisabled()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func change(to isDisabled: Bool) {
        isChanging = true
        errorMessage = nil
        Task {
            do {
                try await HelperClient.setSleepDisabled(isDisabled)
                ControlCenter.shared.reloadAllControls()
            } catch {
                errorMessage = error.localizedDescription
            }
            refresh()
            isChanging = false
        }
    }
}
