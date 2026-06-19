import Foundation
import SwiftData

@Model
final class Medication {
    var id: UUID
    var name: String
    var dosage: String
    var intervalHours: Double
    var reminderMinutesBefore: Int
    var isActive: Bool
    var categoryRaw: String
    var createdAt: Date

    init(
        name: String,
        dosage: String = "",
        intervalHours: Double = 8,
        reminderMinutesBefore: Int = 30,
        category: MedicationCategory = .custom
    ) {
        self.id = UUID()
        self.name = name
        self.dosage = dosage
        self.intervalHours = intervalHours
        self.reminderMinutesBefore = reminderMinutesBefore
        self.isActive = true
        self.categoryRaw = category.rawValue
        self.createdAt = Date()
    }

    var category: MedicationCategory {
        get { MedicationCategory(rawValue: categoryRaw) ?? .custom }
        set { categoryRaw = newValue.rawValue }
    }
}

enum MedicationCategory: String, CaseIterable {
    case painkiller = "止痛药"
    case contraceptive = "避孕药"
    case supplement = "保健品"
    case custom = "自定义"

    var icon: String {
        switch self {
        case .painkiller: return "cross.case.fill"
        case .contraceptive: return "pill.circle.fill"
        case .supplement: return "leaf.circle.fill"
        case .custom: return "pills.fill"
        }
    }

    var defaultInterval: Double {
        switch self {
        case .painkiller: return 8
        case .contraceptive: return 24
        case .supplement: return 24
        case .custom: return 8
        }
    }
}
