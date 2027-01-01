import Foundation
import CoreGraphics

/// Geometry utilities for calculating joint angles from body pose data.
enum AngleCalculator {

    /// Calculate the angle at point B formed by the line segments BA and BC.
    /// Returns angle in degrees (0-180).
    static func angle(a: CGPoint, vertex b: CGPoint, c: CGPoint) -> Double {
        let ba = CGPoint(x: a.x - b.x, y: a.y - b.y)
        let bc = CGPoint(x: c.x - b.x, y: c.y - b.y)

        let dot = ba.x * bc.x + ba.y * bc.y
        let magBA = sqrt(ba.x * ba.x + ba.y * ba.y)
        let magBC = sqrt(bc.x * bc.x + bc.y * bc.y)

        guard magBA > 0, magBC > 0 else { return 0 }

        let cosAngle = max(-1, min(1, dot / (magBA * magBC)))
        return acos(cosAngle) * 180 / .pi
    }

    /// Calculate the angle of a limb relative to vertical.
    /// 0° = straight down, 90° = horizontal, 180° = straight up.
    static func angleFromVertical(top: CGPoint, bottom: CGPoint) -> Double {
        let dx = bottom.x - top.x
        let dy = bottom.y - top.y
        let angle = atan2(dx, dy) * 180 / .pi
        return abs(angle)
    }

    /// Calculate the horizontal alignment deviation between two points.
    /// Returns 0 when perfectly level, increases with tilt.
    static func horizontalDeviation(_ a: CGPoint, _ b: CGPoint) -> Double {
        abs(a.y - b.y)
    }

    /// Calculate the distance between two points (normalized coordinates).
    static func distance(_ a: CGPoint, _ b: CGPoint) -> Double {
        sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2))
    }

    // MARK: - Exercise-Specific Angles

    /// Knee angle for squats/lunges: hip → knee → ankle.
    static func kneeAngle(hip: CGPoint, knee: CGPoint, ankle: CGPoint) -> Double {
        angle(a: hip, vertex: knee, c: ankle)
    }

    /// Elbow angle for curls/presses: shoulder → elbow → wrist.
    static func elbowAngle(shoulder: CGPoint, elbow: CGPoint, wrist: CGPoint) -> Double {
        angle(a: shoulder, vertex: elbow, c: wrist)
    }

    /// Hip angle for deadlifts/situps: shoulder → hip → knee.
    static func hipAngle(shoulder: CGPoint, hip: CGPoint, knee: CGPoint) -> Double {
        angle(a: shoulder, vertex: hip, c: knee)
    }

    /// Torso angle from vertical: neck to hip angle relative to straight down.
    static func torsoAngle(neck: CGPoint, hip: CGPoint) -> Double {
        angleFromVertical(top: neck, bottom: hip)
    }

    /// Whether shoulders are roughly level (within tolerance in normalized coords).
    static func shouldersLevel(left: CGPoint, right: CGPoint, tolerance: Double = 0.03) -> Bool {
        horizontalDeviation(left, right) < tolerance
    }
}
