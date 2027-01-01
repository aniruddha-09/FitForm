import Foundation
import os.log

/// Counts reps by tracking the primary joint angle through up/down phases.
struct RepCountingEngine: RepCountingEngineProtocol {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "RepCounting")

    // State
    private var phase: Phase = .idle
    private var repCount = 0
    private var lastRepTime: TimeInterval = 0
    private var poseHistory: [BodyPose] = []
    private var minAngleSeen: Double = 180
    private var maxAngleSeen: Double = 0

    private enum Phase {
        case idle
        case descending  // going down (angle decreasing)
        case ascending   // coming up (angle increasing)
    }

    // MARK: - Process Pose

    mutating func processPose(_ pose: BodyPose, exercise: ExerciseType) -> RepEvent? {
        poseHistory.append(pose)
        if poseHistory.count > AppConstants.Pose.poseHistorySize {
            poseHistory.removeFirst()
        }

        guard let angle = primaryAngle(for: exercise, from: pose) else { return nil }

        // Cooldown between reps
        let now = CACurrentMediaTime()
        let cooldown = AppConstants.Exercise.repCooldownMs / 1000

        let thresholds = angleThresholds(for: exercise)

        switch phase {
        case .idle:
            if angle < thresholds.topThreshold {
                phase = .descending
                minAngleSeen = angle
            }

        case .descending:
            minAngleSeen = min(minAngleSeen, angle)
            if angle < thresholds.bottomThreshold {
                // Reached the bottom — now ascending
                phase = .ascending
            } else if angle > thresholds.topThreshold + 10 {
                // Went back up without reaching bottom — false start
                phase = .idle
                minAngleSeen = 180
            }

        case .ascending:
            if angle > thresholds.topThreshold && (now - lastRepTime) > cooldown {
                // Completed a rep
                repCount += 1
                lastRepTime = now

                let formScore = scoreCurrentRep(exercise: exercise, bottomAngle: minAngleSeen, thresholds: thresholds)

                let event = RepEvent(
                    repNumber: repCount,
                    formScore: formScore,
                    bottomAngle: minAngleSeen,
                    timestamp: now
                )

                logger.info("Rep \(self.repCount): angle=\(self.minAngleSeen, format: .fixed(precision: 1))° score=\(formScore.overall, format: .fixed(precision: 0))")

                phase = .idle
                minAngleSeen = 180
                maxAngleSeen = 0
                return event
            }
        }

        return nil
    }

    mutating func reset() {
        phase = .idle
        repCount = 0
        lastRepTime = 0
        poseHistory.removeAll()
        minAngleSeen = 180
        maxAngleSeen = 0
    }

    // MARK: - Angle Extraction

    private func primaryAngle(for exercise: ExerciseType, from pose: BodyPose) -> Double? {
        switch exercise {
        case .squat, .lunge:
            // Knee angle — use the more visible side
            if let h = pose.position(of: .leftHip),
               let k = pose.position(of: .leftKnee),
               let a = pose.position(of: .leftAnkle) {
                return AngleCalculator.kneeAngle(hip: h, knee: k, ankle: a)
            }
            if let h = pose.position(of: .rightHip),
               let k = pose.position(of: .rightKnee),
               let a = pose.position(of: .rightAnkle) {
                return AngleCalculator.kneeAngle(hip: h, knee: k, ankle: a)
            }
            return nil

        case .pushup:
            // Elbow angle
            if let s = pose.position(of: .leftShoulder),
               let e = pose.position(of: .leftElbow),
               let w = pose.position(of: .leftWrist) {
                return AngleCalculator.elbowAngle(shoulder: s, elbow: e, wrist: w)
            }
            if let s = pose.position(of: .rightShoulder),
               let e = pose.position(of: .rightElbow),
               let w = pose.position(of: .rightWrist) {
                return AngleCalculator.elbowAngle(shoulder: s, elbow: e, wrist: w)
            }
            return nil

        case .bicepCurl, .shoulderPress:
            // Elbow angle
            if let s = pose.position(of: .rightShoulder),
               let e = pose.position(of: .rightElbow),
               let w = pose.position(of: .rightWrist) {
                return AngleCalculator.elbowAngle(shoulder: s, elbow: e, wrist: w)
            }
            return nil

        case .deadlift, .situp:
            // Hip angle
            if let s = pose.position(of: .leftShoulder),
               let h = pose.position(of: .leftHip),
               let k = pose.position(of: .leftKnee) {
                return AngleCalculator.hipAngle(shoulder: s, hip: h, knee: k)
            }
            return nil

        case .jumpingJack:
            // Arm spread — angle between wrists relative to shoulder width
            if let lw = pose.position(of: .leftWrist),
               let rw = pose.position(of: .rightWrist) {
                let spread = AngleCalculator.distance(lw, rw)
                return spread * 180 // normalize to angle-like range
            }
            return nil

        case .burpee:
            // Hip angle for up/down detection
            if let s = pose.position(of: .leftShoulder),
               let h = pose.position(of: .leftHip),
               let k = pose.position(of: .leftKnee) {
                return AngleCalculator.hipAngle(shoulder: s, hip: h, knee: k)
            }
            return nil

        case .plank:
            return nil // plank is timed, not rep-counted
        }
    }

    // MARK: - Thresholds

    private struct AngleThresholds {
        let topThreshold: Double    // angle when standing/extended
        let bottomThreshold: Double // angle at the bottom of the rep
        let idealBottom: Double     // optimal bottom angle for scoring
    }

    private func angleThresholds(for exercise: ExerciseType) -> AngleThresholds {
        switch exercise {
        case .squat:
            AngleThresholds(topThreshold: 160, bottomThreshold: 100, idealBottom: 90)
        case .pushup:
            AngleThresholds(topThreshold: 160, bottomThreshold: 100, idealBottom: 90)
        case .lunge:
            AngleThresholds(topThreshold: 155, bottomThreshold: 100, idealBottom: 90)
        case .bicepCurl:
            AngleThresholds(topThreshold: 150, bottomThreshold: 50, idealBottom: 35)
        case .shoulderPress:
            AngleThresholds(topThreshold: 160, bottomThreshold: 100, idealBottom: 90)
        case .deadlift:
            AngleThresholds(topThreshold: 160, bottomThreshold: 100, idealBottom: 90)
        case .situp:
            AngleThresholds(topThreshold: 140, bottomThreshold: 80, idealBottom: 60)
        case .jumpingJack:
            AngleThresholds(topThreshold: 80, bottomThreshold: 20, idealBottom: 10)
        case .burpee:
            AngleThresholds(topThreshold: 150, bottomThreshold: 90, idealBottom: 70)
        case .plank:
            AngleThresholds(topThreshold: 180, bottomThreshold: 160, idealBottom: 170)
        }
    }

    // MARK: - Scoring

    private func scoreCurrentRep(exercise: ExerciseType, bottomAngle: Double, thresholds: AngleThresholds) -> FormScore {
        // Depth score: how close to ideal bottom angle
        let depthDeviation = abs(bottomAngle - thresholds.idealBottom)
        let depthScore = max(0, 100 - depthDeviation * 2)

        // TODO: Add more scoring dimensions (symmetry, tempo, alignment) from pose history
        var breakdown: [String: Double] = ["Depth": depthScore]
        var issues: [String] = []

        if depthScore < 60 {
            issues.append(bottomAngle > thresholds.idealBottom ? "Go deeper" : "Too deep")
        }

        // Basic symmetry check from latest pose
        if let lastPose = poseHistory.last {
            let symmetryScore = checkSymmetry(pose: lastPose, exercise: exercise)
            breakdown["Symmetry"] = symmetryScore
            if symmetryScore < 60 {
                issues.append("Uneven movement")
            }
        }

        let overall = breakdown.values.reduce(0, +) / Double(breakdown.count)

        return FormScore(overall: overall, breakdown: breakdown, issues: issues)
    }

    private func checkSymmetry(pose: BodyPose, exercise: ExerciseType) -> Double {
        // Compare left vs right side positions
        guard let ls = pose.position(of: .leftShoulder),
              let rs = pose.position(of: .rightShoulder)
        else { return 80 } // default if can't check

        let shoulderDiff = AngleCalculator.horizontalDeviation(ls, rs)
        return max(0, 100 - shoulderDiff * 500)
    }
}
