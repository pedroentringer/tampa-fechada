import Foundation

enum SleepError: LocalizedError {
    case unreadableState
    case helperUnavailable
    case changeRejected(String)

    var errorDescription: String? {
        switch self {
        case .unreadableState:
            "Não foi possível ler o estado de repouso do Mac."
        case .helperUnavailable:
            "O helper não respondeu. Rode ./install.sh novamente."
        case .changeRejected(let reason):
            reason
        }
    }
}
