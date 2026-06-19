import Testing
@testable import Luna
import Foundation

struct PredictionEngineTests {
    let engine = PredictionEngine()

    @Test func predictWithDefaultSettings() {
        let today = Calendar.current.startOfDay(for: Date())
        let settings = UserSettings(
            currentMode: .period,
            cycleLength: 28,
            periodLength: 5,
            lastPeriodStart: Calendar.current.date(byAdding: .day, value: -14, to: today)!
        )

        let result = engine.predict(from: [], settings: settings)

        #expect(result != nil)
        if let result {
            let daysUntil = Calendar.current.dateComponents([.day], from: today, to: result.predictedStart).day!
            #expect(daysUntil == 14)
        }
    }

    @Test func currentPhaseDetection() {
        let today = Date()
        let settings = UserSettings(
            currentMode: .period,
            cycleLength: 28,
            periodLength: 5,
            lastPeriodStart: today
        )

        let activeCycle = Cycle(startDate: today)
        let phase = engine.currentPhase(for: today, cycles: [activeCycle], settings: settings)

        #expect(phase == .menstrual)
    }

    @Test func ovulationDateCalculation() {
        let lastStart = Calendar.current.date(byAdding: .day, value: -20, to: Date())!
        let settings = UserSettings(
            currentMode: .period,
            cycleLength: 28,
            periodLength: 5,
            lastPeriodStart: lastStart
        )

        let result = engine.predict(from: [], settings: settings)

        #expect(result != nil)
        if let result {
            let daysBetween = Calendar.current.dateComponents([.day], from: result.ovulationDate, to: result.predictedStart).day!
            #expect(daysBetween == 14)
        }
    }
}
