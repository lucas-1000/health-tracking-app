import Foundation
import HealthKit

struct GlucoseReading: Identifiable {
    let id = UUID()
    let value: Double
    let unit: String
    let date: Date
    let source: String
}

struct HealthSample: Codable {
    let type: String
    let value: Double
    let unit: String
    let startDate: String
    let endDate: String
    let source: String
    let metadata: [String: String]?
}

@MainActor
class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()
    @Published var isAuthorized = false
    @Published var latestGlucose: GlucoseReading?

    // Health data types to read
    private let healthTypesToRead: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .bloodGlucose)!,
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
    ]

    init() {
        checkAuthorization()
    }

    func checkAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }

        // Check if we have authorization
        let glucoseType = HKObjectType.quantityType(forIdentifier: .bloodGlucose)!
        let status = healthStore.authorizationStatus(for: glucoseType)
        isAuthorized = (status == .sharingAuthorized)

        if isAuthorized {
            fetchLatestGlucose()
        }
    }

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }

        do {
            try await healthStore.requestAuthorization(toShare: [], read: healthTypesToRead)
            isAuthorized = true
            fetchLatestGlucose()
        } catch {
            print("Error requesting HealthKit authorization: \(error.localizedDescription)")
            isAuthorized = false
        }
    }

    func fetchLatestGlucose() {
        guard let glucoseType = HKQuantityType.quantityType(forIdentifier: .bloodGlucose) else {
            return
        }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: glucoseType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] _, results, error in
            guard let self = self, let sample = results?.first as? HKQuantitySample else {
                return
            }

            let value = sample.quantity.doubleValue(for: HKUnit(from: "mg/dL"))
            let reading = GlucoseReading(
                value: value,
                unit: "mg/dL",
                date: sample.startDate,
                source: sample.sourceRevision.source.name
            )

            Task { @MainActor in
                self.latestGlucose = reading
            }
        }

        healthStore.execute(query)
    }

    func fetchHealthData(since date: Date) async -> [HealthSample] {
        var allSamples: [HealthSample] = []

        // Fetch glucose
        if let glucoseSamples = await fetchGlucoseSamples(since: date) {
            allSamples.append(contentsOf: glucoseSamples)
        }

        // Fetch heart rate
        if let heartRateSamples = await fetchQuantitySamples(
            identifier: .heartRate,
            unit: HKUnit.count().unitDivided(by: .minute()),
            unitString: "bpm",
            typeName: "HeartRate",
            since: date
        ) {
            allSamples.append(contentsOf: heartRateSamples)
        }

        // Fetch steps
        if let stepsSamples = await fetchQuantitySamples(
            identifier: .stepCount,
            unit: HKUnit.count(),
            unitString: "count",
            typeName: "Steps",
            since: date
        ) {
            allSamples.append(contentsOf: stepsSamples)
        }

        // Fetch active energy
        if let energySamples = await fetchQuantitySamples(
            identifier: .activeEnergyBurned,
            unit: HKUnit.kilocalorie(),
            unitString: "kcal",
            typeName: "ActiveEnergyBurned",
            since: date
        ) {
            allSamples.append(contentsOf: energySamples)
        }

        // Fetch body mass (weight)
        if let weightSamples = await fetchQuantitySamples(
            identifier: .bodyMass,
            unit: HKUnit.gramUnit(with: .kilo),
            unitString: "kg",
            typeName: "BodyMass",
            since: date
        ) {
            allSamples.append(contentsOf: weightSamples)
        }

        return allSamples
    }

    private func fetchGlucoseSamples(since date: Date) async -> [HealthSample]? {
        return await fetchQuantitySamples(
            identifier: .bloodGlucose,
            unit: HKUnit(from: "mg/dL"),
            unitString: "mg/dL",
            typeName: "BloodGlucose",
            since: date
        )
    }

    private func fetchQuantitySamples(
        identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        unitString: String,
        typeName: String,
        since date: Date
    ) async -> [HealthSample]? {
        guard let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) else {
            return nil
        }

        return await withCheckedContinuation { continuation in
            let predicate = HKQuery.predicateForSamples(withStart: date, end: Date(), options: .strictStartDate)
            let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

            let query = HKSampleQuery(
                sampleType: quantityType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, results, error in
                if let error = error {
                    print("Error fetching \(typeName): \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                    return
                }

                guard let samples = results as? [HKQuantitySample] else {
                    continuation.resume(returning: nil)
                    return
                }

                let healthSamples = samples.map { sample in
                    let value = sample.quantity.doubleValue(for: unit)
                    let iso8601 = ISO8601DateFormatter()
                    iso8601.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

                    return HealthSample(
                        type: typeName,
                        value: value,
                        unit: unitString,
                        startDate: iso8601.string(from: sample.startDate),
                        endDate: iso8601.string(from: sample.endDate),
                        source: sample.sourceRevision.source.name,
                        metadata: nil
                    )
                }

                continuation.resume(returning: healthSamples)
            }

            healthStore.execute(query)
        }
    }
}
