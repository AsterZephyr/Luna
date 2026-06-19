import WidgetKit
import SwiftUI
import SwiftData

struct PeriodEntry: TimelineEntry {
    let date: Date
    let daysUntilPeriod: Int?
    let currentPhase: String
    let phaseColor: String
    let nextMedName: String?
    let nextMedMinutes: Int?
}

struct PeriodWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> PeriodEntry {
        PeriodEntry(date: .now, daysUntilPeriod: 14, currentPhase: "安全期", phaseColor: "22C55E", nextMedName: "布洛芬", nextMedMinutes: 45)
    }

    func getSnapshot(in context: Context, completion: @escaping (PeriodEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PeriodEntry>) -> Void) {
        let entry = PeriodEntry(
            date: .now,
            daysUntilPeriod: 14,
            currentPhase: "安全期",
            phaseColor: "22C55E",
            nextMedName: nil,
            nextMedMinutes: nil
        )
        let nextUpdate = Calendar.current.startOfDay(for: Date()).addingTimeInterval(86400)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct PeriodWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: PeriodEntry

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "moon.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: entry.phaseColor))
                Text("Luna")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.secondary)
                Spacer()
            }

            Spacer()

            if let days = entry.daysUntilPeriod {
                VStack(spacing: 4) {
                    Text("\(days)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: entry.phaseColor))
                    Text("天后来经期")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            } else {
                Text(entry.currentPhase)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(hex: entry.phaseColor))
            }

            Spacer()
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(hex: "FFF5F5")
        }
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(spacing: 6) {
                Image(systemName: "calendar.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: entry.phaseColor))

                if let days = entry.daysUntilPeriod {
                    Text("\(days)天")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: entry.phaseColor))
                    Text("后来经期")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                } else {
                    Text(entry.currentPhase)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: entry.phaseColor))
                }
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 50)

            VStack(spacing: 6) {
                Image(systemName: "pill.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "EF4444"))

                if let medName = entry.nextMedName, let minutes = entry.nextMedMinutes {
                    Text(minutesDisplay(minutes))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "EF4444"))
                    Text(medName)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                } else {
                    Text("暂无")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                    Text("用药提醒")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(hex: "FFF5F5")
        }
    }

    private func minutesDisplay(_ minutes: Int) -> String {
        if minutes >= 60 {
            let h = minutes / 60
            let m = minutes % 60
            return m > 0 ? "\(h)h\(m)m" : "\(h)h"
        }
        return "\(minutes)m"
    }
}

@main
struct LunaWidget: Widget {
    let kind = "LunaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PeriodWidgetProvider()) { entry in
            PeriodWidgetView(entry: entry)
        }
        .configurationDisplayName("Luna")
        .description("经期倒计时 + 用药提醒")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
