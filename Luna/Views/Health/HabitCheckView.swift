import SwiftUI
import SwiftData

struct HabitCheckView: View {
    @Query(filter: #Predicate<HabitCheck> { _ in true }, sort: \HabitCheck.date)
    private var allChecks: [HabitCheck]
    @Environment(\.modelContext) private var modelContext

    @State private var todayChecks: Set<HabitType> = []

    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var streakDays: Int {
        var streak = 0
        var checkDate = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        while true {
            let dayChecks = allChecks.filter { Calendar.current.isDate($0.date, inSameDayAs: checkDate) && $0.completed }
            if dayChecks.count >= HabitType.allCases.count / 2 {
                streak += 1
                checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break
            }
        }

        let todayCompleted = todayChecks.count >= HabitType.allCases.count / 2
        return streak + (todayCompleted ? 1 : 0)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        streakCard
                        habitsGrid
                        weeklyHeatmap
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("习惯打卡")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
            .onAppear { loadTodayChecks() }
        }
    }

    private var streakCard: some View {
        VStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(.system(size: 32))
                .foregroundColor(LunaTheme.fertileOrange)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(streakDays)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.primary)
                Text("天连续")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.textSecondary)
            }

            Text("今日完成 \(todayChecks.count)/\(HabitType.allCases.count)")
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var habitsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(HabitType.allCases, id: \.self) { habit in
                habitButton(habit)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func habitButton(_ habit: HabitType) -> some View {
        let isChecked = todayChecks.contains(habit)

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                toggleHabit(habit)
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isChecked ? LunaTheme.safeGreen : LunaTheme.border)
                        .frame(width: 44, height: 44)

                    Image(systemName: isChecked ? "checkmark" : habit.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isChecked ? .white : LunaTheme.textSecondary)
                }

                Text(habit.rawValue)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isChecked ? LunaTheme.safeGreen : LunaTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }

    private var weeklyHeatmap: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("本周打卡")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    let date = Calendar.current.date(byAdding: .day, value: dayOffset - 6, to: today)!
                    let dayChecksCount = allChecks.filter { Calendar.current.isDate($0.date, inSameDayAs: date) && $0.completed }.count
                    let ratio = Double(dayChecksCount) / Double(max(HabitType.allCases.count, 1))

                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(ratio > 0 ? LunaTheme.safeGreen.opacity(0.2 + ratio * 0.8) : LunaTheme.border)
                            .frame(height: 32)

                        Text(weekdayLabel(date))
                            .font(.system(size: 10))
                            .foregroundColor(Calendar.current.isDateInToday(date) ? LunaTheme.primary : LunaTheme.textTertiary)
                    }
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func weekdayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "E"
        return String(formatter.string(from: date).suffix(1))
    }

    private func loadTodayChecks() {
        let todayRecords = allChecks.filter { Calendar.current.isDate($0.date, inSameDayAs: today) && $0.completed }
        todayChecks = Set(todayRecords.compactMap { HabitType(rawValue: $0.habitTypeRaw) })
    }

    private func toggleHabit(_ habit: HabitType) {
        if todayChecks.contains(habit) {
            todayChecks.remove(habit)
            if let existing = allChecks.first(where: {
                Calendar.current.isDate($0.date, inSameDayAs: today) && $0.habitTypeRaw == habit.rawValue
            }) {
                existing.completed = false
            }
        } else {
            todayChecks.insert(habit)
            if let existing = allChecks.first(where: {
                Calendar.current.isDate($0.date, inSameDayAs: today) && $0.habitTypeRaw == habit.rawValue
            }) {
                existing.completed = true
            } else {
                let check = HabitCheck(date: today, habitTypeRaw: habit.rawValue, completed: true)
                modelContext.insert(check)
            }
        }
    }
}
