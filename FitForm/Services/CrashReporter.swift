import Foundation
import os.log

/// Captures uncaught exceptions and signals for crash reports stored on-device.
final class CrashReporter: @unchecked Sendable {

    static let shared = CrashReporter()

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Crash")
    private let crashLogDirectory: URL

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        crashLogDirectory = docs.appendingPathComponent("CrashLogs", isDirectory: true)
        try? FileManager.default.createDirectory(at: crashLogDirectory, withIntermediateDirectories: true)
    }

    func install() {
        NSSetUncaughtExceptionHandler { exception in
            CrashReporter.shared.handleException(exception)
        }

        signal(SIGABRT) { _ in CrashReporter.shared.handleSignal("SIGABRT") }
        signal(SIGSEGV) { _ in CrashReporter.shared.handleSignal("SIGSEGV") }
        signal(SIGBUS) { _ in CrashReporter.shared.handleSignal("SIGBUS") }
        signal(SIGFPE) { _ in CrashReporter.shared.handleSignal("SIGFPE") }
        signal(SIGILL) { _ in CrashReporter.shared.handleSignal("SIGILL") }

        logger.info("Crash reporter installed")
    }

    private func handleException(_ exception: NSException) {
        let report = buildReport(
            type: "Exception",
            name: exception.name.rawValue,
            reason: exception.reason ?? "Unknown",
            callStack: exception.callStackSymbols
        )
        saveReport(report)
    }

    private func handleSignal(_ signal: String) {
        let report = buildReport(
            type: "Signal",
            name: signal,
            reason: "Process received \(signal)",
            callStack: Thread.callStackSymbols
        )
        saveReport(report)
    }

    private func buildReport(type: String, name: String, reason: String, callStack: [String]) -> String {
        """
        FitForm Crash Report
        ====================
        Date: \(ISO8601DateFormatter().string(from: Date()))
        Type: \(type)
        Name: \(name)
        Reason: \(reason)

        Call Stack:
        \(callStack.joined(separator: "\n"))

        Device Info:
        \(deviceInfo())
        """
    }

    private func deviceInfo() -> String {
        let processInfo = ProcessInfo.processInfo
        return """
        OS: \(processInfo.operatingSystemVersionString)
        Memory: \(processInfo.physicalMemory / 1_073_741_824) GB
        Processors: \(processInfo.processorCount)
        """
    }

    private func saveReport(_ report: String) {
        let timestamp = Int(Date().timeIntervalSince1970)
        let url = crashLogDirectory.appendingPathComponent("crash_\(timestamp).log")

        do {
            try report.write(to: url, atomically: true, encoding: .utf8)
            logger.error("Crash report saved: \(url.lastPathComponent)")
        } catch {
            logger.error("Failed to save crash report: \(error.localizedDescription)")
        }
    }

    func fetchReports() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(
            at: crashLogDirectory,
            includingPropertiesForKeys: [.creationDateKey],
            options: .skipsHiddenFiles
        )) ?? []
    }

    func clearReports() {
        for url in fetchReports() {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
