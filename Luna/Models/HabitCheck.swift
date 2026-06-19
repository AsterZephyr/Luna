import Foundation
import SwiftData

@Model
final class HabitCheck {
    var date: Date
    var habitTypeRaw: String
    var completed: Bool

    init(date: Date, habitTypeRaw: String, completed: Bool) {
        self.date = date
        self.habitTypeRaw = habitTypeRaw
        self.completed = completed
    }

    var habitType: HabitType? {
        HabitType(rawValue: habitTypeRaw)
    }
}

enum HabitType: String, CaseIterable {
    case breakfast = "吃早餐"
    case water = "喝够水"
    case fruit = "吃水果"
    case exercise = "运动"
    case earlySleep = "早睡"
    case vitamin = "吃维生素"

    var icon: String {
        switch self {
        case .breakfast: return "cup.and.saucer.fill"
        case .water: return "drop.fill"
        case .fruit: return "leaf.fill"
        case .exercise: return "figure.run"
        case .earlySleep: return "moon.fill"
        case .vitamin: return "pill.fill"
        }
    }
}
