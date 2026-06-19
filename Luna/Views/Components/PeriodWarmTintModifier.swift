import SwiftUI
import SwiftData

struct PeriodWarmTintModifier: ViewModifier {
    let isPeriodDay: Bool

    func body(content: Content) -> some View {
        content
            .tint(isPeriodDay ? LunaTheme.periodRed : LunaTheme.primary)
            .overlay {
                if isPeriodDay {
                    LunaTheme.warmBackground
                        .opacity(0.03)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
            }
    }
}

extension View {
    func periodWarmTint(isPeriodDay: Bool) -> some View {
        modifier(PeriodWarmTintModifier(isPeriodDay: isPeriodDay))
    }
}
