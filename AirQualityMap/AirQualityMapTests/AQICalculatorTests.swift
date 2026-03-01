import XCTest
@testable import AirQualityMap

final class AQICalculatorTests: XCTestCase {

    // MARK: - AQI values

    func testGood_lowerBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 0.0), 0)
    }

    func testGood_midRange() {
        XCTAssertEqual(AQICalculator.aqi(for: 6.0), 25)
    }

    func testGood_upperBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 12.0), 50)
    }

    func testModerate_lowerBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 12.1), 51)
    }

    func testModerate_upperBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 35.4), 100)
    }

    func testSensitiveGroups_lowerBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 35.5), 101)
    }

    func testUnhealthy_midRange() {
        XCTAssertEqual(AQICalculator.aqi(for: 103.0), 176)
    }

    func testVeryUnhealthy_lowerBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 150.5), 201)
    }

    func testHazardous_upperBound() {
        XCTAssertEqual(AQICalculator.aqi(for: 500.4), 500)
    }

    func testNegativeInput_clampsToZero() {
        XCTAssertEqual(AQICalculator.aqi(for: -10.0), 0)
    }

    func testAboveScale_clampsTo500() {
        XCTAssertEqual(AQICalculator.aqi(for: 600.0), 500)
    }

    // MARK: - Categories

    func testCategory_good() {
        XCTAssertEqual(AQICalculator.category(for: 6.0), .good)
    }

    func testCategory_moderate() {
        XCTAssertEqual(AQICalculator.category(for: 12.1), .moderate)
    }

    func testCategory_sensitiveGroups() {
        XCTAssertEqual(AQICalculator.category(for: 45.0), .sensitiveGroups)
    }

    func testCategory_unhealthy() {
        XCTAssertEqual(AQICalculator.category(for: 100.0), .unhealthy)
    }

    func testCategory_veryUnhealthy() {
        XCTAssertEqual(AQICalculator.category(for: 200.0), .veryUnhealthy)
    }

    func testCategory_hazardous() {
        XCTAssertEqual(AQICalculator.category(for: 300.0), .hazardous)
    }

    func testCategory_aboveScale_isHazardous() {
        XCTAssertEqual(AQICalculator.category(for: 999.0), .hazardous)
    }
}
