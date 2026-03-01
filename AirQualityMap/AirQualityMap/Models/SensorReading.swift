import CoreLocation

struct SensorReading: Identifiable, Equatable {
    let id: Int
    let name: String
    let coordinate: CLLocationCoordinate2D
    let pm25: Double
    let pm25_24hour: Double?
    let temperature: Int?
    let humidity: Int?
    let aqi: Int
    let aqiCategory: AQICategory

    static func == (lhs: SensorReading, rhs: SensorReading) -> Bool {
        lhs.id == rhs.id && lhs.aqi == rhs.aqi
    }
}
