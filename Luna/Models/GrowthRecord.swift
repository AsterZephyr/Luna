import Foundation
import SwiftData

@Model
final class GrowthRecord {
    var date: Date
    var weight: Double?
    var height: Double?
    var headCircumference: Double?
    var notes: String?

    init(date: Date, weight: Double? = nil, height: Double? = nil, headCircumference: Double? = nil, notes: String? = nil) {
        self.date = date
        self.weight = weight
        self.height = height
        self.headCircumference = headCircumference
        self.notes = notes
    }
}
