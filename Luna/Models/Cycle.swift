import Foundation
import SwiftData

@Model
final class Cycle {
    var startDate: Date
    var endDate: Date?

    var cycleLength: Int? {
        guard let end = endDate else { return nil }
        return Calendar.current.dateComponents([.day], from: startDate, to: end).day
    }

    var periodLength: Int? {
        guard let end = endDate else { return nil }
        return Calendar.current.dateComponents([.day], from: startDate, to: end).day
    }

    var isActive: Bool {
        endDate == nil
    }

    init(startDate: Date, endDate: Date? = nil) {
        self.startDate = startDate
        self.endDate = endDate
    }
}
