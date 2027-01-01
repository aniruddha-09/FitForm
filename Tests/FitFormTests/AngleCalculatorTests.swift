import Testing
import Foundation
@testable import FitForm

@Suite("AngleCalculator Tests")
struct AngleCalculatorTests {

    @Test("Right angle returns 90 degrees")
    func rightAngle() {
        let a = CGPoint(x: 1, y: 0)
        let vertex = CGPoint(x: 0, y: 0)
        let c = CGPoint(x: 0, y: 1)

        let angle = AngleCalculator.angle(a: a, vertex: vertex, c: c)
        #expect(abs(angle - 90) < 1)
    }

    @Test("Straight line returns 180 degrees")
    func straightAngle() {
        let a = CGPoint(x: -1, y: 0)
        let vertex = CGPoint(x: 0, y: 0)
        let c = CGPoint(x: 1, y: 0)

        let angle = AngleCalculator.angle(a: a, vertex: vertex, c: c)
        #expect(abs(angle - 180) < 1)
    }

    @Test("Knee angle computed correctly")
    func kneeAngle() {
        let hip = CGPoint(x: 0.5, y: 0.3)
        let knee = CGPoint(x: 0.5, y: 0.5)
        let ankle = CGPoint(x: 0.5, y: 0.7)

        let angle = AngleCalculator.kneeAngle(hip: hip, knee: knee, ankle: ankle)
        #expect(abs(angle - 180) < 1)
    }

    @Test("Bent knee angle less than 180")
    func bentKnee() {
        let hip = CGPoint(x: 0.4, y: 0.3)
        let knee = CGPoint(x: 0.5, y: 0.5)
        let ankle = CGPoint(x: 0.5, y: 0.7)

        let angle = AngleCalculator.kneeAngle(hip: hip, knee: knee, ankle: ankle)
        #expect(angle < 180)
        #expect(angle > 0)
    }

    @Test("Distance between identical points is zero")
    func zeroDistance() {
        let p = CGPoint(x: 0.5, y: 0.5)
        let d = AngleCalculator.distance(p, p)
        #expect(abs(d) < 0.001)
    }

    @Test("Distance computed correctly")
    func unitDistance() {
        let a = CGPoint(x: 0, y: 0)
        let b = CGPoint(x: 1, y: 0)
        let d = AngleCalculator.distance(a, b)
        #expect(abs(d - 1.0) < 0.001)
    }

    @Test("Shoulders level when at same height")
    func shouldersLevel() {
        let left = CGPoint(x: 0.3, y: 0.5)
        let right = CGPoint(x: 0.7, y: 0.5)
        #expect(AngleCalculator.shouldersLevel(left: left, right: right))
    }

    @Test("Shoulders not level when offset")
    func shouldersUnlevel() {
        let left = CGPoint(x: 0.3, y: 0.3)
        let right = CGPoint(x: 0.7, y: 0.6)
        #expect(!AngleCalculator.shouldersLevel(left: left, right: right))
    }

    @Test("Torso angle vertical is near zero")
    func torsoVertical() {
        let neck = CGPoint(x: 0.5, y: 0.2)
        let hip = CGPoint(x: 0.5, y: 0.6)
        let angle = AngleCalculator.torsoAngle(neck: neck, hip: hip)
        #expect(abs(angle) < 5)
    }
}
