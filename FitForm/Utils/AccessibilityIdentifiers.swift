import Foundation

/// Centralized accessibility identifiers for UI testing.
enum AccessibilityID {

    enum ExerciseLibrary {
        static let searchField = "exercise_library_search"
        static let filterAll = "exercise_filter_all"
        static func exerciseCard(_ exercise: String) -> String { "exercise_card_\(exercise)" }
        static func filterChip(_ muscle: String) -> String { "exercise_filter_\(muscle)" }
    }

    enum Workout {
        static let timerLabel = "workout_timer"
        static let repCounter = "workout_rep_counter"
        static let formGrade = "workout_form_grade"
        static let calorieLabel = "workout_calories"
        static let pauseButton = "workout_pause"
        static let resumeButton = "workout_resume"
        static let finishButton = "workout_finish"
        static let exerciseName = "workout_exercise_name"
        static let countdownLabel = "workout_countdown"
    }

    enum Summary {
        static let totalReps = "summary_total_reps"
        static let avgForm = "summary_avg_form"
        static let calories = "summary_calories"
        static let sets = "summary_sets"
        static let saveButton = "summary_save"
        static let discardButton = "summary_discard"
    }

    enum History {
        static let workoutList = "history_workout_list"
        static let exportButton = "history_export"
        static let emptyState = "history_empty"
        static func statCard(_ title: String) -> String { "history_stat_\(title)" }
        static func workoutRow(_ id: String) -> String { "history_workout_\(id)" }
    }

    enum Settings {
        static let countdownStepper = "settings_countdown"
        static let restStepper = "settings_rest"
        static let audioToggle = "settings_audio"
        static let hapticToggle = "settings_haptic"
        static let voiceToggle = "settings_voice"
        static let skeletonToggle = "settings_skeleton"
        static let formFeedbackToggle = "settings_form_feedback"
        static let repCounterToggle = "settings_rep_counter"
        static let calorieToggle = "settings_calorie"
        static let strictnessPicker = "settings_strictness"
        static let healthKitToggle = "settings_healthkit"
    }

    enum Tabs {
        static let workout = "tab_workout"
        static let history = "tab_history"
        static let settings = "tab_settings"
    }
}
