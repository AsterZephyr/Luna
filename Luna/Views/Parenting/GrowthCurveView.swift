import SwiftUI
import SwiftData
import Charts

struct GrowthCurveView: View {
    @Query(sort: \GrowthRecord.date) private var records: [GrowthRecord]
    @State private var selectedMetric: GrowthMetric = .weight

    enum GrowthMetric: String, CaseIterable {
        case weight = "体重"
        case height = "身长"
        case head = "头围"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        metricPicker
                        chartCard
                        referenceCard
                        if records.isEmpty {
                            EmptyStateView(
                                icon: "chart.xyaxis.line",
                                title: "暂无生长数据",
                                subtitle: "在宝宝主页添加测量记录\n即可显示生长曲线"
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
                    Text("生长曲线")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var metricPicker: some View {
        HStack(spacing: 0) {
            ForEach(GrowthMetric.allCases, id: \.self) { metric in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMetric = metric
                    }
                } label: {
                    Text(metric.rawValue)
                        .font(.system(size: 14, weight: selectedMetric == metric ? .semibold : .regular))
                        .foregroundColor(selectedMetric == metric ? .white : LunaTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selectedMetric == metric ? LunaTheme.primary : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(4)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var chartCard: some View {
        let dataPoints = records.compactMap { record -> (date: Date, value: Double)? in
            switch selectedMetric {
            case .weight:
                guard let v = record.weight else { return nil }
                return (date: record.date, value: v)
            case .height:
                guard let v = record.height else { return nil }
                return (date: record.date, value: v)
            case .head:
                guard let v = record.headCircumference else { return nil }
                return (date: record.date, value: v)
            }
        }

        return Group {
            if dataPoints.count >= 2 {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(selectedMetric.rawValue)变化")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    Chart {
                        ForEach(dataPoints, id: \.date) { point in
                            LineMark(
                                x: .value("日期", point.date),
                                y: .value(selectedMetric.rawValue, point.value)
                            )
                            .foregroundStyle(LunaTheme.primary)
                            .interpolationMethod(.catmullRom)

                            PointMark(
                                x: .value("日期", point.date),
                                y: .value(selectedMetric.rawValue, point.value)
                            )
                            .foregroundStyle(LunaTheme.primary)
                            .symbolSize(24)
                        }
                    }
                    .frame(height: 200)
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private var referenceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(LunaTheme.ovulationPurple)
                Text("WHO 参考标准")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(LunaTheme.textPrimary)
            }

            let refs = referenceValues(for: selectedMetric)
            ForEach(refs, id: \.age) { ref in
                HStack {
                    Text(ref.age)
                        .font(.system(size: 12))
                        .foregroundColor(LunaTheme.textSecondary)
                        .frame(width: 50, alignment: .leading)

                    Text("P3: \(ref.p3, specifier: "%.1f")")
                        .font(.system(size: 11))
                        .foregroundColor(LunaTheme.textTertiary)
                    Spacer()
                    Text("P50: \(ref.p50, specifier: "%.1f")")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(LunaTheme.primary)
                    Spacer()
                    Text("P97: \(ref.p97, specifier: "%.1f")")
                        .font(.system(size: 11))
                        .foregroundColor(LunaTheme.textTertiary)
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func referenceValues(for metric: GrowthMetric) -> [(age: String, p3: Double, p50: Double, p97: Double)] {
        switch metric {
        case .weight:
            return [
                ("出生", 2.5, 3.3, 4.2),
                ("3月", 4.7, 6.0, 7.5),
                ("6月", 6.0, 7.6, 9.5),
                ("9月", 7.0, 8.9, 11.0),
                ("12月", 7.7, 9.6, 12.0),
            ]
        case .height:
            return [
                ("出生", 46.0, 50.0, 54.0),
                ("3月", 57.0, 61.0, 65.0),
                ("6月", 62.0, 67.0, 71.0),
                ("9月", 67.0, 71.5, 76.0),
                ("12月", 70.0, 75.0, 80.0),
            ]
        case .head:
            return [
                ("出生", 32.0, 34.5, 37.0),
                ("3月", 37.5, 40.0, 42.5),
                ("6月", 40.5, 43.0, 45.5),
                ("9月", 42.0, 44.5, 47.0),
                ("12月", 43.0, 46.0, 48.5),
            ]
        }
    }
}
