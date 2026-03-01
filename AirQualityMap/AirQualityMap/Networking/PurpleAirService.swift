import Foundation

protocol PurpleAirServiceProtocol {
    func fetchSensors(in region: BoundingBox) async throws -> [SensorReading]
}

final class PurpleAirService: PurpleAirServiceProtocol {
    private let client: HTTPClientProtocol
    private let apiKey: String

    init(client: HTTPClientProtocol = HTTPClient.shared,
         apiKey: String = Config.purpleAirAPIKey) {
        self.client = client
        self.apiKey = apiKey
    }

    func fetchSensors(in region: BoundingBox) async throws -> [SensorReading] {
        let url = try buildURL(for: region)
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")

        let (data, response) = try await client.data(for: request)

        guard let http = response as? HTTPURLResponse else { throw NetworkError.noData }
        switch http.statusCode {
        case 200:  break
        case 403:  throw NetworkError.unauthorized
        case 429:  throw NetworkError.rateLimited
        default:   throw NetworkError.httpError(statusCode: http.statusCode)
        }

        do {
            let raw = try JSONDecoder().decode(PurpleAirResponse.self, from: data)
            return SensorParser.parse(raw)
        } catch {
            throw NetworkError.decodingError(error.localizedDescription)
        }
    }

    private func buildURL(for region: BoundingBox) throws -> URL {
        var components = URLComponents(string: "https://api.purpleair.com/v1/sensors")!
        components.queryItems = [
            URLQueryItem(name: "fields",        value: "name,latitude,longitude,pm2.5_atm,pm2.5_atm_a,pm2.5_atm_b,pm2.5_24hour,temperature,humidity"),
            URLQueryItem(name: "location_type", value: "0"),
            URLQueryItem(name: "nwlat",         value: "\(region.nwLat)"),
            URLQueryItem(name: "nwlng",         value: "\(region.nwLng)"),
            URLQueryItem(name: "selat",         value: "\(region.seLat)"),
            URLQueryItem(name: "selng",         value: "\(region.seLng)"),
        ]
        guard let url = components.url else { throw NetworkError.invalidURL }
        return url
    }
}

enum SensorParser {
    static func parse(_ response: PurpleAirResponse) -> [SensorReading] {
        let fields = response.fields

        guard let iName = fields.firstIndex(of: "name"),
              let iLat  = fields.firstIndex(of: "latitude"),
              let iLng  = fields.firstIndex(of: "longitude"),
              let iPm   = fields.firstIndex(of: "pm2.5_atm"),
              let iPmA  = fields.firstIndex(of: "pm2.5_atm_a"),
              let iPmB  = fields.firstIndex(of: "pm2.5_atm_b") else {
            return []
        }

        let iPm24  = fields.firstIndex(of: "pm2.5_24hour")
        let iTemp  = fields.firstIndex(of: "temperature")
        let iHumid = fields.firstIndex(of: "humidity")

        // sensor_index is always prepended by the API even when not requested
        let iIndex = fields.firstIndex(of: "sensor_index")

        var nextId = 0

        return response.data.compactMap { row in
            guard let name = row[safe: iName]?.stringValue,
                  let lat  = row[safe: iLat]?.doubleValue,
                  let lng  = row[safe: iLng]?.doubleValue,
                  let pm   = row[safe: iPm]?.doubleValue,
                  let pmA  = row[safe: iPmA]?.doubleValue,
                  let pmB  = row[safe: iPmB]?.doubleValue else { return nil }

            // Quality check: skip if A/B channels diverge significantly
            let diff = abs(pmA - pmB)
            let avg  = (pmA + pmB) / 2.0
            if diff > 5 && avg > 0 && (diff / avg) > 0.30 { return nil }

            let sensorId: Int
            if let iIdx = iIndex, let id = row[safe: iIdx]?.intValue {
                sensorId = id
            } else {
                nextId += 1
                sensorId = nextId
            }

            return SensorReading(
                id:           sensorId,
                name:         name,
                coordinate:   .init(latitude: lat, longitude: lng),
                pm25:         pm,
                pm25_24hour:  iPm24.flatMap { row[safe: $0]?.doubleValue },
                temperature:  iTemp.flatMap  { row[safe: $0]?.intValue },
                humidity:     iHumid.flatMap { row[safe: $0]?.intValue },
                aqi:          AQICalculator.aqi(for: pm),
                aqiCategory:  AQICalculator.category(for: pm)
            )
        }
    }
}
