import SwiftUI

/// Animated stick-figure demo showing correct exercise form.
struct ExerciseGuideView: View {

    let exerciseType: ExerciseType
    @State private var phase: CGFloat = 0
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Form Guide")
                .font(.headline)

            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(.regularMaterial)

                // Stick figure
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    drawStickFigure(context: context, center: center, size: size, phase: phase, exercise: exerciseType)
                }
                .frame(height: 260)
            }
            .padding(.horizontal)

            // Controls
            HStack(spacing: 20) {
                Button {
                    toggleAnimation()
                } label: {
                    Label(isAnimating ? "Pause" : "Play", systemImage: isAnimating ? "pause.circle.fill" : "play.circle.fill")
                        .font(.subheadline.weight(.medium))
                }

                Button {
                    withAnimation(.easeInOut(duration: 1.0)) {
                        phase = 0
                    }
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.medium))
                }
            }
            .buttonStyle(.bordered)

            // Key points
            VStack(alignment: .leading, spacing: 8) {
                ForEach(exerciseType.instructions, id: \.self) { instruction in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                            .padding(.top, 2)
                        Text(instruction)
                            .font(.caption)
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private func toggleAnimation() {
        isAnimating.toggle()
        if isAnimating {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                phase = 1
            }
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                // Keep current phase
            }
        }
    }

    // MARK: - Stick Figure Drawing

    private func drawStickFigure(context: GraphicsContext, center: CGPoint, size: CGSize, phase: CGFloat, exercise: ExerciseType) {
        let headRadius: CGFloat = 16
        let bodyLength: CGFloat = 70
        let limbLength: CGFloat = 50
        let color: Color = .primary

        // Joint positions based on exercise and phase
        let joints = exerciseJoints(center: center, phase: phase, exercise: exercise, bodyLength: bodyLength, limbLength: limbLength)

        // Draw limbs
        drawLine(context: context, from: joints.leftShoulder, to: joints.leftHand, color: color)
        drawLine(context: context, from: joints.rightShoulder, to: joints.rightHand, color: color)
        drawLine(context: context, from: joints.leftHip, to: joints.leftFoot, color: color)
        drawLine(context: context, from: joints.rightHip, to: joints.rightFoot, color: color)

        // Draw body
        drawLine(context: context, from: joints.neck, to: joints.hip, color: color)

        // Draw head
        let headRect = CGRect(x: joints.head.x - headRadius, y: joints.head.y - headRadius, width: headRadius * 2, height: headRadius * 2)
        context.stroke(Path(ellipseIn: headRect), with: .color(color), lineWidth: 3)

        // Draw joints
        for point in [joints.leftShoulder, joints.rightShoulder, joints.leftHip, joints.rightHip, joints.leftHand, joints.rightHand, joints.leftFoot, joints.rightFoot] {
            let jointRect = CGRect(x: point.x - 4, y: point.y - 4, width: 8, height: 8)
            context.fill(Path(ellipseIn: jointRect), with: .color(.blue))
        }

        // Phase label
        let phaseText = phase < 0.5 ? "Starting Position" : "End Position"
        context.draw(Text(phaseText).font(.caption2).foregroundStyle(.secondary), at: CGPoint(x: size.width / 2, y: size.height - 15))
    }

    private struct StickJoints {
        var head: CGPoint
        var neck: CGPoint
        var leftShoulder: CGPoint
        var rightShoulder: CGPoint
        var leftHand: CGPoint
        var rightHand: CGPoint
        var hip: CGPoint
        var leftHip: CGPoint
        var rightHip: CGPoint
        var leftFoot: CGPoint
        var rightFoot: CGPoint
    }

    private func exerciseJoints(center: CGPoint, phase: CGFloat, exercise: ExerciseType, bodyLength: CGFloat, limbLength: CGFloat) -> StickJoints {
        let baseY = center.y - 20
        let shoulderWidth: CGFloat = 20

        // Default standing pose
        var joints = StickJoints(
            head: CGPoint(x: center.x, y: baseY - bodyLength - 20),
            neck: CGPoint(x: center.x, y: baseY - bodyLength),
            leftShoulder: CGPoint(x: center.x - shoulderWidth, y: baseY - bodyLength + 5),
            rightShoulder: CGPoint(x: center.x + shoulderWidth, y: baseY - bodyLength + 5),
            leftHand: CGPoint(x: center.x - shoulderWidth - 15, y: baseY - bodyLength + limbLength),
            rightHand: CGPoint(x: center.x + shoulderWidth + 15, y: baseY - bodyLength + limbLength),
            hip: CGPoint(x: center.x, y: baseY),
            leftHip: CGPoint(x: center.x - 12, y: baseY),
            rightHip: CGPoint(x: center.x + 12, y: baseY),
            leftFoot: CGPoint(x: center.x - 20, y: baseY + limbLength),
            rightFoot: CGPoint(x: center.x + 20, y: baseY + limbLength)
        )

        // Animate based on exercise
        switch exercise {
        case .squat:
            let squat = phase * 40
            joints.hip.y += squat
            joints.leftHip.y += squat
            joints.rightHip.y += squat
            joints.leftFoot.x -= phase * 10
            joints.rightFoot.x += phase * 10
            joints.leftHand.x -= phase * 20
            joints.rightHand.x += phase * 20
            joints.leftHand.y -= phase * 20
            joints.rightHand.y -= phase * 20

        case .pushup:
            let drop = phase * 30
            joints.head.y += drop
            joints.neck.y += drop
            joints.leftShoulder.y += drop
            joints.rightShoulder.y += drop
            joints.hip.y += drop * 0.8

        case .bicepCurl:
            let curl = phase * .pi * 0.6
            joints.leftHand.y -= sin(curl) * limbLength * 0.6
            joints.leftHand.x += (1 - cos(curl)) * 10
            joints.rightHand.y -= sin(curl) * limbLength * 0.6
            joints.rightHand.x -= (1 - cos(curl)) * 10

        case .shoulderPress:
            let press = phase * limbLength * 0.7
            joints.leftHand.y -= press
            joints.rightHand.y -= press
            joints.leftHand.x -= phase * 10
            joints.rightHand.x += phase * 10

        default:
            let bob = phase * 20
            joints.hip.y += bob
            joints.leftHip.y += bob
            joints.rightHip.y += bob
        }

        return joints
    }

    private func drawLine(context: GraphicsContext, from: CGPoint, to: CGPoint, color: Color) {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        context.stroke(path, with: .color(color), lineWidth: 3)
    }
}
