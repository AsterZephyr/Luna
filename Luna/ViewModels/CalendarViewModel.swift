import Foundation
import SwiftData
import SwiftUI

@Observable
final class CalendarViewModel {
    var currentMonth: Date = Date()
    var selectedDate: Date = Date()

    private let calendar = Calendar.current
    let predictionEngine = PredictionEngine()

    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentMonth)
    }

    var daysInMonth: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: currentMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))
        else { return [] }

        let weekday = calendar.component(.weekday, from: firstDay)
        let offset = (weekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        return days
    }

    func previousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    func nextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    func dayStatus(for date: Date, cycles: [Cycle], settings: UserSettings) -> CyclePhase {
        predictionEngine.currentPhase(for: date, cycles: cycles, settings: settings)
    }

    func isPeriodDay(_ date: Date, cycles: [Cycle], settings: UserSettings) -> Bool {
        let startOfDate = calendar.startOfDay(for: date)
        for cycle in cycles {
            let cycleStart = calendar.startOfDay(for: cycle.startDate)
            let cycleEnd: Date
            if let end = cycle.endDate {
                cycleEnd = calendar.startOfDay(for: end)
            } else {
                cycleEnd = calendar.date(byAdding: .day, value: settings.periodLength, to: cycleStart) ?? cycleStart
            }
            if startOfDate >= cycleStart && startOfDate <= cycleEnd {
                return true
            }
        }
        return false
    }

    func schedulePainPrediction(cycles: [Cycle], logs: [DailyLog], settings: UserSettings) {
        guard let daysUntil = predictionEngine.daysUntilNextPeriod(cycles: cycles, settings: settings),
              daysUntil > 0 && daysUntil <= 7 else { return }

        let painLogs = logs.compactMap(\.painLevel).filter { $0 > 0 }
        guard !painLogs.isEmpty else { return }

        let avgPain = Double(painLogs.reduce(0, +)) / Double(painLogs.count)
        NotificationService.shared.schedulePainPredictionReminder(daysUntilPeriod: daysUntil, avgPainLevel: avgPain)
    }
}
