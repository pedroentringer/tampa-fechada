import Foundation
import SystemConfiguration

final class HelperService: NSObject, HelperProtocol {
    func setSleepDisabled(_ isDisabled: Bool, reply: @escaping @Sendable (String?) -> Void) {
        do {
            try runPmset(isDisabled: isDisabled)
            try waitUntilApplied(isDisabled: isDisabled)
            reply(nil)
        } catch {
            reply(error.localizedDescription)
        }
    }

    private func runPmset(isDisabled: Bool) throws {
        let pmset = Process()
        pmset.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        pmset.arguments = ["-a", "disablesleep", isDisabled ? "1" : "0"]
        try pmset.run()
        pmset.waitUntilExit()
        guard pmset.terminationStatus == 0 else {
            throw SleepError.changeRejected("O pmset falhou com o código \(pmset.terminationStatus).")
        }
    }

    private func waitUntilApplied(isDisabled: Bool) throws {
        let deadline = Date().addingTimeInterval(3)
        while try SleepState.isSleepDisabled() != isDisabled {
            guard Date() < deadline else {
                throw SleepError.changeRejected("O macOS não aplicou a mudança.")
            }
            Thread.sleep(forTimeInterval: 0.05)
        }
    }
}

final class ListenerDelegate: NSObject, NSXPCListenerDelegate {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection connection: NSXPCConnection) -> Bool {
        var consoleUserID: uid_t = 0
        guard SCDynamicStoreCopyConsoleUser(nil, &consoleUserID, nil) != nil,
              connection.effectiveUserIdentifier == consoleUserID else { return false }

        connection.exportedInterface = NSXPCInterface(with: HelperProtocol.self)
        connection.exportedObject = HelperService()
        connection.resume()
        return true
    }
}

let listenerDelegate = ListenerDelegate()
let listener = NSXPCListener(machServiceName: helperMachServiceName)
listener.delegate = listenerDelegate
listener.resume()
RunLoop.main.run()
