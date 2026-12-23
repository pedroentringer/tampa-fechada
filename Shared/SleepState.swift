import Foundation
import IOKit

enum SleepState {
    static func isSleepDisabled() throws -> Bool {
        let rootDomain = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        guard rootDomain != IO_OBJECT_NULL else { throw SleepError.unreadableState }
        defer { IOObjectRelease(rootDomain) }

        let property = IORegistryEntryCreateCFProperty(rootDomain, "SleepDisabled" as CFString, kCFAllocatorDefault, 0)
        guard let isDisabled = property?.takeRetainedValue() as? Bool else { throw SleepError.unreadableState }
        return isDisabled
    }
}
