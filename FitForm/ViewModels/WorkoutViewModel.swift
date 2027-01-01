import Foundation
import Observation
import os.log

/// Orchestrates the full workout lifecycle: camera → pose → rep counting → form → feedback.
@Observable
final class WorkoutViewModel {

    // MARK: - Published State

    var workoutState: WorkoutState = .idle
    var currentExercise: ExerciseType = .squat
    var currentPose: BodyPose?
    var repCount = 0
    var currentFormFeedback: [FormFeedback] = []
    var latestFormScore: FormScore?
    var countdownValue = 3
    var elapsedTime: TimeInterval = 0
    var totalCalories: Double = 0
    var currentSet: ExerciseSet?
    var completedSets: [ExerciseSet] = []
    var alertContext: AlertContext?
    var settings: WorkoutSettings
    var performanceMetrics = PerformanceMetrics()

    enum WorkoutState: Equatable {
        case idle
        case countdown
        case active
        case paused
        case rest
        case summary
    }

    // MARK: - Dependencies

    private let cameraManager = CameraManager()
    private let poseDetector = PoseDetectionService()
    private var repEngine = RepCountingEngine()
    private let formAnalyzer = FormAnalyzer()
    private let audioService = AudioFeedbackService()
    private let healthKitService = HealthKitService()

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Workout")

    private var workoutSession: WorkoutSession?
    private var workoutTimer: Timer?
    private var workoutStartTime: Date?
    private var frameCount = 0

    // MARK: - Init

    init() {
        settings = WorkoutSettings.load()
    }

    // MARK: - Camera Access

    func requestCameraAccess() async -> Bool {
        await CameraManager.requestAccess()
    }

    func setupCamera() {
        do {
            try cameraManager.configure()
            cameraManager.onFrameCaptured = { [weak self] pixelBuffer in
                self?.processFrame(pixelBuffer)
            }
            logger.info("Camera setup complete")
        } catch {
            logger.error("Camera setup failed: \(error.localizedDescription)")
            alertContext = AlertContext(error: error as? AppError ?? .cameraUnavailable)
        }
    }

    // MARK: - Workout Lifecycle

    func startWorkout(exercise: ExerciseType) {
        currentExercise = exercise
        repCount = 0
        repEngine.reset()
        currentFormFeedback = []
        latestFormScore = nil
        totalCalories = 0
        completedSets = []
        performanceMetrics = PerformanceMetrics()

        // Create session
        workoutSession = WorkoutSession()
        workoutStartTime = Date()

        // Start countdown
        workoutState = .countdown
        countdownValue = settings.countdownSeconds
        startCountdown()
    }

    private func startCountdown() {
        audioService.configureAudioSession()
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }

