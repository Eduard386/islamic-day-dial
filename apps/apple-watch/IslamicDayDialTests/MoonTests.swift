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
        XCTAssertTrue(moon.aboveHorizon)
        XCTAssertNil(moon.moonAltitude)
    }

    func testHorizonFollowsTheMonthAtIstanbul() {
        let evening = ISO8601DateFormatter().date(from: "2025-01-02T16:00:00Z")!
        let youngEvening = getMoonAppearance(date: evening, location: istanbul)
        XCTAssertTrue(youngEvening.aboveHorizon)
        XCTAssertEqual(youngEvening.moonAltitude ?? 0, 12.1, accuracy: 0.1)

        let late = ISO8601DateFormatter().date(from: "2025-01-02T20:00:00Z")!
        let youngLate = getMoonAppearance(date: late, location: istanbul)
        XCTAssertFalse(youngLate.aboveHorizon)
        XCTAssertEqual(youngLate.moonAltitude ?? 0, -27.7, accuracy: 0.1)

        let beforeDawn = ISO8601DateFormatter().date(from: "2025-01-26T04:00:00Z")!
        let oldMorning = getMoonAppearance(date: beforeDawn, location: istanbul)
        XCTAssertTrue(oldMorning.aboveHorizon)
        XCTAssertEqual(oldMorning.moonAltitude ?? 0, 7.1, accuracy: 0.1)
    }
}
