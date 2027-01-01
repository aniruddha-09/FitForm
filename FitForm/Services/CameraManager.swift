import AVFoundation
import os.log

/// Manages AVCaptureSession for real-time camera frames.
final class CameraManager: NSObject, @unchecked Sendable {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Camera")
    private let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.fitform.camera.session")
    private let outputQueue = DispatchQueue(label: "com.fitform.camera.output", qos: .userInteractive)

    /// Called on every frame with the pixel buffer.
    var onFrameCaptured: ((CVPixelBuffer) -> Void)?

    /// The preview layer for SwiftUI embedding.
    var previewLayer: AVCaptureVideoPreviewLayer {
        let layer = AVCaptureVideoPreviewLayer(session: captureSession)
        layer.videoGravity = .resizeAspectFill
        return layer
    }

    var isRunning: Bool { captureSession.isRunning }

    // MARK: - Setup

    func configure() throws {
        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }

        captureSession.sessionPreset = .high

        // Camera input — front camera for self-facing exercises
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            logger.error("Front camera unavailable")
            throw AppError.cameraUnavailable
        }

        let input = try AVCaptureDeviceInput(device: camera)
        guard captureSession.canAddInput(input) else {
            logger.error("Cannot add camera input")
            throw AppError.cameraUnavailable
        }
        captureSession.addInput(input)

        // Video output
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.setSampleBufferDelegate(self, queue: outputQueue)

        guard captureSession.canAddOutput(videoOutput) else {
            logger.error("Cannot add video output")
            throw AppError.cameraUnavailable
        }
        captureSession.addOutput(videoOutput)

        // Lock orientation to portrait
        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90
            }
            connection.isVideoMirrored = true
        }

        logger.info("Camera configured successfully")
    }

    // MARK: - Session Control

    func start() {
        guard !captureSession.isRunning else { return }
        sessionQueue.async { [weak self] in
            self?.captureSession.startRunning()
            self?.logger.info("Camera session started")
        }
    }

    func stop() {
        guard captureSession.isRunning else { return }
        sessionQueue.async { [weak self] in
            self?.captureSession.stopRunning()
            self?.logger.info("Camera session stopped")
        }
    }

    // MARK: - Camera Switch

    func switchCamera() throws {
        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }

        guard let currentInput = captureSession.inputs.first as? AVCaptureDeviceInput else { return }
        let newPosition: AVCaptureDevice.Position = currentInput.device.position == .front ? .back : .front

        guard let newCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition) else {
            throw AppError.cameraUnavailable
        }

        let newInput = try AVCaptureDeviceInput(device: newCamera)
        captureSession.removeInput(currentInput)

        if captureSession.canAddInput(newInput) {
            captureSession.addInput(newInput)
        } else {
            captureSession.addInput(currentInput) // restore
            throw AppError.cameraUnavailable
        }

        // Update mirroring
        if let connection = videoOutput.connection(with: .video) {
            connection.isVideoMirrored = (newPosition == .front)
        }

        logger.info("Switched to \(newPosition == .front ? "front" : "back") camera")
    }

    // MARK: - Permissions

    static func requestAccess() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        onFrameCaptured?(pixelBuffer)
    }
}
