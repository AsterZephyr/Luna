import SwiftUI

struct PhaseIndicator: View {
    let phase: CyclePhase
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.2))
                .frame(width: size, height: size)

            Circle()
                .fill(.white.opacity(0.1))
                .frame(width: size * 0.8, height: size * 0.8)

            Image(systemName: phaseIcon)
                .font(.system(size: size * 0.35, weight: .medium))
                .foregroundColor(.white)
        }
    }

    private var phaseIcon: String {
        switch phase {
        case .menstrual: return "drop.fill"
        case .follicular: return "leaf.fill"
        case .ovulation: return "sparkles"
        case .luteal: return "moon.fill"
        }
    }
}
