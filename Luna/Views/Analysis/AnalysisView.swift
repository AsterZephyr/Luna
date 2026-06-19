import SwiftUI
import SwiftData
import Charts

struct AnalysisView: View {
    @Query private var cycles: [Cycle]
    @Query private var logs: [DailyLog]
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var completedCycles: [Cycle] {
        cycles.filter { $0.endDate != nil }.sorted { $0.startDate < $1.startDate }
    }

    private var regularityScore: Int {
        guard completedCycles.count >= 3 else { return 0 }
        let lengths = completedCycles.suffix(6).compactMap(\.cycleLength)
        guard !lengths.isEmpty else { return 0 }
        let avg = Double(lengths.reduce(0, +)) / Double(lengths.count)
        let variance = lengths.map { pow(Double($0) - avg, 2) }.reduce(0, +) / Double(lengths.count)
        let stddev = sqrt(variance)
        return max(0, min(100, Int(100.0 - stddev * 10)))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        monthlyReportLink
                        summaryCard
                        if completedCycles.count >= 3 {
                            regularityCard
                        }
                        if completedCycles.count >= 2 {
                            cycleLengthChart
                        } else {
                            EmptyStateView(
                                icon: "chart.bar.fill",
                                title: "数据不足",
                                subtitle: "记录至少 2 个完整周期后\n即可查看周期趋势分析"
                            )
                        }
                        temperatureChart
                        weightChart
                        symptomFrequencyCard
                        moodDistribution
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("周期分析")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var monthlyReportLink: some View {
        NavigationLink(destination: MonthlyReportView()) {
            HStack(spacing: 12) {
                Image(systemName: "chart.bar.doc.horizontal.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(LunaTheme.gradientPrimary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("本月健康报告")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(LunaTheme.textPrimary)
                    Text("周期、疼痛、体重、习惯综合分析")
                        .font(.system(size: 12))
                        .foregroundColor(LunaTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(LunaTheme.textTertiary)
            }
            .padding(16)
            .background(LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }

    private var summaryCard: some View {
        HStack(spacing: 0) {
            statItem(value: "\(userSettings.cycleLength)", label: "周期天数", color: LunaTheme.primary)
            Divider().frame(height: 40)
            statItem(value: "\(userSettings.periodLength)", label: "经期天数", color: LunaTheme.periodRed)
            Divider().frame(height: 40)
            statItem(value: "\(completedCycles.count)", label: "已记录", color: LunaTheme.ovulationPurple)
        }
        .padding(.vertical, 20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func statItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var regularityCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("周期规律性")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                Spacer()
                Text(regularityLabel)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(regularityColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(regularityColor.opacity(0.1))
                    .clipShape(Capsule())
            }

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(LunaTheme.border)
                    .frame(height: 10)
                RoundedRectangle(cornerRadius: 6)
                    .fill(regularityColor)
                    .frame(width: CGFloat(regularityScore) / 100.0 * UIScreen.main.bounds.width * 0.75, height: 10)
            }

            Text("\(regularityScore) / 100")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(regularityColor)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var regularityLabel: String {
        switch regularityScore {
        case 80...100: return "很规律"
        case 60..<80: return "较规律"
        case 40..<60: return "一般"
        default: return "不规律"
        }
    }

    private var regularityColor: Color {
        switch regularityScore {
        case 80...100: return LunaTheme.safeGreen
        case 60..<80: return LunaTheme.fertileOrange
        default: return LunaTheme.periodRed
        }
    }

    private var cycleLengthChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("周期长度趋势")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Chart {
                ForEach(Array(completedCycles.suffix(6).enumerated()), id: \.offset) { index, cycle in
                    if let length = cycle.cycleLength {
                        BarMark(
                            x: .value("周期", "第\(index + 1)次"),
                            y: .value("天数", length)
                        )
                        .foregroundStyle(LunaTheme.gradientPrimary)
                        .cornerRadius(6)
                    }
                }

                RuleMark(y: .value("平均", userSettings.cycleLength))
                    .foregroundStyle(LunaTheme.textTertiary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .frame(height: 180)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var temperatureChart: some View {
        let recentLogs = logs
            .filter { $0.temperature != nil }
            .sorted { $0.date < $1.date }
            .suffix(14)

        return Group {
            if !recentLogs.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("基础体温")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    Chart {
                        ForEach(Array(recentLogs), id: \.date) { log in
                            if let temp = log.temperature {
                                LineMark(
                                    x: .value("日期", log.date),
                                    y: .value("体温", temp)
                                )
                                .foregroundStyle(LunaTheme.fertileOrange)
                                .interpolationMethod(.catmullRom)

                                PointMark(
                                    x: .value("日期", log.date),
                                    y: .value("体温", temp)
                                )
                                .foregroundStyle(LunaTheme.fertileOrange)
                                .symbolSize(20)
                            }
                        }
                    }
                    .frame(height: 160)
                    .chartYScale(domain: 36...37.5)
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private var weightChart: some View {
        let weightLogs = logs
            .filter { ($0.weight ?? 0) > 0 }
            .sorted { $0.date < $1.date }
            .suffix(30)

        return Group {
            if weightLogs.count >= 2 {
                VStack(alignment: .leading, spacing: 12) {
                    Text("体重变化")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    Chart {
                        ForEach(Array(weightLogs), id: \.date) { log in
                            if let w = log.weight {
                                LineMark(
                                    x: .value("日期", log.date),
                                    y: .value("体重", w)
                                )
                                .foregroundStyle(LunaTheme.ovulationPurple)
                                .interpolationMethod(.catmullRom)

                                PointMark(
                                    x: .value("日期", log.date),
                                    y: .value("体重", w)
                                )
                                .foregroundStyle(LunaTheme.ovulationPurple)
                                .symbolSize(16)
                            }
                        }
                    }
                    .frame(height: 140)
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private var symptomFrequencyCard: some View {
        let allSymptoms = logs.flatMap(\.symptoms)
        let grouped = Dictionary(grouping: allSymptoms, by: { $0 })
            .mapValues(\.count)
            .sorted { $0.value > $1.value }

        return Group {
            if !grouped.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("症状频率")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    let maxCount = grouped.first?.value ?? 1

                    ForEach(grouped.prefix(6), id: \.key) { symptom, count in
                        HStack(spacing: 10) {
                            Image(systemName: symptom.icon)
                                .font(.system(size: 14))
                                .foregroundColor(LunaTheme.primary)
                                .frame(width: 20)
                            Text(symptom.displayName)
                                .font(.system(size: 13))
                                .foregroundColor(LunaTheme.textSecondary)
                                .frame(width: 60, alignment: .leading)

                            GeometryReader { geo in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(LunaTheme.primary.opacity(0.6))
                                    .frame(width: geo.size.width * CGFloat(count) / CGFloat(maxCount))
                            }
                            .frame(height: 14)

                            Text("\(count)")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(LunaTheme.textTertiary)
                                .frame(width: 24)
                        }
                        .frame(height: 20)
                    }
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private var moodDistribution: some View {
        let moodCounts = Dictionary(grouping: logs.compactMap(\.mood), by: { $0 })
            .mapValues(\.count)
            .sorted { $0.value > $1.value }

        return Group {
            if !moodCounts.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("心情分布")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    VStack(spacing: 8) {
                        ForEach(moodCounts.prefix(5), id: \.key) { mood, count in
                            HStack(spacing: 10) {
                                Image(systemName: mood.icon)
                                    .font(.system(size: 18))
                                    .foregroundColor(Color(hex: mood.color))
                                    .frame(width: 24)
                                Text(mood.displayName)
                                    .font(.system(size: 13))
                                    .foregroundColor(LunaTheme.textSecondary)
                                Spacer()
                                Text("\(count) 次")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(LunaTheme.textPrimary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }
}
