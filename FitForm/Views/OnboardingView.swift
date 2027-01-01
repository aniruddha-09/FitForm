import SwiftUI

/// First-launch onboarding flow — permissions, feature overview, ready to go.
struct OnboardingView: View {

    @Binding var isOnboardingComplete: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "figure.strengthtraining.traditional",
            title: "AI Fitness Coach",
            description: "Real-time pose detection and form analysis powered by Apple Vision framework. No cloud needed — everything runs on your device.",
            color: .blue
        ),
        OnboardingPage(
            icon: "person.fill.viewfinder",
            title: "Perfect Your Form",
            description: "Get instant feedback on your exercise form. The AI tracks 19 body joints and scores each rep from A+ to F.",
            color: .green
        ),
        OnboardingPage(
            icon: "chart.line.uptrend.xyaxis",
            title: "Track Progress",
            description: "Every workout is saved with detailed stats. Track your reps, form scores, calories, and improvement over time.",
            color: .orange
        ),
        OnboardingPage(
            icon: "camera.fill",
            title: "Camera Access",
            description: "FitForm needs camera access to detect your body pose during workouts. Your video is never recorded or uploaded.",
            color: .purple
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    pageView(pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .animation(.easeInOut, value: currentPage)

            // Bottom button
            Button {
                if currentPage < pages.count - 1 {
                    withAnimation { currentPage += 1 }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)

            if currentPage < pages.count - 1 {
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.bottom, 16)
            }
        }
    }

    @ViewBuilder
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: page.icon)
                .font(.system(size: 72))
                .foregroundStyle(page.color)
                .padding(.bottom, 8)

            Text(page.title)
                .font(.title.weight(.bold))

            Text(page.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
            Spacer()
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        withAnimation { isOnboardingComplete = true }
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}
