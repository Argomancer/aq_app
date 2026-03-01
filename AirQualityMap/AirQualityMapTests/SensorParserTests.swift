import XCTest
@testable import AirQualityMap

final class SensorParserTests: XCTestCase {

    func testParse_validResponse_returnsReadings() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let readings = SensorParser.parse(raw)
        XCTAssertEqual(readings.count, 2)
    }

    func testParse_sensorNames_correct() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let readings = SensorParser.parse(raw)
        XCTAssertEqual(readings[0].name, "Sensor Alpha")
        XCTAssertEqual(readings[1].name, "Sensor Beta")
    }

    func testParse_coordinates_correct() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let reading = SensorParser.parse(raw).first!
        XCTAssertEqual(reading.coordinate.latitude, 37.77, accuracy: 0.001)
        XCTAssertEqual(reading.coordinate.longitude, -122.41, accuracy: 0.001)
    }

    func testParse_pm25_correct() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let reading = SensorParser.parse(raw).first!
        XCTAssertEqual(reading.pm25, 8.5, accuracy: 0.01)
    }

    func testParse_aqiCalculated() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let reading = SensorParser.parse(raw).first!
        XCTAssertEqual(reading.aqi, AQICalculator.aqi(for: 8.5))
    }

    func testParse_divergentChannels_filtered() throws {
        // pmA=100, pmB=50 → diff=50, avg=75, rel=66% → should be filtered out
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.sensorWithDivergentChannels)
        let readings = SensorParser.parse(raw)
        XCTAssertTrue(readings.isEmpty)
    }

    func testParse_closedChannels_kept() throws {
        // pmA=8.3, pmB=8.7 → diff=0.4, well within 5 → should be kept
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.twoValidSensors)
        let readings = SensorParser.parse(raw)
        XCTAssertFalse(readings.isEmpty)
    }

    func testParse_emptyData_returnsEmpty() throws {
        let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: SampleResponses.emptyData)
        XCTAssertTrue(SensorParser.parse(raw).isEmpty)
    }

    func testJSONValue_intDecodesAsDouble() throws {
        let json = "42".data(using: .utf8)!
        let value = try JSONDecoder().decode(JSONValue.self, from: json)
        XCTAssertEqual(value.doubleValue, 42.0)
    }

    func testJSONValue_doubleDecodesCorrectly() throws {
        let json = "3.14".data(using: .utf8)!
        let value = try JSONDecoder().decode(JSONValue.self, from: json)
        XCTAssertEqual(value.doubleValue!, 3.14, accuracy: 0.001)
    }

    func testJSONValue_stringDecodesCorrectly() throws {
        let json = "\"hello\"".data(using: .utf8)!
        let value = try JSONDecoder().decode(JSONValue.self, from: json)
        XCTAssertEqual(value.stringValue, "hello")
    }

    func testArray_safeSubscript_outOfBounds_returnsNil() {
        let array = [1, 2, 3]
        XCTAssertNil(array[safe: 5])
        XCTAssertEqual(array[safe: 1], 2)
    }
}
