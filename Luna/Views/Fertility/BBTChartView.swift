import SwiftUI
import SwiftData
import Charts

struct BBTChartView: View {
    @Query private var logs: [DailyLog]
    @Query private var cycles: [Cycle]
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var temperatureLogs: [DailyLog] {
        logs.filter { $0.temperature != nil }
            .sorted { $0.date < $1.date }
    }

    private var recentLogs: [DailyLog] {
        Array(temperatureLogs.suffix(30))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        if recentLogs.count >= 3 {
                            chartCard
                            statsCard
                        } else {
                            EmptyStateView(
                                icon: "thermometer.medium",
                                title: "体温数据不足",
                                subtitle: "每日记录基础体温\n累积 3 天以上即可查看曲线"
                            )
                        }
                        tipsCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("基础体温")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("体温曲线")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Chart {
                ForEach(recentLogs, id: \.date) { log in
                    if let temp = log.temperature {
                        LineMark(
                            x: .value("日期", log.date),
                            y: .value("体温", temp)
                        )
                        .foregroundStyle(LunaTheme.ovulationPurple)
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("日期", log.date),
                            y: .value("体温", temp)
                        )
                        .foregroundStyle(LunaTheme.ovulationPurple)
                        .symbolSize(24)
                    }
                }

                if let avg = averageTemperature {
                    RuleMark(y: .value("平均", avg))
                        .foregroundStyle(LunaTheme.textTertiary)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .annotation(position: .trailing, alignment: .leading) {
                            Text(String(format: "%.2f", avg))
                                .font(.system(size: 10))
                                .foregroundColor(LunaTheme.textTertiary)
                        }
                }
            }
            .frame(height: 200)
            .chartYScale(domain: temperatureRange)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 5)) { value in
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(dayLabel(date))
                                .font(.system(size: 10))
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var statsCard: some View {
        HStack(spacing: 0) {
            statItem(value: String(format: "%.2f", averageTemperature ?? 0), label: "平均体温", color: LunaTheme.ovulationPurple)
            Divider().frame(height: 40)
            statItem(value: String(format: "%.2f", maxTemp), label: "最高", color: LunaTheme.periodRed)
            Divider().frame(height: 40)
            statItem(value: String(format: "%.2f", minTemp), label: "最低", color: LunaTheme.safeGreen)
        }
        .padding(.vertical, 16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func statItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.fertileOrange)
                Text("温馨提示")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(LunaTheme.textPrimary)
            }
            Text("每天早晨醒来、未活动前测量口腔温度。排卵后体温通常上升 0.3-0.5 度，持续至下次经期前。")
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
                .lineSpacing(4)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var averageTemperature: Double? {
        let temps = recentLogs.compactMap(\.temperature)
        guard !temps.isEmpty else { return nil }
        return temps.reduce(0, +) / Double(temps.count)
    }

    private var maxTemp: Double {
        recentLogs.compactMap(\.temperature).max() ?? 0
    }

    private var minTemp: Double {
        recentLogs.compactMap(\.temperature).min() ?? 0
    }

    private var temperatureRange: ClosedRange<Double> {
        let temps = recentLogs.compactMap(\.temperature)
        guard let min = temps.min(), let max = temps.max() else { return 36.0...37.5 }
        return (min - 0.2)...(max + 0.2)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}
