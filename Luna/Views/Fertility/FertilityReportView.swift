import SwiftUI
import SwiftData
import Charts

struct FertilityReportView: View {
    @Query private var cycles: [Cycle]
    @Query private var logs: [DailyLog]
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var completedCycles: [Cycle] {
        cycles.filter { $0.endDate != nil }.sorted { $0.startDate < $1.startDate }
    }

    private var averageCycleLength: Double {
        let lengths = completedCycles.compactMap(\.cycleLength)
        guard !lengths.isEmpty else { return Double(userSettings.cycleLength) }
        return Double(lengths.reduce(0, +)) / Double(lengths.count)
    }

    private var cycleRegularity: (score: Int, label: String) {
        guard completedCycles.count >= 3 else { return (0, "数据不足") }
        let lengths = completedCycles.suffix(6).compactMap(\.cycleLength)
        guard !lengths.isEmpty else { return (0, "数据不足") }
        let avg = Double(lengths.reduce(0, +)) / Double(lengths.count)
        let variance = lengths.map { pow(Double($0) - avg, 2) }.reduce(0, +) / Double(lengths.count)
        let stddev = sqrt(variance)
        let score = max(0, min(100, Int(100.0 - stddev * 10)))
        let label: String
        switch score {
        case 80...100: label = "非常规律"
        case 60..<80: label = "较为规律"
        case 40..<60: label = "波动较大"
        default: label = "不太规律"
        }
        return (score, label)
    }

    private var predictedFertileWindow: (start: Date, end: Date, ovulation: Date)? {
        let engine = PredictionEngine()
        guard let result = engine.predict(from: completedCycles, settings: userSettings) else { return nil }
        return (start: result.fertileWindowStart, end: result.fertileWindowEnd, ovulation: result.ovulationDate)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        overviewCard
                        fertileWindowCard
                        cycleLengthComparisonCard
                        timingSuggestionsCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("备孕报告")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var overviewCard: some View {
        VStack(spacing: 16) {
            HStack(spacing: 0) {
                reportStat(
                    value: String(format: "%.1f", averageCycleLength),
                    label: "平均周期",
                    color: LunaTheme.primary
                )
                Divider().frame(height: 40)
                reportStat(
                    value: "\(cycleRegularity.score)",
                    label: "规律性",
                    color: LunaTheme.safeGreen
                )
                Divider().frame(height: 40)
                reportStat(
                    value: "\(completedCycles.count)",
                    label: "记录周期",
                    color: LunaTheme.ovulationPurple
                )
            }

            Text(cycleRegularity.label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(LunaTheme.safeGreen)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(LunaTheme.safeGreen.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func reportStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var fertileWindowCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(LunaTheme.ovulationPurple)
                Text("预测排卵窗口")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
            }

            if let window = predictedFertileWindow {
                let formatter = DateFormatter()
                let _ = formatter.dateFormat = "M/d"

                VStack(spacing: 8) {
                    infoRow(label: "排卵日", value: formatDate(window.ovulation), color: LunaTheme.ovulationPurple)
                    infoRow(label: "易孕期", value: "\(formatDate(window.start)) - \(formatDate(window.end))", color: LunaTheme.fertileOrange)
                    infoRow(label: "最佳同房", value: "\(formatDate(Calendar.current.date(byAdding: .day, value: -1, to: window.ovulation)!)) - \(formatDate(window.ovulation))", color: LunaTheme.primary)
                }
            } else {
                Text("记录更多周期数据以获取准确预测")
                    .font(.system(size: 13))
                    .foregroundColor(LunaTheme.textTertiary)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func infoRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(LunaTheme.textPrimary)
        }
    }

    private var cycleLengthComparisonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("周期对比")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            if completedCycles.count >= 2 {
                Chart {
                    ForEach(Array(completedCycles.suffix(6).enumerated()), id: \.offset) { index, cycle in
                        if let length = cycle.cycleLength {
                            BarMark(
                                x: .value("周期", "C\(index + 1)"),
                                y: .value("天", length)
                            )
                            .foregroundStyle(LunaTheme.ovulationPurple.opacity(0.7))
                            .cornerRadius(4)
                        }
                    }

                    RuleMark(y: .value("平均", averageCycleLength))
                        .foregroundStyle(LunaTheme.primary)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
                .frame(height: 140)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
            } else {
                Text("需要至少 2 个周期数据")
                    .font(.system(size: 13))
                    .foregroundColor(LunaTheme.textTertiary)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var timingSuggestionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(LunaTheme.fertileOrange)
                Text("备孕建议")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
            }

            VStack(alignment: .leading, spacing: 8) {
                tipRow("排卵前 1-2 天同房受孕概率最高")
                tipRow("每天记录基础体温，观察双相变化")
                tipRow("注意白带变化，蛋清状分泌物是排卵信号")
                tipRow("保持规律作息和均衡饮食")
                tipRow("适量补充叶酸（每日 0.4mg）")
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func tipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.safeGreen)
                .padding(.top, 2)
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}
