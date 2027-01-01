import os.log

/// Centralized logging with categorized subsystem loggers.
enum AppLogger {
    static let subsystem = "com.aniruddha09.FitForm"

    static let general = Logger(subsystem: subsystem, category: "General")
    static let camera = Logger(subsystem: subsystem, category: "Camera")
    static let pose = Logger(subsystem: subsystem, category: "PoseDetection")
    static let exercise = Logger(subsystem: subsystem, category: "Exercise")
    static let form = Logger(subsystem: subsystem, category: "FormAnalysis")
    static let health = Logger(subsystem: subsystem, category: "HealthKit")
    static let data = Logger(subsystem: subsystem, category: "Data")
    static let ui = Logger(subsystem: subsystem, category: "UI")
    static let performance = Logger(subsystem: subsystem, category: "Performance")
}
