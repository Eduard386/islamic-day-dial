import XCTest

final class MoonTests: XCTestCase {
    private let istanbul = Location(latitude: 41.0082, longitude: 28.9784)

    func testFirstQuarterAtIstanbulMatchesTheSharedSeries() {
        let instant = ISO8601DateFormatter().date(from: "2025-01-06T15:40:00Z")!
        let moon = getMoonAppearance(date: instant, location: istanbul)

        XCTAssertTrue(moon.isWaxing)
        XCTAssertTrue(moon.geographicOrientation)
        XCTAssertEqual(moon.moonIllumination, 0.466, accuracy: 0.002)
        XCTAssertEqual(moon.moonRotationAngle, 112.7, accuracy: 0.2)
        XCTAssertEqual(moon.parallacticAngle ?? 99, -0.4, accuracy: 0.2)
    }

    func testMissingLocationUsesTheConventionalDiagram() {
        let instant = ISO8601DateFormatter().date(from: "2025-01-06T15:40:00Z")!
        let moon = getMoonAppearance(date: instant, location: nil)

        XCTAssertFalse(moon.geographicOrientation)
        XCTAssertNil(moon.parallacticAngle)
        XCTAssertEqual(moon.moonRotationAngle, 90, accuracy: 0.001)
        XCTAssertEqual(moon.moonIllumination, 0.466, accuracy: 0.002)
    }
}
