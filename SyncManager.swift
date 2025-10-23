import Foundation
import BackgroundTasks

struct SyncRequest: Codable {
    let userId: String
    let samples: [HealthSample]
}

struct SyncResponse: Codable {
    let success: Bool
    let inserted: Int
    let total: Int
}

@MainActor
class SyncManager: ObservableObject {
    @Published var lastSyncDate: Date?
    @Published var syncStatus: String = ""

    private let lastSyncKey = "lastSyncDate"
    private let backgroundTaskIdentifier = "com.healthsync.refresh"

    init() {
        // Load last sync date
        if let timestamp = UserDefaults.standard.object(forKey: lastSyncKey) as? Date {
            lastSyncDate = timestamp
        }

        // Register background task
        registerBackgroundTask()
    }

    func syncNow(healthKitManager: HealthKitManager, apiUrl: String, apiSecret: String, userId: String) async {
        guard !apiUrl.isEmpty, !apiSecret.isEmpty, !userId.isEmpty else {
            syncStatus = "Configuration missing"
            return
        }

        syncStatus = "Syncing..."

        do {
            // Determine since date (last sync or 7 days ago)
            let sinceDate = lastSyncDate ?? Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()

            // Fetch health data
            let samples = await healthKitManager.fetchHealthData(since: sinceDate)

            if samples.isEmpty {
                syncStatus = "No new data to sync"
                return
            }

            // Sync to backend
            let success = await syncToBackend(
                samples: samples,
                userId: userId,
                apiUrl: apiUrl,
                apiSecret: apiSecret
            )

            if success {
                lastSyncDate = Date()
                UserDefaults.standard.set(lastSyncDate, forKey: lastSyncKey)
                syncStatus = "Synced \(samples.count) samples"
            } else {
                syncStatus = "Sync failed"
            }
        } catch {
            syncStatus = "Error: \(error.localizedDescription)"
        }

        // Clear status after 3 seconds
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            syncStatus = ""
        }
    }

    private func syncToBackend(samples: [HealthSample], userId: String, apiUrl: String, apiSecret: String) async -> Bool {
        guard let url = URL(string: "\(apiUrl)/api/health/sync") else {
            print("Invalid API URL")
            return false
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiSecret, forHTTPHeaderField: "X-API-Secret")
        request.timeoutInterval = 30

        let syncRequest = SyncRequest(userId: userId, samples: samples)

        do {
            let encoder = JSONEncoder()
            request.httpBody = try encoder.encode(syncRequest)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response")
                return false
            }

            if httpResponse.statusCode == 200 {
                let decoder = JSONDecoder()
                let syncResponse = try decoder.decode(SyncResponse.self, from: data)
                print("✅ Sync successful: \(syncResponse.inserted) new samples")
                return true
            } else {
                print("❌ Sync failed with status code: \(httpResponse.statusCode)")
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Response: \(responseString)")
                }
                return false
            }
        } catch {
            print("❌ Sync error: \(error.localizedDescription)")
            return false
        }
    }

    private func registerBackgroundTask() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: backgroundTaskIdentifier, using: nil) { task in
            self.handleBackgroundSync(task: task as! BGAppRefreshTask)
        }
    }

    func scheduleBackgroundSync() {
        let request = BGAppRefreshTaskRequest(identifier: backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 3600) // 1 hour from now

        do {
            try BGTaskScheduler.shared.submit(request)
            print("✅ Background sync scheduled")
        } catch {
            print("❌ Could not schedule background sync: \(error)")
        }
    }

    private func handleBackgroundSync(task: BGAppRefreshTask) {
        // Schedule the next background sync
        scheduleBackgroundSync()

        Task {
            // Perform sync
            // Note: You'll need to store apiUrl, apiSecret, userId in UserDefaults
            // to access them in background
            // ... sync logic here ...

            task.setTaskCompleted(success: true)
        }
    }
}
