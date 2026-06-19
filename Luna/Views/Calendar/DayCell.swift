import SwiftUI

struct DayCell: View {
    let date: Date
    let isToday: Bool
    let isSelected: Bool
    let isPeriod: Bool
    let phase: CyclePhase

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private var isFutureDate: Bool {
        date > Date()
    }

    var body: some View {
        ZStack {
            if isSelected {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LunaTheme.primary.opacity(0.15))
                    .transition(.scale.combined(with: .opacity))
            }

            if isPeriod {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LunaTheme.periodRed.opacity(isFutureDate ? 0.15 : 0.25))
            }

            VStack(spacing: 2) {
                Text(dayNumber)
                    .font(.system(size: 15, weight: isToday ? .bold : .regular, design: .rounded))
                    .foregroundColor(textColor)

                if isPeriod || phase == .ovulation {
                    Circle()
                        .fill(dotColor)
                        .frame(width: 5, height: 5)
                } else {
                    Color.clear.frame(width: 5, height: 5)
                }
            }
        }
        .frame(height: 44)
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
        .overlay {
            if isToday {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(LunaTheme.primary, lineWidth: 1.5)
            }
        }
    }

    private var textColor: Color {
        if isPeriod && !isFutureDate {
            return LunaTheme.periodRed
        }
        if isToday {
            return LunaTheme.primary
        }
        return LunaTheme.textPrimary
    }

    private var dotColor: Color {
        if isPeriod {
            return LunaTheme.periodRed
        }
        return LunaTheme.ovulationPurple
    }
}
