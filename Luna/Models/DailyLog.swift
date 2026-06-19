import Foundation
import SwiftData

@Model
final class DailyLog {
    var date: Date
    var moodRaw: String?
    var symptomsRaw: String?
    var weight: Double?
    var temperature: Double?
    var dischargeRaw: String?
    var hadSex: Bool = false
    var painLevel: Int?
    var notes: String?

    var mood: Mood? {
        get { moodRaw.flatMap { Mood(rawValue: $0) } }
        set { moodRaw = newValue?.rawValue }
    }

    var symptoms: [Symptom] {
        get {
            guard let raw = symptomsRaw, !raw.isEmpty else { return [] }
            return raw.split(separator: ",").compactMap { Symptom(rawValue: String($0)) }
        }
        set {
            symptomsRaw = newValue.map(\.rawValue).joined(separator: ",")
        }
    }

    var discharge: DischargeType? {
        get { dischargeRaw.flatMap { DischargeType(rawValue: $0) } }
        set { dischargeRaw = newValue?.rawValue }
    }

    init(date: Date) {
        self.date = Calendar.current.startOfDay(for: date)
    }
}
