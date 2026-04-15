import Foundation
import SwiftUI

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case easy    = "Easy"
    case medium  = "Medium"
    case hard    = "Hard"
    case expert  = "Expert"

    var id: String { rawValue }

    /// Number of cells revealed (given) for a 16x16 grid (256 total cells)
    var givenCellCount: Int {
        switch self {
        case .easy:   return 160   // ~62% filled
        case .medium: return 128   // ~50% filled
        case .hard:   return 96    // ~37% filled
        case .expert: return 72    // ~28% filled
        }
    }

    var color: Color {
        switch self {
        case .easy:   return Color(hex: "#4CAF50")
        case .medium: return Color(hex: "#2196F3")
        case .hard:   return Color(hex: "#FF9800")
        case .expert: return Color(hex: "#F44336")
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .easy:
            return [Color(hex: "#43A047"), Color(hex: "#1B5E20")]
        case .medium:
            return [Color(hex: "#1E88E5"), Color(hex: "#0D47A1")]
        case .hard:
            return [Color(hex: "#FB8C00"), Color(hex: "#E65100")]
        case .expert:
            return [Color(hex: "#E53935"), Color(hex: "#B71C1C")]
        }
    }

    var description: String {
        switch self {
        case .easy:   return "Great for beginners"
        case .medium: return "A balanced challenge"
        case .hard:   return "For experienced players"
        case .expert: return "Ultimate challenge"
        }
    }

    var iconName: String {
        switch self {
        case .easy:   return "sun.min.fill"
        case .medium: return "cloud.sun.fill"
        case .hard:   return "bolt.fill"
        case .expert: return "flame.fill"
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
