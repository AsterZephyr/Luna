import SwiftUI
import SwiftData

struct FertilityCalendarView: View {
    @Query private var settings: [UserSettings]
    @Query private var cycles: [Cycle]
    @Query private var logs: [DailyLog]
    @State private var viewModel = CalendarViewModel()

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var predictionEngine: PredictionEngine { viewModel.predictionEngine }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        ovulationStatusCard
                        fertilityCalendar
                        fertileWindowInfo
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("备孕日历")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var ovulationStatusCard: some View {
        let prediction = predictionEngine.predict(from: cycles, settings: userSettings)
        let daysToOvulation: Int? = {
            guard let pred = prediction else { return nil }
            let today = Calendar.current.startOfDay(for: Date())
            return Calendar.current.dateComponents([.day], from: today, to: pred.ovulationDate).day
        }()

        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("排卵日")
                        .font(.system(size: 13))
                        .foregroundColor(LunaTheme.textSecondary)

                    if let days = daysToOvulation, days > 0 {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(days)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(LunaTheme.ovulationPurple)
                            Text("天后")
                                .font(.system(size: 15))
                                .foregroundColor(LunaTheme.textSecondary)
                        }
                    } else if let days = daysToOvulation, days == 0 {
                        Text("今天")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(LunaTheme.ovulationPurple)
                    } else {
                        Text("已过")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(LunaTheme.border, lineWidth: 4)
                        .frame(width: 64, height: 64)

                    Circle()
                        .trim(from: 0, to: ovulationProgress(daysToOvulation))
                        .stroke(LunaTheme.ovulationPurple, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(-90))

                    Image(systemName: "sparkles")
                        .font(.system(size: 20))
                        .foregroundColor(LunaTheme.ovulationPurple)
                }
            }

            if let pred = prediction {
                HStack(spacing: 16) {
                    fertileInfoPill(icon: "calendar", text: formatDate(pred.fertileWindowStart), label: "易孕期开始")
                    fertileInfoPill(icon: "star.fill", text: formatDate(pred.ovulationDate), label: "排卵日")
                }
            }
        }
        .padding(20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func ovulationProgress(_ daysTo: Int?) -> Double {
        guard let days = daysTo, days > 0 else { return 1.0 }
        let cycleLen = Double(userSettings.cycleLength)
        return max(0, 1.0 - Double(days) / (cycleLen / 2.0))
    }

    private func fertileInfoPill(icon: String, text: String, label: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(LunaTheme.fertileOrange)
                Text(text)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(LunaTheme.textPrimary)
            }
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(LunaTheme.textTertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(LunaTheme.fertileOrange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var fertilityCalendar: some View {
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

            let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
            HStack {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(LunaTheme.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            let prediction = predictionEngine.predict(from: cycles, settings: userSettings)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(Array(viewModel.daysInMonth.enumerated()), id: \.offset) { _, date in
                    if let date {
                        fertilityDayCell(date: date, prediction: prediction)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func fertilityDayCell(date: Date, prediction: PredictionResult?) -> some View {
        let cal = Calendar.current
        let isToday = cal.isDateInToday(date)
        let day = cal.component(.day, from: date)

        let isOvulation = prediction.map { cal.isDate(date, inSameDayAs: $0.ovulationDate) } ?? false
        let isFertile = prediction.map { date >= $0.fertileWindowStart && date <= $0.fertileWindowEnd } ?? false
        let isPeriod = viewModel.isPeriodDay(date, cycles: cycles, settings: userSettings)

        return ZStack {
            if isOvulation {
                Circle().fill(LunaTheme.ovulationPurple).frame(width: 36, height: 36)
            } else if isFertile {
                Circle().fill(LunaTheme.fertileOrange.opacity(0.2)).frame(width: 36, height: 36)
            } else if isPeriod {
                Circle().fill(LunaTheme.periodRed.opacity(0.15)).frame(width: 36, height: 36)
            } else if isToday {
                Circle().strokeBorder(LunaTheme.primary, lineWidth: 1.5).frame(width: 36, height: 36)
            }

            Text("\(day)")
                .font(.system(size: 14, weight: isToday ? .bold : .regular))
                .foregroundColor(isOvulation ? .white : (isToday ? LunaTheme.primary : LunaTheme.textPrimary))
        }
        .frame(height: 40)
    }

    private var fertileWindowInfo: some View {
        HStack(spacing: 16) {
            legendItem(color: LunaTheme.ovulationPurple, text: "排卵日")
            legendItem(color: LunaTheme.fertileOrange.opacity(0.5), text: "易孕期")
            legendItem(color: LunaTheme.periodRed.opacity(0.4), text: "经期")
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.textSecondary)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}
