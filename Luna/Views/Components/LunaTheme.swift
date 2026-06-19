import SwiftUI
import UIKit

enum LunaTheme {
    static let primary = Color(hex: "FF6B6B")
    static let periodRed = Color(hex: "EF4444")
    static let safeGreen = Color(hex: "22C55E")
    static let ovulationPurple = Color(hex: "A855F7")
    static let fertileOrange = Color(hex: "F97316")

    static let background = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(red: 0.08, green: 0.06, blue: 0.1, alpha: 1) : UIColor(hex8: 0xFFF5F5FF)
    })
    static let cardBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(red: 0.12, green: 0.1, blue: 0.15, alpha: 1) : .white
    })
    static let textPrimary = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? .white : UIColor(hex8: 0x1F2937FF)
    })
    static let textSecondary = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.7, alpha: 1) : UIColor(hex8: 0x6B7280FF)
    })
    static let textTertiary = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.5, alpha: 1) : UIColor(hex8: 0x9CA3AFFF)
    })
    static let border = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.2, alpha: 1) : UIColor(hex8: 0xF3F4F6FF)
    })

    static let gradientPrimary = LinearGradient(
        colors: [Color(hex: "FF6B6B"), Color(hex: "FF8E8E")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let gradientCalm = LinearGradient(
        colors: [Color(hex: "FFF5F5"), Color(hex: "FEF3F2")],
        startPoint: .top,
        endPoint: .bottom
    )

    static func phaseColor(_ phase: CyclePhase) -> Color {
        switch phase {
        case .menstrual: return periodRed
        case .follicular: return safeGreen
        case .ovulation: return ovulationPurple
        case .luteal: return fertileOrange
        }
    }

    static func phaseGradient(_ phase: CyclePhase) -> LinearGradient {
        let color = phaseColor(phase)
        return LinearGradient(
            colors: [color, color.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let warmBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.12, green: 0.06, blue: 0.06, alpha: 1)
            : UIColor(hex8: 0xFFF0EAFF)
    })

    static let warmCardBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.15, green: 0.08, blue: 0.08, alpha: 1)
            : UIColor(hex8: 0xFFFAF5FF)
    })
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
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

extension UIColor {
    convenience init(hex8: UInt32) {
        let r = CGFloat((hex8 >> 24) & 0xFF) / 255
        let g = CGFloat((hex8 >> 16) & 0xFF) / 255
        let b = CGFloat((hex8 >> 8) & 0xFF) / 255
        let a = CGFloat(hex8 & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}
