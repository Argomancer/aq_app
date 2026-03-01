import SwiftUI

struct SearchBarView: View {
    @ObservedObject var vm: MapViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search US location…", text: $vm.searchQuery)
                    .onSubmit { Task { await vm.performSearch() } }
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                if !vm.searchQuery.isEmpty {
                    Button {
                        vm.searchQuery = ""
                        vm.searchResults = []
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))

            if !vm.searchResults.isEmpty {
                SearchResultsView(vm: vm)
                    .padding(.top, 4)
            }
        }
    }
}
