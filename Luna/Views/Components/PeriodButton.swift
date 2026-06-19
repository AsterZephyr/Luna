import SwiftUI
import SwiftData
import UIKit

struct PeriodButton: View {
    @Environment(\.modelContext) private var modelContext
    let cycles: [Cycle]
    @State private var isPressed = false

    private var hasActiveCycle: Bool {
        cycles.contains { $0.isActive }
    }

    var body: some View {
        Button(action: togglePeriod) {
            HStack(spacing: 10) {
                Image(systemName: hasActiveCycle ? "checkmark.circle.fill" : "drop.fill")
                    .font(.system(size: 18))
                    .symbolEffect(.bounce, value: isPressed)
                Text(hasActiveCycle ? "经期结束" : "经期开始")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(
                hasActiveCycle
                    ? AnyShapeStyle(LinearGradient(colors: [Color(hex: "22C55E"), Color(hex: "16A34A")], startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(LunaTheme.gradientPrimary)
            )
            .clipShape(Capsule())
            .shadow(color: (hasActiveCycle ? Color(hex: "22C55E") : LunaTheme.primary).opacity(0.4), radius: 10, y: 5)
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isPressed)
        }
    }

    private func togglePeriod() {
        isPressed = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { isPressed = false }

        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()

        if let activeCycle = cycles.first(where: { $0.isActive }) {
            activeCycle.endDate = Date()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            let newCycle = Cycle(startDate: Date())
            modelContext.insert(newCycle)
        }
    }
}
