import SwiftUI
import SwiftData
import Charts

struct FetalMovementView: View {
    @Query(sort: \FetalMovement.date, order: .reverse) private var records: [FetalMovement]
    @Environment(\.modelContext) private var modelContext

    @State private var counting = false
    @State private var currentCount = 0
    @State private var startTime: Date?
    @State private var timerActive = false
    @State private var elapsedSeconds = 0

    private var todayRecords: [FetalMovement] {
        records.filter { Calendar.current.isDateInToday($0.date) }
    }

    private var todayTotal: Int {
        todayRecords.reduce(0) { $0 + $1.count }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        todaySummaryCard
                        countingCard
                        if !records.isEmpty {
                            weeklyChartCard
                        }
                        recentHistoryCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("胎动计数")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var todaySummaryCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("\(todayTotal)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(todayTotal >= 10 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
                Text("今日胎动")
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider().frame(height: 40)

            VStack(spacing: 4) {
                Text(todayTotal >= 10 ? "正常" : "偏少")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(todayTotal >= 10 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
                Text("2h内>=6次正常")
                    .font(.system(size: 10))
                    .foregroundColor(LunaTheme.textTertiary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var countingCard: some View {
        VStack(spacing: 16) {
            if counting {
                Text("已记录 \(currentCount) 次")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.primary)

                if timerActive {
                    Text(timeString(elapsedSeconds))
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(LunaTheme.textSecondary)
                }

                HStack(spacing: 20) {
                    Button {
                        currentCount += 1
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 28))
                            Text("感受到了")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.white)
                        .frame(width: 100, height: 80)
                        .background(LunaTheme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        saveRecord()
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 28))
                            Text("结束记录")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.white)
                        .frame(width: 100, height: 80)
                        .background(LunaTheme.safeGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            } else {
                Image(systemName: "figure.stand.dress")
                    .font(.system(size: 36))
                    .foregroundColor(LunaTheme.primary.opacity(0.6))

                Text("选择计数方式")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(LunaTheme.textPrimary)

                HStack(spacing: 12) {
                    Button {
                        startCounting(timed: false)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 20))
                            Text("手动计数")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(LunaTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(LunaTheme.primary.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        startCounting(timed: true)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "timer")
                                .font(.system(size: 20))
                            Text("1小时计时")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(LunaTheme.ovulationPurple)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(LunaTheme.ovulationPurple.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var weeklyChartCard: some View {
        let last7Days = (0..<7).compactMap { offset -> (date: Date, count: Int)? in
            let date = Calendar.current.date(byAdding: .day, value: -offset, to: Calendar.current.startOfDay(for: Date()))!
            let dayCount = records.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }.reduce(0) { $0 + $1.count }
            return (date: date, count: dayCount)
        }.reversed()

        return VStack(alignment: .leading, spacing: 12) {
            Text("近7天趋势")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            Chart {
                ForEach(Array(last7Days), id: \.date) { entry in
                    BarMark(
                        x: .value("日期", entry.date, unit: .day),
                        y: .value("次数", entry.count)
                    )
                    .foregroundStyle(entry.count >= 10 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
                    .cornerRadius(4)
                }

                RuleMark(y: .value("正常线", 10))
                    .foregroundStyle(LunaTheme.safeGreen.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .frame(height: 140)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var recentHistoryCard: some View {
        Group {
            if !records.prefix(5).isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("最近记录")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)

                    ForEach(Array(records.prefix(5)), id: \.date) { record in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(formatDate(record.date))
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(LunaTheme.textPrimary)
                                Text("\(record.durationMinutes)分钟 · \(record.mode.rawValue)")
                                    .font(.system(size: 11))
                                    .foregroundColor(LunaTheme.textTertiary)
                            }
                            Spacer()
                            Text("\(record.count) 次")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(record.count >= 6 ? LunaTheme.safeGreen : LunaTheme.fertileOrange)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(16)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private func startCounting(timed: Bool) {
        counting = true
        currentCount = 0
        startTime = Date()
        timerActive = timed
        elapsedSeconds = 0
    }

    private func saveRecord() {
        let duration = Int(Date().timeIntervalSince(startTime ?? Date()) / 60)
        let record = FetalMovement(
            date: Date(),
            count: currentCount,
            durationMinutes: max(1, duration),
            mode: timerActive ? .timed : .manual
        )
        modelContext.insert(record)
        counting = false
        currentCount = 0
        timerActive = false
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d HH:mm"
        return formatter.string(from: date)
    }
}
