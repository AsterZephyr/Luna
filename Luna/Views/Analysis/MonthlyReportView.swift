import SwiftUI
import SwiftData
import Charts

struct MonthlyReportView: View {
    @Query private var cycles: [Cycle]
    @Query private var logs: [DailyLog]
    @Query private var habitChecks: [HabitCheck]
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var thisMonthLogs: [DailyLog] {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: Date()))!
        return logs.filter { $0.date >= start }
    }

    private var thisMonthHabits: [HabitCheck] {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: Date()))!
        return habitChecks.filter { $0.date >= start && $0.completed }
    }

    private var avgPain: Double {
        let pains = thisMonthLogs.compactMap(\.painLevel).filter { $0 > 0 }
        guard !pains.isEmpty else { return 0 }
        return Double(pains.reduce(0, +)) / Double(pains.count)
    }

    private var weightChange: Double? {
        let weights = thisMonthLogs.compactMap(\.weight).sorted()
        guard weights.count >= 2 else { return nil }
        return weights.last! - weights.first!
    }

    private var habitCompletionRate: Double {
        let cal = Calendar.current
        let daysInMonth = cal.component(.day, from: Date())
        let totalPossible = daysInMonth * HabitType.allCases.count
        guard totalPossible > 0 else { return 0 }
        return Double(thisMonthHabits.count) / Double(totalPossible)
    }

    private var recordedDays: Int {
        let uniqueDays = Set(thisMonthLogs.map { Calendar.current.startOfDay(for: $0.date) })
        return uniqueDays.count
    }

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月"
        return formatter.string(from: Date())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        headerCard
                        statsCards
                        painTrendCard
                        habitCard
                        insightCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("\(monthName)健康报告")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.doc.horizontal.fill")
                .font(.system(size: 36))
                .foregroundStyle(LunaTheme.gradientPrimary)

            Text("本月健康总览")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Text("已记录 \(recordedDays) 天")
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var statsCards: some View {
        HStack(spacing: 12) {
            statMini(
                icon: "waveform.path.ecg",
                value: "\(userSettings.cycleLength)",
                unit: "天",
                label: "周期",
                color: LunaTheme.primary
            )
            statMini(
                icon: "bolt.fill",
                value: avgPain == 0 ? "-" : String(format: "%.1f", avgPain),
                unit: "/10",
                label: "疼痛",
                color: avgPain > 5 ? LunaTheme.periodRed : LunaTheme.safeGreen
            )
            statMini(
                icon: "scalemass",
                value: weightChange.map { String(format: "%+.1f", $0) } ?? "-",
                unit: "kg",
                label: "体重",
                color: LunaTheme.ovulationPurple
            )
        }
    }

    private func statMini(icon: String, value: String, unit: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                Text(unit)
                    .font(.system(size: 11))
                    .foregroundColor(LunaTheme.textTertiary)
            }

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var painTrendCard: some View {
        let painData = thisMonthLogs
            .filter { $0.painLevel != nil && $0.painLevel! > 0 }
            .sorted { $0.date < $1.date }

        return VStack(alignment: .leading, spacing: 12) {
            Text("疼痛趋势")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            if painData.isEmpty {
                Text("本月无疼痛记录")
                    .font(.system(size: 13))
                    .foregroundColor(LunaTheme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                Chart(painData, id: \.date) { log in
                    LineMark(
                        x: .value("日期", log.date),
                        y: .value("疼痛", log.painLevel ?? 0)
                    )
                    .foregroundStyle(LunaTheme.periodRed)
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("日期", log.date),
                        y: .value("疼痛", log.painLevel ?? 0)
                    )
                    .foregroundStyle(LunaTheme.periodRed)
                    .symbolSize(30)
                }
                .chartYScale(domain: 0...10)
                .chartYAxis {
                    AxisMarks(values: [0, 5, 10])
                }
                .frame(height: 120)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var habitCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("习惯完成率")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                Spacer()
                Text("\(Int(habitCompletionRate * 100))%")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(habitCompletionRate > 0.7 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(LunaTheme.border)
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 5)
                        .fill(habitCompletionRate > 0.7 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
                        .frame(width: geo.size.width * habitCompletionRate, height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var insightCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.fertileOrange)
                Text("本月洞察")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(generateInsights(), id: \.self) { insight in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(LunaTheme.primary)
                            .frame(width: 5, height: 5)
                            .padding(.top, 6)
                        Text(insight)
                            .font(.system(size: 13))
                            .foregroundColor(LunaTheme.textSecondary)
                    }
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func generateInsights() -> [String] {
        var insights: [String] = []

        if avgPain > 6 {
            insights.append("本月平均疼痛较高(\(String(format: "%.1f", avgPain))/10)，建议咨询医生")
        } else if avgPain > 0 && avgPain <= 3 {
            insights.append("本月疼痛管理良好，继续保持")
        }

        if let change = weightChange {
            if abs(change) < 0.5 {
                insights.append("体重稳定，波动在 0.5kg 以内")
            } else if change > 0 {
                insights.append("体重增加 \(String(format: "%.1f", change))kg，注意饮食")
            } else {
                insights.append("体重减少 \(String(format: "%.1f", abs(change)))kg")
            }
        }

        if habitCompletionRate > 0.8 {
            insights.append("习惯打卡优秀! 完成率 \(Int(habitCompletionRate * 100))%")
        } else if habitCompletionRate < 0.3 && recordedDays > 7 {
            insights.append("习惯打卡较少，试试设置提醒")
        }

        if recordedDays < 10 {
            insights.append("记录天数偏少，每日记录有助于更准确的预测")
        }

        if insights.isEmpty {
            insights.append("坚持记录，数据越多预测越准确")
        }

        return insights
    }
}
