import SwiftUI

/// Generates a shareable workout summary card as an image.
@MainActor
struct SocialShareService {

    /// Renders a workout summary card to a UIImage.
    static func generateShareCard(
        totalReps: Int,
        avgFormScore: Double,
        calories: Double,
        duration: TimeInterval,
        exercises: [String],
        date: Date
    ) -> UIImage? {
        let cardView = ShareCardView(
            totalReps: totalReps,
            avgFormScore: avgFormScore,
            calories: calories,
            duration: duration,
            exercises: exercises,
            date: date
        )

        let controller = UIHostingController(rootView: cardView)
        let size = CGSize(width: 400, height: 500)
        controller.view.bounds = CGRect(origin: .zero, size: size)
        controller.view.backgroundColor = .clear

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }
}

// MARK: - Share Card View

struct ShareCardView: View {

    let totalReps: Int
    let avgFormScore: Double
    let calories: Double
    let duration: TimeInterval
    let exercises: [String]
    let date: Date

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.title2)
                Text("FitForm")
                    .font(.title2.weight(.bold))
                Spacer()
                Text(date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Stats grid
            HStack(spacing: 20) {
                statColumn(value: "\(totalReps)", label: "Reps", color: .blue)
                statColumn(value: String(format: "%.0f%%", avgFormScore), label: "Form", color: .green)
                statColumn(value: String(format: "%.0f", calories), label: "Calories", color: .orange)
                statColumn(value: formatTime(duration), label: "Time", color: .purple)
            }

            Divider()

            // Exercises
            HStack(spacing: 4) {
                ForEach(exercises.prefix(5), id: \.self) { name in
                    Text(name)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Capsule())
                }
            }

            Spacer()

            // Footer
            Text("Tracked with FitForm AI")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 400, height: 500)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(radius: 10)
        )
    }

    @ViewBuilder
    private func statColumn(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let m = Int(interval) / 60
        let s = Int(interval) % 60
        return "\(m):\(String(format: "%02d", s))"
    }
}
