import SwiftUI

struct ContentView: View {
    @StateObject private var vm = MapViewModel()

    var body: some View {
        AirQualityMapView(vm: vm)
            .ignoresSafeArea()
    }
}