            if self.countdownValue > 0 {
                if self.settings.audioFeedbackEnabled {
                    self.audioService.announceCountdown(self.countdownValue)
                }
                if self.settings.hapticFeedbackEnabled {
                    HapticManager.countdownTick()
                }
                self.countdownValue -= 1
            } else {
                timer.invalidate()
                self.beginActiveWorkout()
            }
        }
    }

    private func beginActiveWorkout() {
        workoutState = .active

        // Start new set
        currentSet = ExerciseSet(exerciseType: currentExercise)

        // Start camera
        cameraManager.start()

        // Start timer
        workoutTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self, let start = self.workoutStartTime else { return }
            self.elapsedTime = Date().timeIntervalSince(start)
        }

        if settings.audioFeedbackEnabled {
            audioService.announceWorkoutStart()
        }
        if settings.hapticFeedbackEnabled {
            HapticManager.workoutStarted()
        }

        logger.info("Workout started: \(self.currentExercise.displayName)")
        AnalyticsService.shared.trackWorkoutStarted(exercise: currentExercise)
    }

    func pauseWorkout() {
        guard workoutState == .active else { return }
        workoutState = .paused
        cameraManager.stop()
        workoutTimer?.invalidate()
        logger.info("Workout paused")
    }

    func resumeWorkout() {
        guard workoutState == .paused else { return }
        workoutState = .active
        cameraManager.start()
        workoutTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self, let start = self.workoutStartTime else { return }
            self.elapsedTime = Date().timeIntervalSince(start)
        }
        logger.info("Workout resumed")
    }

    func finishWorkout() {
        workoutState = .summary
        cameraManager.stop()
        workoutTimer?.invalidate()

        // Complete current set
        if let set = currentSet {
            set.complete()
            completedSets.append(set)
        }

        // Finalize session
        if let session = workoutSession {
            session.endTime = Date()
            session.sets = completedSets
            session.caloriesEstimate = totalCalories
            session.averageFormScore = completedSets.isEmpty ? 0 :
                completedSets.reduce(0.0) { $0 + $1.formScoreOverall } / Double(completedSets.count)
        }

        if settings.audioFeedbackEnabled {
            let totalReps = completedSets.reduce(0) { $0 + $1.completedReps }
            audioService.announceWorkoutEnd(totalReps: totalReps)
        }

        let totalRepsCount = completedSets.reduce(0) { $0 + $1.completedReps }
        let avgScore = completedSets.isEmpty ? 0.0 :
            completedSets.reduce(0.0) { $0 + $1.formScoreOverall } / Double(completedSets.count)
        AnalyticsService.shared.trackWorkoutCompleted(
            duration: elapsedTime,
            reps: totalRepsCount,
            avgScore: avgScore,
            exercises: completedSets.map { $0.exerciseTypeRaw }
        )

        logger.info("Workout finished: \(self.completedSets.count) sets, \(self.totalCalories, format: .fixed(precision: 0)) kcal")
    }

    // MARK: - Exercise Switching

    func switchExercise(to exercise: ExerciseType) {
        // Complete current set
        if let set = currentSet {
            set.complete()
            completedSets.append(set)
        }

        currentExercise = exercise
        repCount = 0
        repEngine.reset()
        currentFormFeedback = []
        latestFormScore = nil

        // Start new set
        currentSet = ExerciseSet(exerciseType: exercise)

        if settings.audioFeedbackEnabled {
            audioService.speak("Switching to \(exercise.displayName)")
        }

        logger.info("Switched to: \(exercise.displayName)")
    }

    // MARK: - Frame Processing

    private func processFrame(_ pixelBuffer: CVPixelBuffer) {
        frameCount += 1

        // Skip frames for performance
        guard frameCount % settings.frameSkipInterval == 0 else { return }
        guard workoutState == .active else { return }

        let startTime = CACurrentMediaTime()

        Task { @MainActor [weak self] in
            guard let self else { return }

            do {
                guard let pose = try await self.poseDetector.detectPose(in: pixelBuffer) else {
                    self.currentPose = nil
                    return
                }

                let inferenceTime = (CACurrentMediaTime() - startTime) * 1000
                self.performanceMetrics.recordFrame(inferenceTimeMs: inferenceTime, poseConfidence: pose.overallConfidence)

                self.currentPose = pose

                // Form analysis
                let feedback = self.formAnalyzer.analyze(
                    pose: pose,
                    exercise: self.currentExercise,
                    settings: self.settings
                )
                self.currentFormFeedback = feedback

                // Voice feedback for corrections
                if self.settings.voiceCoachEnabled {
                    for item in feedback where item.type == .correction || item.type == .warning {
                        self.audioService.speak(feedback: item)
                    }
                }

                // Rep counting
                if self.currentExercise.isRepBased {
                    if let event = self.repEngine.processPose(pose, exercise: self.currentExercise) {
                        self.handleRepCompleted(event)
                    }
                }

            } catch {
                self.logger.error("Frame processing error: \(error.localizedDescription)")
            }
        }
    }

    private func handleRepCompleted(_ event: RepEvent) {
        repCount = event.repNumber
        latestFormScore = event.formScore

        // Update set
        currentSet?.recordRep(formScore: event.formScore)

        // Calorie estimation
        let caloriesPerRep = AppConstants.HealthKit.caloriesPerRep[currentExercise] ?? 0.3
        totalCalories += caloriesPerRep

        // Feedback
        if settings.hapticFeedbackEnabled {
            if event.formScore.isGoodForm {
                HapticManager.goodForm()
            }
            HapticManager.repCompleted()
        }

        if settings.audioFeedbackEnabled {
            audioService.announceRep(event.repNumber, formScore: event.formScore.overall)
        }

        AnalyticsService.shared.trackRepCompleted(exercise: currentExercise, formScore: event.formScore.overall)

        logger.info("Rep \(event.repNumber): score=\(event.formScore.overall, format: .fixed(precision: 0))")
    }

    // MARK: - HealthKit

    func saveToHealthKit() async {
        guard settings.saveToHealthKit else { return }

        do {
            try await healthKitService.requestAuthorization()
            try await healthKitService.saveWorkout(
                startDate: workoutStartTime ?? Date(),
                endDate: Date(),
                totalCalories: totalCalories,
                exerciseTypes: completedSets.map { $0.exerciseTypeRaw }
            )
            logger.info("Saved to HealthKit")
        } catch {
            logger.error("HealthKit save failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Persistence

    func saveWorkout() {
        guard let session = workoutSession else { return }
        do {
            let store = try WorkoutStore()
            try store.save(session)
            logger.info("Workout saved locally")
        } catch {
            logger.error("Local save failed: \(error.localizedDescription)")
            alertContext = AlertContext(error: .workoutSaveFailed(error.localizedDescription))
        }
    }

    // MARK: - Settings

    func updateSettings(_ newSettings: WorkoutSettings) {
        settings = newSettings
        settings.save()
        audioService.setEnabled(newSettings.audioFeedbackEnabled && newSettings.voiceCoachEnabled)
        AnalyticsService.shared.trackSettingsChanged(setting: "updated", value: "batch")
    }

    // MARK: - Cleanup

    func cleanup() {
        cameraManager.stop()
        workoutTimer?.invalidate()
        audioService.stop()
    }
}
