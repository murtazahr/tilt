import Foundation

/// Maps a lid angle to how covered the screen should be.
/// Fully covered at `privateAngle` and below, clear at `clearAngle` and above.
public struct PrivacyCurve: Equatable {
    public static let fadeRange = 15.0
    public static let allowedAngles = 20.0...100.0

    public let privateAngle: Double
    public var clearAngle: Double { privateAngle + Self.fadeRange }

    public init(privateAngle: Double) {
        self.privateAngle = min(max(privateAngle, Self.allowedAngles.lowerBound), Self.allowedAngles.upperBound)
    }

    public func coverage(at angle: Double) -> Double {
        let t = min(max((clearAngle - angle) / Self.fadeRange, 0), 1)
        return t * t * (3 - 2 * t)
    }
}

/// Eases toward a target so the sensor's whole-degree steps don't show.
public struct Smoother {
    public private(set) var value = 0.0
    public var target = 0.0
    public var isSettled: Bool { value == target }

    public init() {}

    public mutating func step(dt: Double, timeConstant: Double = 0.07) {
        value += (target - value) * (1 - exp(-dt / timeConstant))
        if abs(target - value) < 0.002 { value = target }
    }
}
