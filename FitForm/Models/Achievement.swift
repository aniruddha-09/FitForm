import Foundation
import SwiftUI

/// Gamification — badges earned by hitting milestones.
struct Achievement: Identifiable, Codable, Equatable {

    let id: String
    let title: String
    let description: String
    let icon: String
    let category: Category
    let threshold: Int
    var unlockedDate: Date?

    var isUnlocked: Bool { unlockedDate != nil }

    enum Category: String, Codable, CaseIterable {
        case streak
        case reps
        case workouts
        case form
        case calories

        var color: Color {
            switch self {
            case .streak: .orange
            case .reps: .blue
            case .workouts: .green
            case .form: .purple
            case .calories: .red
            }
        }
    }

    // MARK: - All Achievements

    static let all: [Achievement] = [
        // Streak
        Achievement(id: "streak_3", title: "On Fire", description: "3-day workout streak", icon: "flame.fill", category: .streak, threshold: 3),
        Achievement(id: "streak_7", title: "Week Warrior", description: "7-day workout streak", icon: "flame.fill", category: .streak, threshold: 7),
        Achievement(id: "streak_30", title: "Monthly Master", description: "30-day workout streak", icon: "flame.fill", category: .streak, threshold: 30),

        // Reps
        Achievement(id: "reps_100", title: "Century Club", description: "100 total reps", icon: "repeat", category: .reps, threshold: 100),
        Achievement(id: "reps_500", title: "Rep Machine", description: "500 total reps", icon: "repeat", category: .reps, threshold: 500),
        Achievement(id: "reps_1000", title: "Iron Will", description: "1,000 total reps", icon: "repeat", category: .reps, threshold: 1000),
        Achievement(id: "reps_5000", title: "Unstoppable", description: "5,000 total reps", icon: "repeat", category: .reps, threshold: 5000),

        // Workouts
        Achievement(id: "workouts_1", title: "First Steps", description: "Complete your first workout", icon: "figure.walk", category: .workouts, threshold: 1),
        Achievement(id: "workouts_10", title: "Dedicated", description: "Complete 10 workouts", icon: "figure.strengthtraining.traditional", category: .workouts, threshold: 10),
        Achievement(id: "workouts_50", title: "Fitness Fanatic", description: "Complete 50 workouts", icon: "trophy.fill", category: .workouts, threshold: 50),
        Achievement(id: "workouts_100", title: "Legend", description: "Complete 100 workouts", icon: "crown.fill", category: .workouts, threshold: 100),

        // Form
        Achievement(id: "form_perfect", title: "Perfect Form", description: "Score A+ on a rep", icon: "checkmark.seal.fill", category: .form, threshold: 98),
        Achievement(id: "form_consistent", title: "Consistent", description: "Average 80%+ form in a workout", icon: "chart.line.uptrend.xyaxis", category: .form, threshold: 80),
        Achievement(id: "form_master", title: "Form Master", description: "Average 90%+ form in 10 workouts", icon: "star.fill", category: .form, threshold: 90),

        // Calories
        Achievement(id: "cal_100", title: "Warm Up", description: "Burn 100 calories total", icon: "flame", category: .calories, threshold: 100),
        Achievement(id: "cal_1000", title: "Calorie Crusher", description: "Burn 1,000 calories total", icon: "flame.fill", category: .calories, threshold: 1000),
        Achievement(id: "cal_5000", title: "Inferno", description: "Burn 5,000 calories total", icon: "flame.fill", category: .calories, threshold: 5000)
    ]
}

/// Tracks streak and unlocked achievements in UserDefaults.
@Observable
final class AchievementManager {

    var achievements: [Achievement] = []
    var currentStreak: Int = 0
    var longestStreak: Int = 0

    private let storageKey = "unlockedAchievements"
    private let streakKey = "currentStreak"
    private let lastWorkoutDateKey = "lastWorkoutDate"
    private let longestStreakKey = "longestStreak"

    init() {
        loadAchievements()
        calculateStreak()
    }

    func checkAchievements(totalWorkouts: Int, totalReps: Int, totalCalories: Double, bestFormScore: Double, avgFormInWorkout: Double) -> [Achievement] {
        var newlyUnlocked: [Achievement] = []

        for index in achievements.indices where !achievements[index].isUnlocked {
            let a = achievements[index]
            var shouldUnlock = false

            switch a.category {
            case .streak:
                shouldUnlock = currentStreak >= a.threshold
            case .reps:
                shouldUnlock = totalReps >= a.threshold
            case .workouts:
                shouldUnlock = totalWorkouts >= a.threshold
            case .form:
                if a.id == "form_perfect" {
                    shouldUnlock = bestFormScore >= Double(a.threshold)
                } else {
                    shouldUnlock = avgFormInWorkout >= Double(a.threshold)
                }
            case .calories:
                shouldUnlock = Int(totalCalories) >= a.threshold
            }

            if shouldUnlock {
                achievements[index].unlockedDate = Date()
                newlyUnlocked.append(achievements[index])
            }
        }

        if !newlyUnlocked.isEmpty {
            saveAchievements()
        }

        return newlyUnlocked
    }

    func recordWorkoutDate() {
        let today = Calendar.current.startOfDay(for: Date())
        let lastDate = UserDefaults.standard.object(forKey: lastWorkoutDateKey) as? Date

        if let last = lastDate {
            let lastDay = Calendar.current.startOfDay(for: last)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if daysBetween == 1 {
                currentStreak += 1
            } else if daysBetween > 1 {
                currentStreak = 1
            }
            // daysBetween == 0: same day, no change
        } else {
            currentStreak = 1
        }

        longestStreak = max(longestStreak, currentStreak)
        UserDefaults.standard.set(today, forKey: lastWorkoutDateKey)
        UserDefaults.standard.set(currentStreak, forKey: streakKey)
        UserDefaults.standard.set(longestStreak, forKey: longestStreakKey)
    }

    private func calculateStreak() {
        currentStreak = UserDefaults.standard.integer(forKey: streakKey)
        longestStreak = UserDefaults.standard.integer(forKey: longestStreakKey)
    }

    private func loadAchievements() {
        var all = Achievement.all
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let unlocked = try? JSONDecoder().decode([String: Date].self, from: data) {
            for index in all.indices {
                if let date = unlocked[all[index].id] {
                    all[index].unlockedDate = date
                }
            }
        }
        achievements = all
    }

    private func saveAchievements() {
        var unlocked: [String: Date] = [:]
        for a in achievements where a.isUnlocked {
            unlocked[a.id] = a.unlockedDate
        }
        if let data = try? JSONEncoder().encode(unlocked) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
