import SwiftUI

enum LevelTheme: String, CaseIterable, Identifiable {
    case city = "City"
    case forest = "Forest"
    case subway = "Subway"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .city:
            return "城市"
        case .forest:
            return "森林"
        case .subway:
            return "地鐵"
        }
    }

    var primaryColor: Color {
        switch self {
        case .city:
            return .indigo
        case .forest:
            return .green
        case .subway:
            return .orange
        }
    }

    var secondaryColor: Color {
        switch self {
        case .city:
            return .cyan
        case .forest:
            return .mint
        case .subway:
            return .red
        }
    }

    var groundColor: Color {
        switch self {
        case .city:
            return .gray
        case .forest:
            return .brown
        case .subway:
            return .black
        }
    }

    var iconName: String {
        switch self {
        case .city:
            return "building.2.fill"
        case .forest:
            return "tree.fill"
        case .subway:
            return "tram.fill"
        }
    }
}
