import Foundation

let helperMachServiceName = "com.pedroentringer.tampafechada.helper"

@objc protocol HelperProtocol {
    func setSleepDisabled(_ isDisabled: Bool, reply: @escaping @Sendable (String?) -> Void)
}
