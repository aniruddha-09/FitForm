import AVFoundation
import os.log

/// Provides voice coaching feedback using AVSpeechSynthesizer.
final class AudioFeedbackService: @unchecked Sendable {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Audio")
    private let synthesizer = AVSpeechSynthesizer()
    private var isEnabled = true
    private var lastSpokenMessage = ""
    private var lastSpokenTime: TimeInterval = 0

    /// Minimum interval between identical messages (seconds).
    private let deduplicationInterval: TimeInterval = 5

    // MARK: - Configuration

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        if !enabled {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
            try session.setActive(true)
            logger.info("Audio session configured")
        } catch {
            logger.error("Audio session setup failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Speech

    func speak(_ text: String, priority: SpeechPriority = .normal) {
        guard isEnabled else { return }

        // Deduplicate rapid identical messages
        let now = CACurrentMediaTime()
        if text == lastSpokenMessage && (now - lastSpokenTime) < deduplicationInterval {
            return
        }

        if priority == .high {
            synthesizer.stopSpeaking(at: .word)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.1  // slightly faster
        utterance.pitchMultiplier = 1.0
        utterance.volume = 0.9

        switch priority {
        case .low:
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        case .normal:
            break
        case .high:
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.2
            utterance.volume = 1.0
        }

        synthesizer.speak(utterance)
        lastSpokenMessage = text
        lastSpokenTime = now

        logger.debug("Speaking: \(text)")
    }

    /// Speak a FormFeedback item.
    func speak(feedback: FormFeedback) {
        let priority: SpeechPriority = switch feedback.severity {
        case .critical: .high
        case .moderate: .normal
        case .mild: .low
        case .info: .low
        }

        speak(feedback.spokenText, priority: priority)
    }

    /// Announce rep completion.
    func announceRep(_ repNumber: Int, formScore: Double) {
        if formScore >= 80 {
            speak("Rep \(repNumber). Great form!", priority: .normal)
        } else if formScore >= 60 {
            speak("Rep \(repNumber)", priority: .low)
        } else {
            speak("Rep \(repNumber). Watch your form.", priority: .normal)
        }
    }

    /// Countdown announcement.
    func announceCountdown(_ count: Int) {
        speak("\(count)", priority: .high)
    }

    /// Workout start/end.
    func announceWorkoutStart() {
        speak("Workout started. Let's go!", priority: .high)
    }

    func announceWorkoutEnd(totalReps: Int) {
        speak("Workout complete. \(totalReps) total reps. Great job!", priority: .high)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - Types

    enum SpeechPriority {
        case low, normal, high
    }
}
