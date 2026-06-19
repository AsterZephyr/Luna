import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var step = 0
    @State private var cycleLength: Double = 28
    @State private var periodLength: Double = 5
    @State private var lastPeriodDate = Date()

    var body: some View {
        ZStack {
            LunaTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                progressBar

                TabView(selection: $step) {
                    welcomeStep.tag(0)
                    cycleLengthStep.tag(1)
                    periodLengthStep.tag(2)
                    lastPeriodStep.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: step)
            }
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(LunaTheme.border)
                    .frame(height: 4)
                Capsule()
                    .fill(LunaTheme.gradientPrimary)
                    .frame(width: geo.size.width * CGFloat(step + 1) / 4, height: 4)
            }
        }
        .frame(height: 4)
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private var welcomeStep: some View {
        ZStack {
            AnimatedCanvasView(animationName: "moon-phase", phase: nil)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 12) {
                    Text("Luna")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text("你的私密健康助手")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))

                    Text("所有数据仅存储在本地，绝不上传")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.top, 4)
                }

                Spacer()

                nextButton("开始设置") { step = 1 }
                    .padding(.bottom, 48)
            }
            .padding(.horizontal, 24)
        }
    }

    private var cycleLengthStep: some View {
        VStack(spacing: 32) {
            Spacer()

            stepHeader(
                icon: "arrow.triangle.2.circlepath",
                title: "月经周期",
                subtitle: "从一次月经第一天到下次月经第一天的天数"
            )

            VStack(spacing: 16) {
                Text("\(Int(cycleLength))")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.primary)
                Text("天")
                    .font(.title3)
                    .foregroundColor(LunaTheme.textSecondary)

                Slider(value: $cycleLength, in: 20...40, step: 1)
                    .tint(LunaTheme.primary)
                    .padding(.horizontal)

                Text("正常范围 21-35 天，平均 28 天")
                    .font(.caption)
                    .foregroundColor(LunaTheme.textTertiary)
            }

            Spacer()

            nextButton("下一步") { step = 2 }
                .padding(.bottom, 48)
        }
        .padding(.horizontal, 24)
    }

    private var periodLengthStep: some View {
        VStack(spacing: 32) {
            Spacer()

            stepHeader(
                icon: "drop.fill",
                title: "经期天数",
                subtitle: "每次月经持续的天数"
            )

            VStack(spacing: 16) {
                Text("\(Int(periodLength))")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.periodRed)
                Text("天")
                    .font(.title3)
                    .foregroundColor(LunaTheme.textSecondary)

                Slider(value: $periodLength, in: 2...10, step: 1)
                    .tint(LunaTheme.periodRed)
                    .padding(.horizontal)

                Text("正常范围 3-7 天，平均 5 天")
                    .font(.caption)
                    .foregroundColor(LunaTheme.textTertiary)
            }

            Spacer()

            nextButton("下一步") { step = 3 }
                .padding(.bottom, 48)
        }
        .padding(.horizontal, 24)
    }

    private var lastPeriodStep: some View {
        VStack(spacing: 32) {
            Spacer()

            stepHeader(
                icon: "calendar.badge.clock",
                title: "上次经期",
                subtitle: "选择最近一次月经的开始日期"
            )

            DatePicker(
                "开始日期",
                selection: $lastPeriodDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(LunaTheme.primary)
            .padding()
            .background(LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 4)

            Spacer()

            nextButton("完成") { completeOnboarding() }
                .padding(.bottom, 48)
        }
        .padding(.horizontal, 24)
    }

    private func stepHeader(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(LunaTheme.gradientPrimary)

            Text(title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(LunaTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private func nextButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(LunaTheme.gradientPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: LunaTheme.primary.opacity(0.3), radius: 8, y: 4)
        }
    }

    private func completeOnboarding() {
        let settings = UserSettings(
            currentMode: .period,
            cycleLength: Int(cycleLength),
            periodLength: Int(periodLength),
            lastPeriodStart: lastPeriodDate
        )
        settings.isOnboardingCompleted = true
        modelContext.insert(settings)

        let firstCycle = Cycle(startDate: lastPeriodDate)
        modelContext.insert(firstCycle)

        Task {
            _ = await NotificationService.shared.requestPermission()
        }
    }
}
