import XCTest
@testable import AirQualityMap

final class PurpleAirServiceTests: XCTestCase {

    func testFetchSensors_200_returnsReadings() async throws {
        let client = MockHTTPClient(data: SampleResponses.twoValidSensors, statusCode: 200)
        let service = PurpleAirService(client: client, apiKey: "test-key")
        let readings = try await service.fetchSensors(in: SampleResponses.testBox)
        XCTAssertEqual(readings.count, 2)
    }

    func testFetchSensors_403_throwsUnauthorized() async {
        let client = MockHTTPClient(data: Data(), statusCode: 403)
        let service = PurpleAirService(client: client, apiKey: "bad-key")
        do {
            _ = try await service.fetchSensors(in: SampleResponses.testBox)
            XCTFail("Expected NetworkError.unauthorized")
        } catch NetworkError.unauthorized {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchSensors_429_throwsRateLimited() async {
        let client = MockHTTPClient(data: Data(), statusCode: 429)
        let service = PurpleAirService(client: client, apiKey: "test-key")
        do {
            _ = try await service.fetchSensors(in: SampleResponses.testBox)
            XCTFail("Expected NetworkError.rateLimited")
        } catch NetworkError.rateLimited {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchSensors_500_throwsHTTPError() async {
        let client = MockHTTPClient(data: Data(), statusCode: 500)
        let service = PurpleAirService(client: client, apiKey: "test-key")
        do {
            _ = try await service.fetchSensors(in: SampleResponses.testBox)
            XCTFail("Expected NetworkError.httpError")
        } catch NetworkError.httpError(let code) {
            XCTAssertEqual(code, 500)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchSensors_setsAPIKeyHeader() async throws {
        var capturedRequest: URLRequest?
        let client = CapturingHTTPClient(data: SampleResponses.twoValidSensors, statusCode: 200) { request in
            capturedRequest = request
        }
        let service = PurpleAirService(client: client, apiKey: "my-api-key")
        _ = try await service.fetchSensors(in: SampleResponses.testBox)
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "X-API-Key"), "my-api-key")
    }
}

// Captures the outgoing request for inspection
final class CapturingHTTPClient: HTTPClientProtocol {
    private let data: Data
    private let statusCode: Int
    private let onRequest: (URLRequest) -> Void

    init(data: Data, statusCode: Int, onRequest: @escaping (URLRequest) -> Void) {
        self.data = data
        self.statusCode = statusCode
        self.onRequest = onRequest
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        onRequest(request)
        let response = HTTPURLResponse(url: request.url!, statusCode: statusCode,
                                       httpVersion: nil, headerFields: nil)!
        return (data, response)
    }
}
