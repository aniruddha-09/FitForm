import Foundation
import os.log

/// Analyzes exercise form in real-time and provides feedback.
struct FormAnalyzer: FormAnalyzerProtocol {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "FormAnalysis")

    func analyze(pose: BodyPose, exercise: ExerciseType, settings: WorkoutSettings) -> [FormFeedback] {
        var feedback: [FormFeedback] = []
        let tolerance = settings.formStrictnessLevel.angleTolerance

        switch exercise {
        case .squat:
            feedback.append(contentsOf: analyzeSquat(pose: pose, tolerance: tolerance))
        case .pushup:
            feedback.append(contentsOf: analyzePushup(pose: pose, tolerance: tolerance))
        case .lunge:
            feedback.append(contentsOf: analyzeLunge(pose: pose, tolerance: tolerance))
        case .plank:
            feedback.append(contentsOf: analyzePlank(pose: pose, tolerance: tolerance))
        case .deadlift:
            feedback.append(contentsOf: analyzeDeadlift(pose: pose, tolerance: tolerance))
        case .bicepCurl:
            feedback.append(contentsOf: analyzeBicepCurl(pose: pose, tolerance: tolerance))
        case .shoulderPress:
            feedback.append(contentsOf: analyzeShoulderPress(pose: pose, tolerance: tolerance))
        default:
            break
        }

        return feedback
    }

    func scoreRep(poses: [BodyPose], exercise: ExerciseType) -> FormScore {
        guard !poses.isEmpty else {
            return FormScore(overall: 0, breakdown: [:], issues: ["No pose data"])
        }

        var allFeedback: [FormFeedback] = []
        let settings = WorkoutSettings()

        for pose in poses {
            allFeedback.append(contentsOf: analyze(pose: pose, exercise: exercise, settings: settings))
        }

        let corrections = allFeedback.filter { $0.type == .correction }
        let correctionPenalty = min(Double(corrections.count) * 5, 40)
        let warningCount = allFeedback.filter { $0.type == .warning }.count
        let warningPenalty = min(Double(warningCount) * 10, 30)

        let overall = max(0, 100 - correctionPenalty - warningPenalty)
        let issues = Array(Set(corrections.map(\.message)))

        return FormScore(overall: overall, breakdown: ["Form": overall], issues: issues)
    }

    // MARK: - Squat Analysis

    private func analyzeSquat(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        // Check knee tracking over toes
        if let knee = pose.position(of: .leftKnee),
           let ankle = pose.position(of: .leftAnkle) {
            if knee.x - ankle.x > 0.05 {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Knees going past toes",
                    severity: .moderate,
                    joint: .leftKnee
                ))
            }
        }

        // Check back alignment
        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip) {
            let torsoAngle = AngleCalculator.torsoAngle(neck: shoulder, hip: hip)
            if torsoAngle > 45 + tolerance {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Keep your chest up",
                    severity: .moderate,
                    joint: .leftShoulder
                ))
            }
        }

        // Check shoulder level
        if let ls = pose.position(of: .leftShoulder),
           let rs = pose.position(of: .rightShoulder) {
            if !AngleCalculator.shouldersLevel(left: ls, right: rs) {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Keep shoulders level",
                    severity: .mild
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good squat form", severity: .info))
        }

        return feedback
    }

    // MARK: - Push-Up Analysis

    private func analyzePushup(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        // Check body alignment (shoulder → hip → ankle should be straight)
        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip),
           let ankle = pose.position(of: .leftAnkle) {
            let bodyAngle = AngleCalculator.angle(a: shoulder, vertex: hip, c: ankle)
            if bodyAngle < 160 - tolerance {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: hip.y < shoulder.y ? "Hips are sagging — tighten core" : "Hips too high — lower them",
                    severity: .moderate,
                    joint: .leftHip
                ))
            }
        }

        // Check elbow flare
        if let shoulder = pose.position(of: .leftShoulder),
           let elbow = pose.position(of: .leftElbow) {
            let elbowDeviation = abs(elbow.x - shoulder.x)
            if elbowDeviation > 0.1 {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Elbows flaring out — keep at 45°",
                    severity: .mild,
                    joint: .leftElbow
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good push-up form", severity: .info))
        }

        return feedback
    }

    // MARK: - Lunge Analysis

    private func analyzeLunge(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        if let hip = pose.position(of: .leftHip),
           let knee = pose.position(of: .leftKnee),
           let ankle = pose.position(of: .leftAnkle) {
            let kneeAngle = AngleCalculator.kneeAngle(hip: hip, knee: knee, ankle: ankle)

            if kneeAngle < 80 - tolerance {
                feedback.append(FormFeedback(
                    type: .warning,
                    message: "Front knee too far forward",
                    severity: .moderate,
                    joint: .leftKnee
                ))
            }
        }

        // Torso upright check
        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip) {
            let torso = AngleCalculator.torsoAngle(neck: shoulder, hip: hip)
            if torso > 30 + tolerance {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Keep torso upright",
                    severity: .mild,
                    joint: .leftShoulder
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good lunge form", severity: .info))
        }

        return feedback
    }

    // MARK: - Plank Analysis

    private func analyzePlank(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip),
           let ankle = pose.position(of: .leftAnkle) {
            let bodyAngle = AngleCalculator.angle(a: shoulder, vertex: hip, c: ankle)

            if bodyAngle < 155 - tolerance {
                let issue = hip.y > ((shoulder.y + ankle.y) / 2) ? "Hips sagging" : "Hips too high"
                feedback.append(FormFeedback(
                    type: .correction,
                    message: issue,
                    severity: .moderate,
                    joint: .leftHip
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good plank hold", severity: .info))
        }

        return feedback
    }

    // MARK: - Deadlift Analysis

    private func analyzeDeadlift(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        // Back straight check
        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip),
           let knee = pose.position(of: .leftKnee) {
            let hipAngle = AngleCalculator.hipAngle(shoulder: shoulder, hip: hip, knee: knee)

            // When hip angle is small (bent over), check if back is rounding
            if hipAngle < 120 {
                if let neck = pose.position(of: .neck) {
                    let backCurve = AngleCalculator.angle(a: neck, vertex: shoulder, c: hip)
                    if backCurve < 150 - tolerance {
                        feedback.append(FormFeedback(
                            type: .warning,
                            message: "Keep your back straight",
                            severity: .critical,
                            joint: .leftShoulder
                        ))
                    }
                }
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good deadlift form", severity: .info))
        }

        return feedback
    }

    // MARK: - Bicep Curl Analysis

    private func analyzeBicepCurl(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        // Elbow should stay close to torso
        if let shoulder = pose.position(of: .rightShoulder),
           let elbow = pose.position(of: .rightElbow) {
            let elbowDrift = abs(elbow.x - shoulder.x)
            if elbowDrift > 0.08 {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Keep elbows close to body",
                    severity: .mild,
                    joint: .rightElbow
                ))
            }
        }

        // Check for body sway
        if let ls = pose.position(of: .leftShoulder),
           let lh = pose.position(of: .leftHip) {
            let torso = AngleCalculator.torsoAngle(neck: ls, hip: lh)
            if torso > 15 + tolerance {
                feedback.append(FormFeedback(
                    type: .correction,
                    message: "Don't swing — keep torso still",
                    severity: .moderate
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good curl form", severity: .info))
        }

        return feedback
    }

    // MARK: - Shoulder Press Analysis

    private func analyzeShoulderPress(pose: BodyPose, tolerance: Double) -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        // Check for back arch
        if let shoulder = pose.position(of: .leftShoulder),
           let hip = pose.position(of: .leftHip) {
            let torso = AngleCalculator.torsoAngle(neck: shoulder, hip: hip)
            if torso > 20 + tolerance {
                feedback.append(FormFeedback(
                    type: .warning,
                    message: "Don't arch your back",
                    severity: .moderate,
                    joint: .leftHip
                ))
            }
        }

        if feedback.isEmpty {
            feedback.append(FormFeedback(type: .goodForm, message: "Good press form", severity: .info))
        }

        return feedback
    }
}
