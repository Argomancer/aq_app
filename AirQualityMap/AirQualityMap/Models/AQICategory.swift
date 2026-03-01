import SwiftUI

enum AQICategory: String, CaseIterable {
    case good               = "Good"
    case moderate           = "Moderate"
    case sensitiveGroups    = "Unhealthy for Sensitive Groups"
    case unhealthy          = "Unhealthy"
    case veryUnhealthy      = "Very Unhealthy"
    case hazardous          = "Hazardous"

    var color: Color {
        switch self {
        case .good:            return Color(red: 0.0, green: 0.6, blue: 0.0)
        case .moderate:        return Color(red: 1.0, green: 0.85, blue: 0.0)
        case .sensitiveGroups: return Color(red: 1.0, green: 0.55, blue: 0.0)
        case .unhealthy:       return Color.red
        case .veryUnhealthy:   return Color(red: 0.5, green: 0.0, blue: 0.5)
        case .hazardous:       return Color(red: 0.5, green: 0.0, blue: 0.0)
        }
    }

    var textColor: Color {
        self == .moderate ? .black : .white
    }
}
