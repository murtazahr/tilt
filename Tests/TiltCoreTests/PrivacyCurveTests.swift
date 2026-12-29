import XCTest
@testable import TiltCore

final class PrivacyCurveTests: XCTestCase {
    func testClearAboveAndPrivateBelow() {
        let c = PrivacyCurve(privateAngle: 60)
        XCTAssertEqual(c.coverage(at: 109), 0)
        XCTAssertEqual(c.coverage(at: 75), 0)
        XCTAssertEqual(c.coverage(at: 60), 1)
        XCTAssertEqual(c.coverage(at: 0), 1)
    }

    func testCoverageNeverDropsAsLidCloses() {
        let c = PrivacyCurve(privateAngle: 60)
        let values = stride(from: 130.0, through: 0, by: -1).map(c.coverage)
        XCTAssertEqual(values, values.sorted())
    }

    func testAngleIsClamped() {
        XCTAssertEqual(PrivacyCurve(privateAngle: 170).privateAngle, 100)
        XCTAssertEqual(PrivacyCurve(privateAngle: 0).privateAngle, 20)
    }

    func testSmootherSettlesExactly() {
        var s = Smoother()
        s.target = 1
        for _ in 0..<60 { s.step(dt: 1.0 / 60) }
        XCTAssertTrue(s.isSettled)
        s.target = 0
        for _ in 0..<60 { s.step(dt: 1.0 / 60) }
        XCTAssertEqual(s.value, 0)
    }
}
