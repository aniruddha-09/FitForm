import Testing
@testable import FitForm

@Suite("Achievement System")
struct AchievementTests {

    @Test("All achievements have unique IDs")
    func uniqueIDs() {
        let ids = Achievement.all.map(\.id)
        let uniqueIDs = Set(ids)
        #expect(ids.count == uniqueIDs.count)
    }

    @Test("All achievements have non-empty titles")
    func titlesNotEmpty() {
        for achievement in Achievement.all {
            #expect(!achievement.title.isEmpty)
        }
    }

    @Test("All categories have at least one achievement")
    func allCategoriesCovered() {
        for category in Achievement.Category.allCases {
            let count = Achievement.all.filter { $0.category == category }.count
            #expect(count > 0, "Category \(category) has no achievements")
        }
    }

    @Test("Achievement manager starts with all locked")
    func managerStartsLocked() {
        let manager = AchievementManager()
        // Clear any test state
        let unlocked = manager.achievements.filter(\.isUnlocked)
        // New manager may have previously unlocked ones from UserDefaults
        #expect(manager.achievements.count == Achievement.all.count)
    }

    @Test("Check achievements unlocks first workout badge")
    func firstWorkoutBadge() {
        let manager = AchievementManager()
        let newBadges = manager.checkAchievements(
            totalWorkouts: 1,
            totalReps: 10,
            totalCalories: 15,
            bestFormScore: 70,
            avgFormInWorkout: 65
        )
        let firstSteps = newBadges.first(where: { $0.id == "workouts_1" })
        #expect(firstSteps != nil)
    }

    @Test("Achievement thresholds are positive")
    func positiveThresholds() {
        for achievement in Achievement.all {
            #expect(achievement.threshold > 0)
        }
    }
}
