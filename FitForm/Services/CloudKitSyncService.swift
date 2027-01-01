import Foundation
import CloudKit
import os

/// Syncs workout history across devices via iCloud.
@Observable
final class CloudKitSyncService {

    var isSyncing = false
    var lastSyncDate: Date?
    var syncError: String?

    private let container = CKContainer.default()
    private let database: CKDatabase
    private let recordType = "WorkoutRecord"
    private let logger = AppLogger.healthKit

    init() {
        database = container.privateCloudDatabase
        lastSyncDate = UserDefaults.standard.object(forKey: "lastCloudKitSync") as? Date
    }

    // MARK: - Account Status

    func checkAccountStatus() async -> Bool {
        do {
            let status = try await container.accountStatus()
            return status == .available
        } catch {
            logger.error("CloudKit account check failed: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Upload

    func uploadWorkout(
        id: UUID,
        exerciseType: String,
        reps: Int,
        formScore: Double,
        calories: Double,
        duration: TimeInterval,
        startTime: Date
    ) async {
        let recordID = CKRecord.ID(recordName: id.uuidString)
        let record = CKRecord(recordType: recordType, recordID: recordID)
        record["exerciseType"] = exerciseType as CKRecordValue
        record["reps"] = reps as CKRecordValue
        record["formScore"] = formScore as CKRecordValue
        record["calories"] = calories as CKRecordValue
        record["duration"] = duration as CKRecordValue
        record["startTime"] = startTime as CKRecordValue

        do {
            _ = try await database.save(record)
            logger.info("Uploaded workout \(id.uuidString)")
        } catch {
            logger.error("Upload failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetch

    func fetchWorkouts() async -> [CKRecord] {
        isSyncing = true
        defer { isSyncing = false }

        let predicate = NSPredicate(value: true)
        let query = CKQuery(recordType: recordType, predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]

        do {
            let (results, _) = try await database.records(matching: query, resultsLimit: 100)
            let records = results.compactMap { try? $0.1.get() }
            lastSyncDate = Date()
            UserDefaults.standard.set(lastSyncDate, forKey: "lastCloudKitSync")
            syncError = nil
            logger.info("Fetched \(records.count) workouts from iCloud")
            return records
        } catch {
            syncError = error.localizedDescription
            logger.error("Fetch failed: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Delete

    func deleteWorkout(id: UUID) async {
        let recordID = CKRecord.ID(recordName: id.uuidString)
        do {
            try await database.deleteRecord(withID: recordID)
            logger.info("Deleted workout \(id.uuidString) from iCloud")
        } catch {
            logger.error("Delete failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Subscription

    func subscribeToChanges() async {
        let subscription = CKQuerySubscription(
            recordType: recordType,
            predicate: NSPredicate(value: true),
            options: [.firesOnRecordCreation, .firesOnRecordUpdate, .firesOnRecordDeletion]
        )

        let info = CKSubscription.NotificationInfo()
        info.shouldSendContentAvailable = true
        subscription.notificationInfo = info

        do {
            _ = try await database.save(subscription)
            logger.info("Subscribed to CloudKit changes")
        } catch {
            logger.error("Subscription failed: \(error.localizedDescription)")
        }
    }
}
