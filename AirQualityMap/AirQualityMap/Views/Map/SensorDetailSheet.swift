import SwiftUI

struct SensorDetailSheet: View {
    let sensor: SensorReading

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 10) {
                Circle()
                    .fill(sensor.aqiCategory.color)
                    .frame(width: 22, height: 22)
                Text(sensor.name)
                    .font(.title2.bold())
                    .lineLimit(2)
            }

            VStack(spacing: 12) {
                row(label: "AQI", value: "\(sensor.aqi) — \(sensor.aqiCategory.rawValue)")
                row(label: "PM2.5 (now)", value: String(format: "%.1f µg/m³", sensor.pm25))

                if let pm24 = sensor.pm25_24hour {
                    row(label: "PM2.5 (24h avg)", value: String(format: "%.1f µg/m³", pm24))
                }
                if let temp = sensor.temperature {
                    let celsius = (Double(temp) - 32) * 5 / 9
                    row(label: "Temperature", value: String(format: "%d°F / %.0f°C", temp, celsius))
                }
                if let humidity = sensor.humidity {
                    row(label: "Humidity", value: "\(humidity)%")
                }
            }

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
                .frame(minWidth: 130, alignment: .leading)
            Text(value)
                .fontWeight(.medium)
            Spacer()
        }
        .font(.body)
    }
}
