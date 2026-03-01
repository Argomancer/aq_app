import MapKit
import Combine

@MainActor
final class MapViewModel: ObservableObject {

    // MARK: - Published state
    @Published var sensors: [SensorReading] = []
    @Published var selectedSensor: SensorReading?
    @Published var isLoading = false
    @Published var error: NetworkError?
    @Published var searchQuery = ""
    @Published var searchResults: [MKMapItem] = []
    @Published var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
            span:   MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
    )

    // MARK: - Dependencies
    private let service: PurpleAirServiceProtocol
    private let searchService: LocationSearchServiceProtocol
    private let debouncer: Debouncer

    init(service: PurpleAirServiceProtocol = PurpleAirService(),
         searchService: LocationSearchServiceProtocol = LocationSearchService(),
         debouncer: Debouncer = Debouncer(delay: .milliseconds(600))) {
        self.service = service
        self.searchService = searchService
        self.debouncer = debouncer
    }

    // MARK: - Map region changed
    func onRegionChanged(_ region: MKCoordinateRegion) {
        debouncer.schedule { [weak self] in
            await self?.loadSensors(for: region)
        }
    }

    func loadSensors(for region: MKCoordinateRegion) async {
        isLoading = true
        error = nil
        do {
            sensors = try await service.fetchSensors(in: BoundingBox(from: region))
        } catch let e as NetworkError {
            error = e
            sensors = []
        } catch {
            // Task cancellation or other system errors — ignore silently
        }
        isLoading = false
    }

    // MARK: - Search
    func performSearch() async {
        guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        do {
            searchResults = try await searchService.search(query: searchQuery)
        } catch {
            searchResults = []
        }
    }

    func selectSearchResult(_ item: MKMapItem) {
        searchResults = []
        searchQuery = ""
        guard let coord = item.placemark.location?.coordinate else { return }
        cameraPosition = .region(
            MKCoordinateRegion(
                center: coord,
                span:   MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
            )
        )
    }

    func dismissError() {
        error = nil
    }
}
