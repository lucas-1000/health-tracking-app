import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @EnvironmentObject var syncManager: SyncManager
    @AppStorage("apiUrl") private var apiUrl: String = ""
    @AppStorage("apiSecret") private var apiSecret: String = ""
    @AppStorage("userId") private var userId: String = ""
    @State private var showingSettings = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Status
                StatusCard(
                    healthKitAuthorized: healthKitManager.isAuthorized,
                    lastSyncDate: syncManager.lastSyncDate,
                    syncStatus: syncManager.syncStatus
                )

                // Health Metrics
                ScrollView {
                    VStack(spacing: 12) {
                        // Glucose Reading
                        if let latestGlucose = healthKitManager.latestGlucose {
                            GlucoseCard(reading: latestGlucose)
                        }

                        // Heart Rate
                        if let heartRate = healthKitManager.latestHeartRate {
                            MetricCard(metric: heartRate, icon: "heart.fill", color: .red)
                        }

                        // Steps
                        if let steps = healthKitManager.latestSteps {
                            MetricCard(metric: steps, icon: "figure.walk", color: .green)
                        }

                        // Active Energy
                        if let energy = healthKitManager.latestActiveEnergy {
                            MetricCard(metric: energy, icon: "flame.fill", color: .orange)
                        }

                        // Weight
                        if let weight = healthKitManager.latestWeight {
                            MetricCard(metric: weight, icon: "scalemass.fill", color: .purple)
                        }
                    }
                }

                // Actions
                VStack(spacing: 12) {
                    if !healthKitManager.isAuthorized {
                        Button(action: {
                            Task {
                                await healthKitManager.requestAuthorization()
                            }
                        }) {
                            Label("Authorize HealthKit", systemImage: "heart.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Button(action: {
                        Task {
                            await syncManager.syncNow(
                                healthKitManager: healthKitManager,
                                apiUrl: apiUrl,
                                apiSecret: apiSecret,
                                userId: userId
                            )
                        }
                    }) {
                        Label("Sync Now", systemImage: "arrow.triangle.2.circlepath")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!healthKitManager.isAuthorized || apiUrl.isEmpty || apiSecret.isEmpty || userId.isEmpty)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("HealthSync")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView(apiUrl: $apiUrl, apiSecret: $apiSecret, userId: $userId)
            }
        }
    }
}

struct StatusCard: View {
    let healthKitAuthorized: Bool
    let lastSyncDate: Date?
    let syncStatus: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: healthKitAuthorized ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(healthKitAuthorized ? .green : .red)
                Text("HealthKit")
                Spacer()
                Text(healthKitAuthorized ? "Authorized" : "Not Authorized")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            HStack {
                Image(systemName: "clock")
                Text("Last Sync")
                Spacer()
                if let date = lastSyncDate {
                    Text(date, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Never")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if !syncStatus.isEmpty {
                Text(syncStatus)
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct GlucoseCard: View {
    let reading: GlucoseReading

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Glucose", systemImage: "drop.fill")
                .font(.headline)
                .foregroundColor(.blue)

            HStack(alignment: .firstTextBaseline) {
                Text("\(Int(reading.value))")
                    .font(.system(size: 48, weight: .bold))
                Text(reading.unit)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }

            HStack {
                Text(reading.date, style: .date)
                Text("•")
                Text(reading.date, style: .time)
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBlue).opacity(0.1))
        .cornerRadius(12)
    }
}

struct MetricCard: View {
    let metric: HealthMetric
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Label(metric.type, systemImage: icon)
                    .font(.headline)
                    .foregroundColor(color)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(formatValue(metric.value))
                        .font(.system(size: 36, weight: .bold))
                    Text(metric.unit)
                        .font(.body)
                        .foregroundColor(.secondary)
                }

                Text("Today")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(color.opacity(0.3))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }

    private func formatValue(_ value: Double) -> String {
        if metric.type == "Steps" || metric.type == "Active Energy" {
            return String(format: "%.0f", value)
        } else if metric.type == "Weight" {
            return String(format: "%.1f", value)
        } else {
            return String(format: "%.0f", value)
        }
    }
}

struct SettingsView: View {
    @Binding var apiUrl: String
    @Binding var apiSecret: String
    @Binding var userId: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("API Configuration")) {
                    TextField("API URL", text: $apiUrl)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)

                    SecureField("API Secret", text: $apiSecret)
                        .textContentType(.password)

                    TextField("User ID", text: $userId)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }

                Section(header: Text("Example")) {
                    Text("API URL: https://your-service.run.app")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("User ID: Can be any unique identifier (e.g., email or UUID)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(HealthKitManager())
        .environmentObject(SyncManager())
}
