import MapKit

protocol LocationSearchServiceProtocol {
    func search(query: String) async throws -> [MKMapItem]
}

final class LocationSearchService: LocationSearchServiceProtocol {
    func search(query: String) async throws -> [MKMapItem] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = .address
        let search = MKLocalSearch(request: request)
        let response = try await search.start()
        return response.mapItems
    }
}
