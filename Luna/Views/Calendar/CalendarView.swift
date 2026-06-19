import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query private var settings: [UserSettings]
    @Query private var cycles: [Cycle]
    @Query private var dailyLogs: [DailyLog]
    @State private var viewModel = CalendarViewModel()
    @State private var showPeriodActions = false

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        statusCard
                        calendarCard
                        phaseInfo
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }

                VStack {
                    Spacer()
                    periodActionButton
                        .padding(.bottom, 16)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Luna")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
            .onAppear {
                viewModel.schedulePainPrediction(cycles: cycles, logs: dailyLogs, settings: userSettings)
            }
        }
    }

    private var statusCard: some View {
        let phase = viewModel.predictionEngine.currentPhase(for: Date(), cycles: cycles, settings: userSettings)
        let daysLeft = viewModel.predictionEngine.daysUntilNextPeriod(cycles: cycles, settings: userSettings)

        return ZStack {
            AnimatedCanvasView(animationName: "phase-particles", phase: phase)
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 20))

            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(phaseTitle(phase))
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text(phaseSubtitle(phase, daysLeft: daysLeft))
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.85))
                    }

                    Spacer()

                    PhaseIndicator(phase: phase, size: 64)
                }
            }
            .padding(20)
        }
        .frame(height: 120)
        .background(LunaTheme.phaseGradient(phase))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: LunaTheme.phaseColor(phase).opacity(0.3), radius: 12, y: 6)
    }

    private var calendarCard: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: { viewModel.previousMonth() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(LunaTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(LunaTheme.border)
                        .clipShape(Circle())
                }

                Spacer()

                Text(viewModel.monthTitle)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)

                Spacer()

                Button(action: { viewModel.nextMonth() }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(LunaTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(LunaTheme.border)
                        .clipShape(Circle())
                }
            }

            weekdayHeader

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(Array(viewModel.daysInMonth.enumerated()), id: \.offset) { _, date in
                    if let date {
                        DayCell(
                            date: date,
                            isToday: viewModel.isToday(date),
                            isSelected: viewModel.isSelected(date),
                            isPeriod: viewModel.isPeriodDay(date, cycles: cycles, settings: userSettings),
                            phase: viewModel.dayStatus(for: date, cycles: cycles, settings: userSettings)
                        )
                        .onTapGesture {
                            viewModel.selectedDate = date
                        }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }

    private var weekdayHeader: some View {
        let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
        return HStack {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(LunaTheme.textTertiary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var phaseInfo: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                phaseLabel(color: LunaTheme.periodRed, text: "经期")
                phaseLabel(color: LunaTheme.safeGreen, text: "安全期")
                phaseLabel(color: LunaTheme.ovulationPurple, text: "排卵期")
                phaseLabel(color: LunaTheme.fertileOrange, text: "黄体期")
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func phaseLabel(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.textSecondary)
        }
    }

    private var periodActionButton: some View {
        PeriodButton(cycles: cycles)
    }

    private func phaseTitle(_ phase: CyclePhase) -> String {
        switch phase {
        case .menstrual: return "经期中"
        case .follicular: return "安全期"
        case .ovulation: return "排卵期"
        case .luteal: return "黄体期"
        }
    }

    private func phaseSubtitle(_ phase: CyclePhase, daysLeft: Int?) -> String {
        if phase == .menstrual {
            return "注意保暖，好好休息"
        }
        if let days = daysLeft, days > 0 {
            return "距离下次经期还有 \(days) 天"
        }
        return "保持健康生活习惯"
    }
}
