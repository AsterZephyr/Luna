import SwiftUI
import SwiftData
import Charts

struct WeightTrackerView: View {
    @Query(sort: \DailyLog.date) private var logs: [DailyLog]
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var weightLogs: [(date: Date, weight: Double)] {
        logs.compactMap { log in
            guard let w = log.weight, w > 0 else { return nil }
            return (date: log.date, weight: w)
        }
        .sorted { $0.date < $1.date }
    }

    private var latestWeight: Double? {
        weightLogs.last?.weight
    }

    private var weightChange: Double? {
        guard weightLogs.count >= 2 else { return nil }
        let recent = weightLogs.suffix(2)
        return recent.last!.weight - recent.first!.weight
    }

    private var bmi: Double? {
        guard let w = latestWeight, let h = userSettings.height, h > 0 else { return nil }
        let hMeters = h / 100.0
        return w / (hMeters * hMeters)
    }

    private var bmiCategory: (label: String, color: Color) {
        guard let bmi = bmi else { return ("--", LunaTheme.textTertiary) }
        switch bmi {
        case ..<18.5: return ("偏瘦", Color(hex: "60A5FA"))
        case 18.5..<24: return ("正常", LunaTheme.safeGreen)
        case 24..<28: return ("偏胖", LunaTheme.fertileOrange)
        default: return ("肥胖", LunaTheme.periodRed)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        currentWeightCard
                        if weightLogs.count >= 2 {
                            weightChartCard
                        }
                        bmiCard
                        if weightLogs.isEmpty {
                            EmptyStateView(
                                icon: "scalemass",
                                title: "开始记录体重",
                                subtitle: "在每日记录中添加体重数据\n即可查看体重变化趋势"
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("体重管理")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var currentWeightCard: some View {
        VStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(latestWeight.map { String(format: "%.1f", $0) } ?? "--")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.primary)
                Text("kg")
                    .font(.system(size: 16))
                    .foregroundColor(LunaTheme.textSecondary)
            }

            if let change = weightChange {
                HStack(spacing: 4) {
                    Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 12))
                    Text(String(format: "%+.1f kg", change))
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(change >= 0 ? LunaTheme.fertileOrange : LunaTheme.safeGreen)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var weightChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("体重趋势")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Chart {
                ForEach(weightLogs.suffix(30), id: \.date) { entry in
                    LineMark(
                        x: .value("日期", entry.date),
                        y: .value("体重", entry.weight)
                    )
                    .foregroundStyle(LunaTheme.primary)
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("日期", entry.date),
                        y: .value("体重", entry.weight)
                    )
                    .foregroundStyle(LunaTheme.primary)
                    .symbolSize(16)
                }

                if let goal = userSettings.goalWeight, goal > 0 {
                    RuleMark(y: .value("目标", goal))
                        .foregroundStyle(LunaTheme.safeGreen)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                        .annotation(position: .trailing) {
                            Text("目标")
                                .font(.system(size: 10))
                                .foregroundColor(LunaTheme.safeGreen)
                        }
                }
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

    private var bmiCard: some View {
        Group {
            if let bmiVal = bmi {
                VStack(spacing: 12) {
                    HStack {
                        Text("BMI 指数")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Text(bmiCategory.label)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(bmiCategory.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(bmiCategory.color.opacity(0.1))
                            .clipShape(Capsule())
                    }

                    Text(String(format: "%.1f", bmiVal))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(bmiCategory.color)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(LinearGradient(
                                    colors: [Color(hex: "60A5FA"), LunaTheme.safeGreen, LunaTheme.fertileOrange, LunaTheme.periodRed],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .frame(height: 8)

                            let position = min(max((bmiVal - 15) / 25.0, 0), 1)
                            Circle()
                                .fill(.white)
                                .frame(width: 14, height: 14)
                                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
                                .offset(x: geo.size.width * position - 7)
                        }
                    }
                    .frame(height: 14)

                    HStack {
                        Text("15")
                            .font(.system(size: 10))
                            .foregroundColor(LunaTheme.textTertiary)
                        Spacer()
                        Text("18.5")
                            .font(.system(size: 10))
                            .foregroundColor(LunaTheme.textTertiary)
                        Spacer()
                        Text("24")
                            .font(.system(size: 10))
                            .foregroundColor(LunaTheme.textTertiary)
                        Spacer()
                        Text("28")
                            .font(.system(size: 10))
                            .foregroundColor(LunaTheme.textTertiary)
                        Spacer()
                        Text("40")
                            .font(.system(size: 10))
                            .foregroundColor(LunaTheme.textTertiary)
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
