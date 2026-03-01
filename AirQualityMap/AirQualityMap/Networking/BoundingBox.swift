import MapKit

struct BoundingBox {
    let nwLat: Double
    let nwLng: Double
    let seLat: Double
    let seLng: Double

    init(nwLat: Double, nwLng: Double, seLat: Double, seLng: Double) {
        self.nwLat = nwLat
        self.nwLng = nwLng
        self.seLat = seLat
        self.seLng = seLng
    }

    init(from region: MKCoordinateRegion) {
        nwLat = region.center.latitude  + region.span.latitudeDelta  / 2
        nwLng = region.center.longitude - region.span.longitudeDelta / 2
        seLat = region.center.latitude  - region.span.latitudeDelta  / 2
        seLng = region.center.longitude + region.span.longitudeDelta / 2
    }
}
