import Foundation
import HealthKit

final class HealthKitService {
    static let shared = HealthKitService()
    private let store = HKHealthStore()
    private init() {}

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }

        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.bodyMass),
            HKQuantityType(.stepCount),
            HKQuantityType(.bodyTemperature)
        ]

        let writeTypes: Set<HKSampleType> = [
            HKCategoryType(.menstrualFlow),
            HKQuantityType(.bodyMass),
            HKQuantityType(.bodyTemperature)
        ]

        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
            return true
        } catch {
            return false
        }
    }

    func writeMenstrualFlow(date: Date, flow: HKCategoryValueMenstrualFlow) async {
        guard isAvailable else { return }

        let type = HKCategoryType(.menstrualFlow)
        let sample = HKCategorySample(
            type: type,
            value: flow.rawValue,
            start: date,
            end: date
        )

        do {
            try await store.save(sample)
        } catch {}
    }

    func writeWeight(kg: Double, date: Date) async {
        guard isAvailable else { return }

        let type = HKQuantityType(.bodyMass)
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)

        do {
            try await store.save(sample)
        } catch {}
    }

    func writeTemperature(celsius: Double, date: Date) async {
        guard isAvailable else { return }

        let type = HKQuantityType(.bodyTemperature)
        let quantity = HKQuantity(unit: .degreeCelsius(), doubleValue: celsius)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)

        do {
            try await store.save(sample)
        } catch {}
    }

    func readLatestWeight() async -> Double? {
        guard isAvailable else { return nil }

        let type = HKQuantityType(.bodyMass)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        return await withCheckedContinuation { continuation in
            let q = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: sample.quantity.doubleValue(for: .gramUnit(with: .kilo)))
            }
            store.execute(q)
        }
    }

    func readTodaySteps() async -> Int? {
        guard isAvailable else { return nil }

        let type = HKQuantityType(.stepCount)
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date())

        return await withCheckedContinuation { continuation in
            let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                guard let sum = result?.sumQuantity() else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: Int(sum.doubleValue(for: .count())))
            }
            store.execute(q)
        }
    }
}
