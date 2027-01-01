# FitForm — AI Fitness Coach

Real-time exercise form analysis and coaching powered by Apple Vision framework. FitForm uses your iPhone's camera to detect body poses, count reps, and provide instant feedback on your exercise form — all on-device, no cloud required.

## Features

- **Real-Time Pose Detection** — Apple Vision `VNDetectHumanBodyPoseRequest` tracks 19 body joints at 30+ FPS
- **10 Exercises** — Squat, Push-up, Lunge, Plank, Jumping Jack, Bicep Curl, Shoulder Press, Deadlift, Sit-up, Burpee
- **Automatic Rep Counting** — State machine tracks joint angle transitions through exercise phases
- **Form Analysis & Scoring** — Per-exercise rules check depth, alignment, symmetry, and tempo (A+ through F grading)
- **Voice Coach** — AVSpeechSynthesizer provides spoken corrections and encouragement
- **Skeleton Overlay** — Live joint/limb visualization with confidence-based coloring
- **Haptic Feedback** — Semantic haptics for reps, form quality, and workout events
- **HealthKit Integration** — Save workouts as strength training sessions
- **Workout History** — SwiftData persistence with stats, breakdown, and JSON export
- **Configurable Strictness** — Lenient/Moderate/Strict form tolerance levels
- **Performance Metrics** — FPS, inference time, memory usage tracking
- **Progress Charts** — Weekly/monthly trends for reps, form scores, calories using Swift Charts
- **Achievements & Streaks** — Gamification with 18 badges across 5 categories and streak tracking
- **Rest Timer** — Auto-countdown between sets with haptic alerts and skip option
- **Custom Workout Builder** — Create, edit, and save your own workout routines
- **Social Sharing** — Share workout summary cards as images to any platform
- **Exercise Form Guides** — Animated stick-figure demos showing correct exercise form
- **Dark/Light Theme** — Custom color scheme and accent color picker beyond system default
- **Home Screen Widget** — WidgetKit extension showing streak and today's workout stats
- **WatchOS Companion** — Apple Watch app with live rep count and heart rate display
- **CloudKit Sync** — Sync workout history across all your Apple devices via iCloud
- **Workout Templates** — Predefined routines with 5 built-in templates across difficulty levels
- **Onboarding Flow** — Multi-page walkthrough with feature overview and permission requests

## Architecture

```
FitForm/
├── App/                    # @main entry, ContentView
├── Models/                 # ExerciseType, BodyPose, FormFeedback, SwiftData models
├── Services/               # PoseDetection, RepCounting, FormAnalyzer, Camera, Audio, HealthKit
│   └── Protocols/          # Protocol definitions for DI
├── ViewModels/             # WorkoutViewModel, HistoryViewModel
├── Views/                  # SwiftUI views (Workout, Library, History, Summary, Settings)
├── Utils/                  # Logger, Constants, HapticManager, AngleCalculator
└── Resources/              # Entitlements, Privacy manifest
```

- **MVVM** with `@Observable` ViewModels
- **Protocol-oriented** services for testability
- **Apple Vision** for on-device pose estimation (no ML model downloads)
- **SwiftData** for workout persistence
- **Swift Package Manager** for dependency management

## Requirements

- iOS 17.0+
- Xcode 16+
- Swift 6.0+
- Physical device (camera required for pose detection)

## Getting Started

```bash
git clone https://github.com/aniruddha-09/FitForm.git
cd FitForm
open Package.swift
```

Or generate an Xcode project:

```bash
brew install xcodegen
xcodegen generate
open FitForm.xcodeproj
```

## How It Works

1. **Camera Capture** — `CameraManager` feeds frames from AVCaptureSession
2. **Pose Detection** — `PoseDetectionService` runs VNDetectHumanBodyPoseRequest on each frame
3. **Angle Calculation** — `AngleCalculator` computes joint angles (knee, elbow, hip, torso)
4. **Rep Counting** — `RepCountingEngine` state machine tracks phase transitions via angle thresholds
5. **Form Analysis** — `FormAnalyzer` checks per-exercise rules and produces feedback
6. **Feedback Loop** — Voice coach, haptics, and UI overlays deliver corrections in real-time

## Privacy

- All processing happens on-device
- Camera feed is never recorded or transmitted
- HealthKit data stays on the device
- No analytics or tracking

## License

MIT License — see [LICENSE](LICENSE) for details.
