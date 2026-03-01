import SwiftUI

struct AQILegendView: View {
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                    Text("AQI Legend")
                        .font(.caption.bold())
                }
                .padding(8)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
            .foregroundColor(.primary)

            if isExpanded {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(AQICategory.allCases, id: \.self) { category in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(category.color)
                                .frame(width: 14, height: 14)
                            Text(category.rawValue)
                                .font(.caption)
                        }
                    }
                }
                .padding(10)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .padding(.top, 4)
            }
        }
    }
}
