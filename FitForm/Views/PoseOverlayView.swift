import SwiftUI

/// Draws the detected skeleton overlay on top of the camera feed.
struct PoseOverlayView: View {

    let pose: BodyPose?
    let viewSize: CGSize

    // Joint connections for drawing limbs
    private let connections: [(JointName, JointName)] = [
        // Head → Torso
        (.nose, .neck),
        // Shoulders
        (.neck, .leftShoulder),
        (.neck, .rightShoulder),
        // Left arm
        (.leftShoulder, .leftElbow),
        (.leftElbow, .leftWrist),
        // Right arm
        (.rightShoulder, .rightElbow),
        (.rightElbow, .rightWrist),
        // Torso
        (.leftShoulder, .leftHip),
        (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        // Left leg
        (.leftHip, .leftKnee),
        (.leftKnee, .leftAnkle),
        // Right leg
        (.rightHip, .rightKnee),
        (.rightKnee, .rightAnkle)
    ]

    var body: some View {
        Canvas { context, size in
            guard let pose else { return }

            // Draw limb connections
            for (from, to) in connections {
                guard let p1 = pose.viewPoint(of: from, in: size),
                      let p2 = pose.viewPoint(of: to, in: size)
                else { continue }

                let confidence = min(
                    pose.confidence(of: from) ?? 0,
                    pose.confidence(of: to) ?? 0
                )

                var path = Path()
                path.move(to: p1)
                path.addLine(to: p2)

                context.stroke(
                    path,
                    with: .color(limbColor(confidence: confidence)),
                    lineWidth: 3
                )
            }

            // Draw joints
            for joint in JointName.allCases {
                guard let point = pose.viewPoint(of: joint, in: size),
                      let confidence = pose.confidence(of: joint),
                      confidence > 0.1
                else { continue }

                let radius: CGFloat = joint == .nose ? 8 : 6
                let rect = CGRect(
                    x: point.x - radius,
                    y: point.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )

                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(jointColor(confidence: confidence))
                )

                // White border
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(.white.opacity(0.8)),
                    lineWidth: 1.5
                )
            }
        }
        .allowsHitTesting(false)
    }

    private func jointColor(confidence: Double) -> Color {
        if confidence > 0.7 { return .green }
        if confidence > 0.4 { return .yellow }
        return .red
    }

    private func limbColor(confidence: Double) -> Color {
        if confidence > 0.7 { return .green.opacity(0.8) }
        if confidence > 0.4 { return .yellow.opacity(0.7) }
        return .red.opacity(0.6)
    }
}
