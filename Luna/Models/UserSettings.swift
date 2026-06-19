import Foundation
import SwiftData

@Model
final class UserSettings {
    var currentMode: String = AppMode.period.rawValue
    var cycleLength: Int = 28
    var periodLength: Int = 5
    var lastPeriodStart: Date = Date()
    var dueDate: Date?
    var babyBirthDate: Date?
    var reminderDaysBefore: Int = 2
    var isOnboardingCompleted: Bool = false
    var isPrivacyLockEnabled: Bool = false
    var goalWeight: Double?
    var height: Double?

    var appMode: AppMode {
        get { AppMode(rawValue: currentMode) ?? .period }
        set { currentMode = newValue.rawValue }
    }

    init(
        currentMode: AppMode = .period,
        cycleLength: Int = 28,
        periodLength: Int = 5,
        lastPeriodStart: Date = Date()
    ) {
        self.currentMode = currentMode.rawValue
        self.cycleLength = cycleLength
        self.periodLength = periodLength
        self.lastPeriodStart = lastPeriodStart
    }
}
