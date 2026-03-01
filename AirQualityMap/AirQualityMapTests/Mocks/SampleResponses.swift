import Foundation

enum SampleResponses {
    static let twoValidSensors = """
    {
        "fields": ["sensor_index", "name", "latitude", "longitude",
                   "pm2.5_atm", "pm2.5_atm_a", "pm2.5_atm_b",
                   "pm2.5_24hour", "temperature", "humidity"],
        "data": [
            [1001, "Sensor Alpha", 37.77, -122.41, 8.5, 8.3, 8.7, 9.0, 68, 55],
            [1002, "Sensor Beta",  37.78, -122.42, 22.1, 21.9, 22.3, 20.5, 70, 52]
        ]
    }
    """.data(using: .utf8)!

    static let sensorWithDivergentChannels = """
    {
        "fields": ["sensor_index", "name", "latitude", "longitude",
                   "pm2.5_atm", "pm2.5_atm_a", "pm2.5_atm_b",
                   "pm2.5_24hour", "temperature", "humidity"],
        "data": [
            [2001, "Bad Sensor", 37.77, -122.41, 80.0, 100.0, 50.0, 70.0, 72, 45]
        ]
    }
    """.data(using: .utf8)!

    static let emptyData = """
    {
        "fields": ["sensor_index", "name", "latitude", "longitude",
                   "pm2.5_atm", "pm2.5_atm_a", "pm2.5_atm_b"],
        "data": []
    }
    """.data(using: .utf8)!

    static let testBox = BoundingBox(nwLat: 38.0, nwLng: -123.0, seLat: 37.5, seLng: -122.0)

    static func makeSensor(id: Int = 1, pm25: Double = 8.0) -> SensorReading {
        SensorReading(
            id: id,
            name: "Test Sensor \(id)",
            coordinate: .init(latitude: 37.77, longitude: -122.41),
            pm25: pm25,
            pm25_24hour: pm25 - 1,
            temperature: 70,
            humidity: 50,
            aqi: AQICalculator.aqi(for: pm25),
            aqiCategory: AQICalculator.category(for: pm25)
        )
    }
}
