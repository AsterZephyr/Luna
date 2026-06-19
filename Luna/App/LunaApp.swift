import SwiftUI
import SwiftData

@main
struct LunaApp: App {
    @State private var isUnlocked = false
    @State private var isCheckingAuth = true

    var body: some Scene {
        WindowGroup {
            Group {
                if isCheckingAuth {
                    LaunchScreen()
                } else if !isUnlocked {
                    LockedView(onUnlock: { isUnlocked = true })
                } else {
                    RootView()
                }
            }
            .task {
                await checkAuth()
            }
        }
        .modelContainer(for: [UserSettings.self, Cycle.self, DailyLog.self, HabitCheck.self, FetalMovement.self, GrowthRecord.self, Medication.self, MedicationLog.self])
    }

    private func checkAuth() async {
        #if targetEnvironment(simulator)
        isUnlocked = true
        isCheckingAuth = false
        #else
        let settings = try? ModelContext(
            ModelContainer(for: UserSettings.self, Cycle.self, DailyLog.self, HabitCheck.self, FetalMovement.self, GrowthRecord.self, Medication.self, MedicationLog.self)
        ).fetch(FetchDescriptor<UserSettings>()).first

        if settings?.isPrivacyLockEnabled == true {
            isCheckingAuth = false
        } else {
            isUnlocked = true
            isCheckingAuth = false
        }
        #endif
    }
}

struct LaunchScreen: View {
    var body: some View {
        ZStack {
            LunaTheme.background.ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "moon.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(LunaTheme.gradientPrimary)
                Text("Luna")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
            }
        }
    }
}

struct LockedView: View {
    let onUnlock: () -> Void
    @State private var authError: String?

    var body: some View {
        ZStack {
            AnimatedCanvasView(animationName: "moon-phase", phase: nil)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "lock.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.white.opacity(0.9))

                Text("Luna")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("轻触解锁")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))

                if let error = authError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red.opacity(0.9))
                }

                Button(action: authenticate) {
                    Image(systemName: "faceid")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .frame(width: 64, height: 64)
                        .background(.white.opacity(0.15))
                        .clipShape(Circle())
                }

                Spacer()
            }
        }
        .onAppear { authenticate() }
    }

    private func authenticate() {
        Task {
            let success = await AuthService.shared.authenticate()
            if success {
                onUnlock()
            } else {
                authError = "认证失败，请重试"
            }
        }
    }
}

struct RootView: View {
    @Query private var settings: [UserSettings]

    var body: some View {
        if let userSettings = settings.first, userSettings.isOnboardingCompleted {
            ContentView()
        } else {
            OnboardingView()
        }
    }
}
