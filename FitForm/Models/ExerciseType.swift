import Foundation

/// Supported exercises the app can detect and analyze.
enum ExerciseType: String, Codable, CaseIterable, Identifiable {
    case squat
    case pushup
    case lunge
    case plank
    case jumpingJack
    case bicepCurl
    case shoulderPress
    case deadlift
    case situp
    case burpee

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .squat: "Squat"
        case .pushup: "Push-Up"
        case .lunge: "Lunge"
        case .plank: "Plank"
        case .jumpingJack: "Jumping Jack"
        case .bicepCurl: "Bicep Curl"
        case .shoulderPress: "Shoulder Press"
        case .deadlift: "Deadlift"
        case .situp: "Sit-Up"
        case .burpee: "Burpee"
        }
    }

    var systemImage: String {
        switch self {
        case .squat: "figure.strengthtraining.functional"
        case .pushup: "figure.core.training"
        case .lunge: "figure.walk"
        case .plank: "figure.core.training"
        case .jumpingJack: "figure.jumprope"
        case .bicepCurl: "figure.strengthtraining.traditional"
        case .shoulderPress: "figure.strengthtraining.traditional"
        case .deadlift: "figure.strengthtraining.functional"
        case .situp: "figure.core.training"
        case .burpee: "figure.highintensity.intervaltraining"
        }
    }

    var muscleGroups: [String] {
        switch self {
        case .squat: ["Quadriceps", "Glutes", "Hamstrings", "Core"]
        case .pushup: ["Chest", "Triceps", "Shoulders", "Core"]
        case .lunge: ["Quadriceps", "Glutes", "Hamstrings"]
        case .plank: ["Core", "Shoulders", "Back"]
        case .jumpingJack: ["Full Body", "Cardio"]
        case .bicepCurl: ["Biceps", "Forearms"]
        case .shoulderPress: ["Shoulders", "Triceps", "Upper Back"]
        case .deadlift: ["Hamstrings", "Glutes", "Lower Back", "Core"]
        case .situp: ["Core", "Hip Flexors"]
        case .burpee: ["Full Body", "Cardio"]
        }
    }

    var instructions: [String] {
        switch self {
        case .squat:
            ["Stand with feet shoulder-width apart",
             "Keep chest up and core tight",
             "Push hips back and bend knees",
             "Lower until thighs are parallel to floor",
             "Drive through heels to stand"]
        case .pushup:
            ["Start in plank position, hands shoulder-width",
             "Keep body in a straight line",
             "Lower chest toward the floor",
             "Push back up to starting position",
             "Keep elbows at 45-degree angle"]
        case .lunge:
            ["Stand tall with feet hip-width apart",
             "Step forward with one leg",
             "Lower back knee toward the floor",
             "Keep front knee over ankle",
             "Push back to starting position"]
        case .plank:
            ["Forearms on the ground, elbows under shoulders",
             "Body in a straight line from head to heels",
             "Engage core and glutes",
             "Keep hips level — don't sag or pike",
             "Breathe steadily and hold"]
        case .jumpingJack:
            ["Stand with feet together, arms at sides",
             "Jump feet apart while raising arms overhead",
             "Jump back to starting position",
             "Keep a steady rhythm",
             "Land softly on the balls of your feet"]
        case .bicepCurl:
            ["Stand with arms at sides, palms forward",
             "Keep elbows close to your torso",
             "Curl weights up toward shoulders",
             "Squeeze at the top",
             "Lower slowly with control"]
        case .shoulderPress:
            ["Hold weights at shoulder height",
             "Press overhead until arms are extended",
             "Keep core engaged",
             "Lower back to shoulder level",
             "Don't arch your lower back"]
        case .deadlift:
            ["Stand with feet hip-width apart",
             "Hinge at hips, keeping back straight",
             "Lower weight along your legs",
             "Drive hips forward to stand",
             "Keep shoulders back at the top"]
        case .situp:
            ["Lie on back with knees bent",
             "Hands behind head or across chest",
             "Engage core to lift shoulders off floor",
             "Come up until torso is upright",
             "Lower back down with control"]
        case .burpee:
            ["Stand with feet shoulder-width apart",
             "Drop into a squat, hands on floor",
             "Jump feet back into plank position",
             "Do a push-up",
             "Jump feet forward and leap up"]
        }
    }

    /// Whether this exercise counts reps (vs timed hold like plank).
    var isRepBased: Bool {
        switch self {
        case .plank: false
        default: true
        }
    }

    /// Default target reps per set.
    var defaultTargetReps: Int {
        switch self {
        case .squat, .lunge, .deadlift: 12
        case .pushup, .situp: 15
        case .jumpingJack, .burpee: 20
        case .bicepCurl, .shoulderPress: 12
        case .plank: 0 // timed
        }
    }

    /// Default hold duration in seconds (for timed exercises).
    var defaultHoldDuration: TimeInterval {
        switch self {
        case .plank: 30
        default: 0
        }
    }

    /// Key body joints to monitor for this exercise.
    var keyJoints: [JointName] {
        switch self {
        case .squat:
            [.leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle]
        case .pushup:
            [.leftShoulder, .rightShoulder, .leftElbow, .rightElbow, .leftWrist, .rightWrist, .leftHip, .rightHip]
        case .lunge:
            [.leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle]
        case .plank:
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip, .leftAnkle, .rightAnkle]
        case .jumpingJack:
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip, .leftAnkle, .rightAnkle, .leftWrist, .rightWrist]
        case .bicepCurl:
            [.leftShoulder, .rightShoulder, .leftElbow, .rightElbow, .leftWrist, .rightWrist]
        case .shoulderPress:
            [.leftShoulder, .rightShoulder, .leftElbow, .rightElbow, .leftWrist, .rightWrist]
        case .deadlift:
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip, .leftKnee, .rightKnee]
        case .situp:
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip, .leftKnee, .rightKnee]
        case .burpee:
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle]
        }
    }
}

/// Subset of VNHumanBodyPoseObservation.JointName we reference.
enum JointName: String, Codable {
    case nose, neck
    case leftShoulder, rightShoulder
    case leftElbow, rightElbow
    case leftWrist, rightWrist
    case leftHip, rightHip
    case leftKnee, rightKnee
    case leftAnkle, rightAnkle
    case root
}
