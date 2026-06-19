import Foundation
import SwiftData

@Model
final class MedicationLog {
    var id: UUID
    var medicationId: UUID
    var takenAt: Date
    var notes: String?

    init(medicationId: UUID, takenAt: Date = Date(), notes: String? = nil) {
        self.id = UUID()
        self.medicationId = medicationId
        self.takenAt = takenAt
        self.notes = notes
    }
}
