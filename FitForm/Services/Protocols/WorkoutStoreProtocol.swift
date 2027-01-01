import Foundation

/// Abstraction for workout persistence.
protocol WorkoutStoreProtocol {
    func saveSession(_ session: WorkoutSession) throws
    func fetchSessions() throws -> [WorkoutSession]
    func deleteSession(_ session: WorkoutSession) throws
    func deleteAllSessions() throws
    func exportAsJSON(sessions: [WorkoutSession]) throws -> Data
}
