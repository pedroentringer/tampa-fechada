import Foundation

enum HelperClient {
    static func setSleepDisabled(_ isDisabled: Bool) async throws {
        let connection = NSXPCConnection(machServiceName: helperMachServiceName, options: .privileged)
        connection.remoteObjectInterface = NSXPCInterface(with: HelperProtocol.self)
        connection.resume()
        defer { connection.invalidate() }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let proxy = connection.remoteObjectProxyWithErrorHandler { _ in
                continuation.resume(throwing: SleepError.helperUnavailable)
            }
            guard let helper = proxy as? HelperProtocol else {
                continuation.resume(throwing: SleepError.helperUnavailable)
                return
            }
            helper.setSleepDisabled(isDisabled) { failureReason in
                if let failureReason {
                    continuation.resume(throwing: SleepError.changeRejected(failureReason))
                } else {
                    continuation.resume()
                }
            }
        }
    }
}
