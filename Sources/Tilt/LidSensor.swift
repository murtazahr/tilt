import Foundation
import IOKit.hid

/// Reads the lid angle, in whole degrees, from the MacBook's built-in hinge sensor.
/// Apple doesn't document this device; it needs no permission prompt.
final class LidSensor {
    private var manager: IOHIDManager?
    private var device: IOHIDDevice?

    /// Nil when the Mac has no readable sensor. Retries opening on the next call after a failure.
    func readAngle() -> Double? {
        if device == nil { open() }
        guard let device else { return nil }
        var report = [UInt8](repeating: 0, count: 8)
        var length = CFIndex(report.count)
        let result = IOHIDDeviceGetReport(device, kIOHIDReportTypeFeature, 1, &report, &length)
        guard result == kIOReturnSuccess, length >= 3 else {
            self.device = nil
            return nil
        }
        let angle = Int(report[1]) | (Int(report[2]) << 8)
        return (0...360).contains(angle) ? Double(angle) : nil
    }

    private func open() {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatching(manager, [
            kIOHIDVendorIDKey: 0x05AC,
            kIOHIDPrimaryUsagePageKey: 0x20,
            kIOHIDPrimaryUsageKey: 0x8A,
        ] as CFDictionary)
        let found = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>) ?? []
        self.manager = manager
        device = found.first { IOHIDDeviceOpen($0, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess }
    }
}
