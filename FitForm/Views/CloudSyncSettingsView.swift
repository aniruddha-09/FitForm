import SwiftUI

/// CloudKit sync settings and status view.
struct CloudSyncSettingsView: View {

    @State private var syncService = CloudKitSyncService()
    @State private var isCloudAvailable = false
    @State private var isSyncEnabled = UserDefaults.standard.bool(forKey: "cloudSyncEnabled")

    var body: some View {
        Form {
            Section {
                Toggle("Enable iCloud Sync", isOn: $isSyncEnabled)
                    .onChange(of: isSyncEnabled) { _, newValue in
                        UserDefaults.standard.set(newValue, forKey: "cloudSyncEnabled")
                        if newValue {
                            Task { await syncService.subscribeToChanges() }
                        }
                    }
            } footer: {
                Text("Sync your workout history across all your Apple devices via iCloud.")
            }

            Section("Status") {
                HStack {
                    Text("iCloud Account")
                    Spacer()
                    Text(isCloudAvailable ? "Available" : "Not Available")
                        .foregroundStyle(isCloudAvailable ? .green : .red)
                }

                HStack {
                    Text("Last Sync")
                    Spacer()
                    if let date = syncService.lastSyncDate {
                        Text(date, style: .relative)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Never")
                            .foregroundStyle(.secondary)
                    }
                }

                if syncService.isSyncing {
                    HStack {
                        ProgressView()
                        Text("Syncing…")
                            .foregroundStyle(.secondary)
                    }
                }

                if let error = syncService.syncError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            if isSyncEnabled {
                Section {
                    Button("Sync Now") {
                        Task { _ = await syncService.fetchWorkouts() }
                    }
                    .disabled(syncService.isSyncing || !isCloudAvailable)
                }
            }
        }
        .navigationTitle("iCloud Sync")
        .task {
            isCloudAvailable = await syncService.checkAccountStatus()
        }
    }
}
