import Foundation
import SwiftData

@Model
final class FetalMovement {
    var date: Date
    var count: Int
    var durationMinutes: Int
    var modeRaw: String

    init(date: Date, count: Int, durationMinutes: Int, mode: CountMode = .manual) {
        self.date = date
        self.count = count
        self.durationMinutes = durationMinutes
        self.modeRaw = mode.rawValue
    }

    var mode: CountMode {
        get { CountMode(rawValue: modeRaw) ?? .manual }
        set { modeRaw = newValue.rawValue }
    }

    enum CountMode: String, Codable {
        case manual = "手动"
        case timed = "计时"
    }
}
