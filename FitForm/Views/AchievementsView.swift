import SwiftUI

/// Displays all badges and the current workout streak.
struct AchievementsView: View {

    @State private var manager = AchievementManager()
    @State private var selectedCategory: Achievement.Category?

    private var filteredAchievements: [Achievement] {
        guard let cat = selectedCategory else { return manager.achievements }
        return manager.achievements.filter { $0.category == cat }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Streak card
                streakCard

                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(Achievement.Category.allCases, id: \.self) { cat in
                            FilterChip(title: cat.rawValue.capitalized, isSelected: selectedCategory == cat) {
                                selectedCategory = (selectedCategory == cat) ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Badges grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(filteredAchievements) { badge in
                        BadgeCard(achievement: badge)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Achievements")
    }

    private var streakCard: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("\(manager.currentStreak)")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(.orange)
                Text("Current Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider().frame(height: 50)

            VStack(spacing: 4) {
                Text("\(manager.longestStreak)")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(.blue)
                Text("Longest Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider().frame(height: 50)

            VStack(spacing: 4) {
                let unlocked = manager.achievements.filter(\.isUnlocked).count
                Text("\(unlocked)/\(manager.achievements.count)")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(.green)
                Text("Badges")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }
}

// MARK: - Badge Card

struct BadgeCard: View {

    let achievement: Achievement

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: achievement.icon)
                .font(.system(size: 28))
                .foregroundStyle(achievement.isUnlocked ? achievement.category.color : .gray.opacity(0.4))

            Text(achievement.title)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            if let date = achievement.unlockedDate {
                Text(date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(achievement.category.color)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(achievement.isUnlocked ? achievement.category.color.opacity(0.08) : Color.gray.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
}
