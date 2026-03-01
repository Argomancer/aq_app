import SwiftUI
import MapKit

struct SearchResultsView: View {
    @ObservedObject var vm: MapViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(vm.searchResults.prefix(5), id: \.self) { item in
                Button {
                    vm.selectSearchResult(item)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name ?? "Unknown")
                            .font(.body)
                            .foregroundColor(.primary)
                        if let subtitle = item.placemark.title {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if item !== vm.searchResults.prefix(5).last {
                    Divider().padding(.leading, 12)
                }
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
