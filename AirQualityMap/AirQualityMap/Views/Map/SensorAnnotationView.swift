import SwiftUI

struct SensorAnnotationView: View {
    let sensor: SensorReading

    var body: some View {
        ZStack {
            Circle()
                .fill(sensor.aqiCategory.color)
                .frame(width: 36, height: 36)
                .shadow(radius: 2)
            Text("\(sensor.aqi)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(sensor.aqiCategory.textColor)
        }
    }
}
