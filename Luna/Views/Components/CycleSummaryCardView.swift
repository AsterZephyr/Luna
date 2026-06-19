import SwiftUI
import SwiftData

struct CycleSummaryCardView: View {
    let cycles: [Cycle]
    let logs: [DailyLog]
    let settings: UserSettings

    private var avgCycleLength: Int {
        let completed = cycles.filter { $0.endDate != nil }
        guard completed.count >= 2 else { return settings.cycleLength }
        let sorted = completed.sorted { $0.startDate < $1.startDate }
        var lengths: [Int] = []
        for i in 1..<sorted.count {
            let days = Calendar.current.dateComponents([.day], from: sorted[i-1].startDate, to: sorted[i].startDate).day ?? 28
            lengths.append(days)
        }
        return lengths.isEmpty ? settings.cycleLength : lengths.reduce(0, +) / lengths.count
    }

    private var avgPainLevel: Double {
        let withPain = logs.compactMap(\.painLevel)
        guard !withPain.isEmpty else { return 0 }
        return Double(withPain.reduce(0, +)) / Double(withPain.count)
    }

    private var cycleCount: Int {
        cycles.filter { $0.endDate != nil }.count
    }

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: Date())
    }

    var body: some View {
        VStack(spacing: 20) {
            headerSection
            statsGrid
            painBar
            footerSection
        }
        .padding(24)
        .frame(width: 340)
        .background(
            LinearGradient(
                colors: [Color(hex: "FFF5F5"), Color(hex: "FDF2F8")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var headerSection: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "moon.fill")
                    .font(.system(size: 18))
                    .foregroundColor(Color(hex: "FF6B6B"))
                Text("Luna")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "FF6B6B"))
            }
            Text("\(monthName) 健康摘要")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }

    private var statsGrid: some View {
        HStack(spacing: 16) {
            statCard(value: "\(avgCycleLength)", unit: "天", label: "平均周期", color: "FF6B6B")
            statCard(value: "\(settings.periodLength)", unit: "天", label: "经期天数", color: "EF4444")
            statCard(value: "\(cycleCount)", unit: "次", label: "记录周期", color: "A855F7")
        }
    }

    private func statCard(value: String, unit: String, label: String, color: String) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: color))
                Text(unit)
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: color).opacity(0.7))
            }
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var painBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("平均疼痛")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
                Text(avgPainLevel == 0 ? "无记录" : String(format: "%.1f/10", avgPainLevel))
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(avgPainLevel > 5 ? Color(hex: "EF4444") : Color(hex: "22C55E"))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.white.opacity(0.5))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(avgPainLevel > 5 ? Color(hex: "EF4444") : Color(hex: "22C55E"))
                        .frame(width: geo.size.width * min(avgPainLevel / 10.0, 1.0), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(14)
        .background(.white.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var footerSection: some View {
        HStack {
            Text("Luna - 你的私人健康伙伴")
                .font(.system(size: 10))
                .foregroundColor(.secondary.opacity(0.6))
            Spacer()
            Text(formattedToday)
                .font(.system(size: 10))
                .foregroundColor(.secondary.opacity(0.6))
        }
    }

    private var formattedToday: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: Date())
    }
}
