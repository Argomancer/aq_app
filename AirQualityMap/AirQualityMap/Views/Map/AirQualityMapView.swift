import SwiftUI
import MapKit

struct AirQualityMapView: View {
    @ObservedObject var vm: MapViewModel

    var body: some View {
        Map(position: $vm.cameraPosition) {
            ForEach(vm.sensors) { sensor in
                Annotation(sensor.name, coordinate: sensor.coordinate) {
                    SensorAnnotationView(sensor: sensor)
                        .onTapGesture {
                            vm.selectedSensor = sensor
                        }
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard)
        .onMapCameraChange(frequency: .onEnd) { context in
            vm.onRegionChanged(context.region)
        }
        .overlay(alignment: .top) {
            VStack(spacing: 0) {
                SearchBarView(vm: vm)
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                if vm.isLoading {
                    LoadingOverlayView()
                }
            }
        }
        .overlay(alignment: .bottomLeading) {
            AQILegendView()
                .padding(12)
                .padding(.bottom, 20)
        }
        .sheet(item: $vm.selectedSensor) { sensor in
            SensorDetailSheet(sensor: sensor)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .alert("Network Error", isPresented: Binding(
            get: { vm.error != nil },
            set: { if !$0 { vm.dismissError() } }
        )) {
            Button("OK") { vm.dismissError() }
        } message: {
            Text(errorMessage(vm.error))
        }
    }

    private func errorMessage(_ error: NetworkError?) -> String {
        switch error {
        case .unauthorized:           return "Invalid API key. Check your Purple Air credentials."
        case .rateLimited:            return "Rate limit reached. Please wait a moment."
        case .httpError(let code):    return "Server error (\(code)). Try again later."
        case .noData, .invalidURL:    return "Could not reach the server. Check your connection."
        case .decodingError(let msg): return "Unexpected response format: \(msg)"
        case .none:                   return ""
        }
    }
}
