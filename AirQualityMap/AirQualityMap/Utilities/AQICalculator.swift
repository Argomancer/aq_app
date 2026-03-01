enum AQICalculator {

    private struct Breakpoint {
        let pmLo, pmHi: Double
        let aqiLo, aqiHi: Int
        let category: AQICategory
    }

    private static let breakpoints: [Breakpoint] = [
        Breakpoint(pmLo:   0.0, pmHi:  12.0, aqiLo:   0, aqiHi:  50, category: .good),
        Breakpoint(pmLo:  12.1, pmHi:  35.4, aqiLo:  51, aqiHi: 100, category: .moderate),
        Breakpoint(pmLo:  35.5, pmHi:  55.4, aqiLo: 101, aqiHi: 150, category: .sensitiveGroups),
        Breakpoint(pmLo:  55.5, pmHi: 150.4, aqiLo: 151, aqiHi: 200, category: .unhealthy),
        Breakpoint(pmLo: 150.5, pmHi: 250.4, aqiLo: 201, aqiHi: 300, category: .veryUnhealthy),
        Breakpoint(pmLo: 250.5, pmHi: 500.4, aqiLo: 301, aqiHi: 500, category: .hazardous),
    ]

    static func aqi(for pm25: Double) -> Int {
        guard pm25 >= 0 else { return 0 }
        let pm = min(pm25, 500.4)
        guard let bp = breakpoints.first(where: { pm >= $0.pmLo && pm <= $0.pmHi }) else {
            return 500
        }
        let ratio = Double(bp.aqiHi - bp.aqiLo) / (bp.pmHi - bp.pmLo)
        return Int((ratio * (pm - bp.pmLo) + Double(bp.aqiLo)).rounded())
    }

    static func category(for pm25: Double) -> AQICategory {
        let pm = min(max(pm25, 0), 500.4)
        return breakpoints.first(where: { pm >= $0.pmLo && pm <= $0.pmHi })?.category ?? .hazardous
    }
}
