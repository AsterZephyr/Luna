import Foundation
import SwiftData

struct PredictionResult {
    let predictedStart: Date
    let earliestStart: Date
    let latestStart: Date
    let confidence: Double
    let ovulationDate: Date
    let fertileWindowStart: Date
    let fertileWindowEnd: Date
}

@Observable
final class PredictionEngine {
    private let calendar = Calendar.current

    func predict(from cycles: [Cycle], settings: UserSettings) -> PredictionResult? {
        let completedCycles = cycles
            .filter { $0.endDate != nil }
            .sorted { $0.startDate < $1.startDate }

        let lastCycleStart: Date
        let avgCycleLength: Double
        let stdDev: Double

        if completedCycles.count >= 2 {
            let recentCycles = Array(completedCycles.suffix(6))
            let cycleLengths = calculateCycleLengths(from: recentCycles)
            let weights = generateWeights(count: cycleLengths.count)

            let weightedSum = zip(cycleLengths, weights).reduce(0.0) { $0 + Double($1.0) * $1.1 }
            let totalWeight = weights.reduce(0, +)
            avgCycleLength = weightedSum / totalWeight
            stdDev = calculateStdDev(cycleLengths)
            lastCycleStart = recentCycles.last!.startDate
        } else {
            avgCycleLength = Double(settings.cycleLength)
            stdDev = 2.0
            lastCycleStart = settings.lastPeriodStart
        }

        let predictedStart = addDays(Int(avgCycleLength.rounded()), to: lastCycleStart)
        let earliestStart = addDays(Int((avgCycleLength - stdDev).rounded()), to: lastCycleStart)
        let latestStart = addDays(Int((avgCycleLength + stdDev).rounded()), to: lastCycleStart)

        let confidence = min(0.95, max(0.5, 1.0 - stdDev / avgCycleLength))

        let ovulationDate = addDays(-14, to: predictedStart)
        let fertileStart = addDays(-5, to: ovulationDate)
        let fertileEnd = addDays(1, to: ovulationDate)

        return PredictionResult(
            predictedStart: predictedStart,
            earliestStart: earliestStart,
            latestStart: latestStart,
            confidence: confidence,
            ovulationDate: ovulationDate,
            fertileWindowStart: fertileStart,
            fertileWindowEnd: fertileEnd
        )
    }

    func currentPhase(for date: Date, cycles: [Cycle], settings: UserSettings) -> CyclePhase {
        let today = calendar.startOfDay(for: date)

        if let activeCycle = cycles.first(where: { $0.isActive }) {
            let daysSinceStart = calendar.dateComponents([.day], from: calendar.startOfDay(for: activeCycle.startDate), to: today).day ?? 0
            if daysSinceStart < settings.periodLength {
                return .menstrual
            }
        }

        for cycle in cycles where !cycle.isActive {
            let cycleStart = calendar.startOfDay(for: cycle.startDate)
            let periodEnd = addDays(settings.periodLength, to: cycleStart)
            if today >= cycleStart && today < periodEnd {
                return .menstrual
            }
        }

        guard let prediction = predict(from: cycles, settings: settings) else {
            return .follicular
        }

        if today >= prediction.fertileWindowStart && today <= prediction.fertileWindowEnd {
            return .ovulation
        }

        let daysToPeriod = calendar.dateComponents([.day], from: today, to: prediction.predictedStart).day ?? 0
        if daysToPeriod <= 14 && daysToPeriod > 0 {
            return .luteal
        }

        return .follicular
    }

    func daysUntilNextPeriod(cycles: [Cycle], settings: UserSettings) -> Int? {
        guard let prediction = predict(from: cycles, settings: settings) else { return nil }
        let today = calendar.startOfDay(for: Date())
        let days = calendar.dateComponents([.day], from: today, to: prediction.predictedStart).day
        return days
    }

    private func calculateCycleLengths(from cycles: [Cycle]) -> [Int] {
        guard cycles.count >= 2 else { return [] }
        var lengths: [Int] = []
        for i in 1..<cycles.count {
            let length = calendar.dateComponents([.day], from: cycles[i-1].startDate, to: cycles[i].startDate).day ?? 28
            lengths.append(length)
        }
        return lengths
    }

    private func generateWeights(count: Int) -> [Double] {
        (0..<count).map { Double($0 + 1) }
    }

    private func calculateStdDev(_ values: [Int]) -> Double {
        guard values.count > 1 else { return 2.0 }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        let variance = values.map { pow(Double($0) - mean, 2) }.reduce(0, +) / Double(values.count - 1)
        return sqrt(variance)
    }

    private func addDays(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }
}
