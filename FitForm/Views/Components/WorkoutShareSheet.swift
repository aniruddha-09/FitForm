import SwiftUI

/// Sheet showing the rendered share card with sharing options.
struct WorkoutShareSheet: View {

    let totalReps: Int
    let avgFormScore: Double
    let calories: Double
    let duration: TimeInterval
    let exercises: [String]

    @Environment(\.dismiss) private var dismiss
    @State private var shareImage: UIImage?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Preview
                ShareCardView(
                    totalReps: totalReps,
                    avgFormScore: avgFormScore,
                    calories: calories,
                    duration: duration,
                    exercises: exercises,
                    date: Date()
                )
                .scaleEffect(0.85)
                .frame(height: 430)

                // Share button
                if let image = shareImage {
                    ShareLink(
                        item: Image(uiImage: image),
                        preview: SharePreview("FitForm Workout", image: Image(uiImage: image))
                    ) {
                        Label("Share Workout Card", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 30)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Share Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                shareImage = SocialShareService.generateShareCard(
                    totalReps: totalReps,
                    avgFormScore: avgFormScore,
                    calories: calories,
                    duration: duration,
                    exercises: exercises,
                    date: Date()
                )
            }
        }
    }
}
