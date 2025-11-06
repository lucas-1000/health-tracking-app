import SwiftUI
import BackgroundTasks

@main
struct HealthSyncApp: App {
    @StateObject private var healthKitManager = HealthKitManager()
    @StateObject private var syncManager = SyncManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthKitManager)
                .environmentObject(syncManager)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            switch newPhase {
            case .active:
                // App became active - schedule background sync
                print("📱 App became active - scheduling background sync")
                syncManager.scheduleBackgroundSync()
            case .background:
                // App moved to background - ensure sync is scheduled
                print("📱 App moved to background - ensuring sync is scheduled")
                syncManager.scheduleBackgroundSync()
            case .inactive:
                break
            @unknown default:
                break
            }
        }
    }
}
