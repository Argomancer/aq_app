import XCTest
import MapKit
@testable import AirQualityMap

@MainActor
final class MapViewModelTests: XCTestCase {
    var mockService: MockPurpleAirService!
    var vm: MapViewModel!

    override func setUp() {
        mockService = MockPurpleAirService()
        // 0ms debounce so tests don't need to wait
        vm = MapViewModel(
            service: mockService,
            debouncer: Debouncer(delay: .milliseconds(0))
        )
    }

    // MARK: - loadSensors

    func testLoadSensors_populatesSensors() async {
        mockService.stubbedSensors = [SampleResponses.makeSensor()]
        await vm.loadSensors(for: testRegion)
        XCTAssertEqual(vm.sensors.count, 1)
    }

    func testLoadSensors_setsLoadingFalseAfterCompletion() async {
        await vm.loadSensors(for: testRegion)
        XCTAssertFalse(vm.isLoading)
    }

    func testLoadSensors_clearsErrorOnSuccess() async {
        vm.error = .rateLimited
        mockService.stubbedSensors = [SampleResponses.makeSensor()]
        await vm.loadSensors(for: testRegion)
        XCTAssertNil(vm.error)
    }

    func testLoadSensors_setsError_onNetworkFailure() async {
        mockService.stubbedError = NetworkError.httpError(statusCode: 500)
        await vm.loadSensors(for: testRegion)
        XCTAssertNotNil(vm.error)
        XCTAssertTrue(vm.sensors.isEmpty)
    }

    func testLoadSensors_setsUnauthorizedError() async {
        mockService.stubbedError = NetworkError.unauthorized
        await vm.loadSensors(for: testRegion)
        XCTAssertEqual(vm.error, .unauthorized)
    }

    // MARK: - selectSearchResult

    func testSelectSearchResult_updatesCameraPosition() {
        let coord = CLLocationCoordinate2D(latitude: 34.0, longitude: -118.0)
        let placemark = MKPlacemark(coordinate: coord)
        let item = MKMapItem(placemark: placemark)
        vm.selectSearchResult(item)
        if case .region(let r) = vm.cameraPosition {
            XCTAssertEqual(r.center.latitude,  34.0,  accuracy: 0.001)
            XCTAssertEqual(r.center.longitude, -118.0, accuracy: 0.001)
        } else {
            XCTFail("Expected .region camera position")
        }
    }

    func testSelectSearchResult_clearsSearchQueryAndResults() {
        vm.searchQuery = "Los Angeles"
        vm.searchResults = [MKMapItem()]
        let coord = CLLocationCoordinate2D(latitude: 34.0, longitude: -118.0)
        vm.selectSearchResult(MKMapItem(placemark: MKPlacemark(coordinate: coord)))
        XCTAssertTrue(vm.searchQuery.isEmpty)
        XCTAssertTrue(vm.searchResults.isEmpty)
    }

    // MARK: - dismissError

    func testDismissError_clearsError() {
        vm.error = .unauthorized
        vm.dismissError()
        XCTAssertNil(vm.error)
    }
}

private let testRegion = MKCoordinateRegion(
    center: CLLocationCoordinate2D(latitude: 37.77, longitude: -122.41),
    span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
)
