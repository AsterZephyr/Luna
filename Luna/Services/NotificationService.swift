import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func schedulePeriodReminder(daysFromNow: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["period-reminder"])

        let content = UNMutableNotificationContent()
        content.title = "经期提醒"
        content.body = "预计 \(daysFromNow) 天后来月经，记得做好准备"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(daysFromNow * 86400),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "period-reminder",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func schedulePainPredictionReminder(daysUntilPeriod: Int, avgPainLevel: Double) {
        guard avgPainLevel >= 4 else { return }

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["pain-prediction"])

        let content = UNMutableNotificationContent()
        content.title = "疼痛预警"
        content.body = "明天可能来月经，历史平均疼痛 \(String(format: "%.0f", avgPainLevel))/10，建议提前准备止痛药"
        content.sound = .default

        let reminderDays = max(daysUntilPeriod - 1, 0)
        guard reminderDays > 0 else { return }

        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        dateComponents = Calendar.current.dateComponents(
            [.year, .month, .day],
            from: Calendar.current.date(byAdding: .day, value: reminderDays, to: Date()) ?? Date()
        )
        dateComponents.hour = 21
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

        let request = UNNotificationRequest(
            identifier: "pain-prediction",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func scheduleMedicationReminder(medication: Medication, lastTakenAt: Date) {
        let center = UNUserNotificationCenter.current()
        let identifier = "med-\(medication.id.uuidString)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let intervalSeconds = medication.intervalHours * 3600
        let reminderOffset = Double(medication.reminderMinutesBefore) * 60
        let fireInterval = intervalSeconds - reminderOffset

        guard fireInterval > 0 else { return }

        let timeSinceTaken = Date().timeIntervalSince(lastTakenAt)
        let remainingInterval = fireInterval - timeSinceTaken
        guard remainingInterval > 0 else { return }

        let content = UNMutableNotificationContent()
        content.sound = .default

        switch medication.category {
        case .painkiller:
            content.title = "\(medication.name)即将失效"
            content.body = "建议续服以维持止痛效果"
        case .contraceptive:
            content.title = "服药提醒"
            content.body = "该吃\(medication.name)了"
        default:
            content.title = "\(medication.name)提醒"
            let hours = Int(medication.intervalHours)
            content.body = "距上次服药已\(hours)小时，请按时服用"
        }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: remainingInterval,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func cancelMedicationReminder(medicationId: UUID) {
        let identifier = "med-\(medicationId.uuidString)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
