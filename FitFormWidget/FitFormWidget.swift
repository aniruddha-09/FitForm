import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct WorkoutEntry: TimelineEntry {
    let date: Date
    let currentStreak: Int
    let lastWorkoutDate: Date?
    let totalWorkoutsToday: Int
    let totalRepsToday: Int
}

// MARK: - Timeline Provider

struct WorkoutTimelineProvider: TimelineProvider {

    func placeholder(in context: Context) -> WorkoutEntry {
        WorkoutEntry(date: .now, currentStreak: 7, lastWorkoutDate: .now, totalWorkoutsToday: 2, totalRepsToday: 48)
    }

    func getSnapshot(in context: Context, completion: @escaping (WorkoutEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorkoutEntry>) -> Void) {
        let entry = loadEntry()
        // Refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> WorkoutEntry {
        let defaults = UserDefaults(suiteName: "group.com.fitform.shared") ?? .standard
        let streak = defaults.integer(forKey: "currentStreak")
        let lastDate = defaults.object(forKey: "lastWorkoutDate") as? Date
        let todayWorkouts = defaults.integer(forKey: "todayWorkoutCount")
        let todayReps = defaults.integer(forKey: "todayRepCount")
        return WorkoutEntry(date: .now, currentStreak: streak, lastWorkoutDate: lastDate, totalWorkoutsToday: todayWorkouts, totalRepsToday: todayReps)
    }
}

// MARK: - Widget Views

struct FitFormWidgetEntryView: View {

    var entry: WorkoutEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    // Small: streak count
    private var smallWidget: some View {
        VStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(.title)
                .foregroundStyle(.orange)

            Text("\(entry.currentStreak)")
                .font(.system(size: 40, weight: .black, design: .rounded))

            Text("Day Streak")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // Medium: streak + today's stats
    private var mediumWidget: some View {
        HStack(spacing: 20) {
            // Streak
            VStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                Text("\(entry.currentStreak)")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                Text("Day Streak")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider()

            // Today's stats
            VStack(alignment: .leading, spacing: 8) {
                Label("\(entry.totalWorkoutsToday) workouts", systemImage: "figure.strengthtraining.traditional")
                    .font(.subheadline.weight(.medium))
                Label("\(entry.totalRepsToday) reps", systemImage: "repeat")
                    .font(.subheadline.weight(.medium))
                if let last = entry.lastWorkoutDate {
                    Label(last, format: .relative(presentation: .named))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget

@main
struct FitFormWidget: Widget {

    let kind = "FitFormWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WorkoutTimelineProvider()) { entry in
            FitFormWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("FitForm")
        .description("Track your workout streak and today's stats.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
