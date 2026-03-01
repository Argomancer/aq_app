import Foundation
@testable import AirQualityMap

final class MockPurpleAirService: PurpleAirServiceProtocol {
    var stubbedSensors: [SensorReading] = []
    var stubbedError: Error?
    private(set) var fetchCallCount = 0
    private(set) var lastRegion: BoundingBox?

    func fetchSensors(in region: BoundingBox) async throws -> [SensorReading] {
        fetchCallCount += 1
        lastRegion = region
        if let error = stubbedError { throw error }
        return stubbedSensors
    }
}
