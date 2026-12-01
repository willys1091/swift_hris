import AVFoundation
import SwiftUI
import UIKit

@Observable
final class SelfieCamera {
    enum Status {
        case idle
        case starting
        case running
        case denied
        case unavailable
    }

    private(set) var status: Status = .idle
    private(set) var isBusy = false
    private(set) var capturesDepth = false

    @ObservationIgnored let previewLayer = AVCaptureVideoPreviewLayer()

    @ObservationIgnored private let engine = SelfieCameraEngine()
    @ObservationIgnored private var wantsRunning = false
    @ObservationIgnored private var rotation: AVCaptureDevice.RotationCoordinator?
    @ObservationIgnored private var rotationObservation: NSKeyValueObservation?

    init() {
        previewLayer.session = engine.session
        previewLayer.videoGravity = .resizeAspectFill
    }

    var isRunning: Bool { status == .running }

    func start() async {
        wantsRunning = true
        guard status != .running, status != .starting else { return }

        guard await Self.authorize() else {
            status = .denied
            return
        }
        guard wantsRunning else { return }

        status = .starting
        guard let started = await engine.start() else {
            status = .unavailable
            return
        }
        guard wantsRunning else {
            engine.stop()
            status = .idle
            return
        }

        capturesDepth = started.depth
        bindRotation(to: started.device)
        status = .running
    }

    func stop() {
        wantsRunning = false
        engine.stop()
        if status == .running || status == .starting {
            status = .idle
        }
    }

    func capture() async -> SelfieShot? {
        guard isRunning, !isBusy else { return nil }
        isBusy = true
        defer { isBusy = false }

        let angle = rotation?.videoRotationAngleForHorizonLevelCapture ?? 90

        return await engine.capture(rotationAngle: angle)
    }

    private func bindRotation(to device: AVCaptureDevice) {
        let coordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: previewLayer)
        rotation = coordinator
        applyPreviewRotation(coordinator.videoRotationAngleForHorizonLevelPreview)
        rotationObservation = coordinator.observe(
            \.videoRotationAngleForHorizonLevelPreview,
            options: [.new]
        ) { [weak self] coordinator, _ in
            let angle = coordinator.videoRotationAngleForHorizonLevelPreview
            MainActor.assumeIsolated { self?.applyPreviewRotation(angle) }
        }
    }

    private func applyPreviewRotation(_ angle: CGFloat) {
        guard let connection = previewLayer.connection,
              connection.isVideoRotationAngleSupported(angle) else { return }
        connection.videoRotationAngle = angle
    }

    private static func authorize() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: true
        case .notDetermined: await AVCaptureDevice.requestAccess(for: .video)
        default: false
        }
    }
}

nonisolated struct SelfieShot {
    /// Foto seperti dilihat sensor (tidak dicerminkan). Pemeriksaan wajah dan
    /// kedalaman memakai yang ini, karena peta kedalamannya searah dengannya.
    let image: UIImage
    let depth: AVDepthData?

    /// Foto yang sama dicerminkan kiri-kanan, seperti pratinjau kamera depan.
    /// Inilah yang ditampilkan dan diunggah, sama seperti sebelum ini.
    var mirrored: UIImage { image.mirroredHorizontally }
}

nonisolated extension UIImage {
    /// Gambar yang sama, dicerminkan kiri-kanan. Hanya penanda orientasinya
    /// yang diganti; pikselnya tidak disalin.
    var mirroredHorizontally: UIImage {
        guard let cgImage else { return self }

        return UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation.mirroredHorizontally)
    }
}

nonisolated extension UIImage.Orientation {
    /// Orientasi yang tampilannya cerminan kiri-kanan dari orientasi ini.
    var mirroredHorizontally: UIImage.Orientation {
        switch self {
        case .up: .upMirrored
        case .upMirrored: .up
        case .down: .downMirrored
        case .downMirrored: .down
        case .left: .rightMirrored
        case .rightMirrored: .left
        case .right: .leftMirrored
        case .leftMirrored: .right
        @unknown default: self
        }
    }
}

nonisolated private final class SelfieCameraEngine: @unchecked Sendable {
    let session = AVCaptureSession()

    private let queue = DispatchQueue(label: "app.aglift.hris.selfie-camera")
    private let photoOutput = AVCapturePhotoOutput()
    private var input: AVCaptureDeviceInput?
    private var inFlight: [Int64: PhotoCaptureProcessor] = [:]

    func start() async -> (device: AVCaptureDevice, depth: Bool)? {
        await withCheckedContinuation { continuation in
            queue.async {
                continuation.resume(returning: self.startOnQueue())
            }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    func capture(rotationAngle: CGFloat) async -> SelfieShot? {
        await withCheckedContinuation { continuation in
            queue.async {
                guard self.session.isRunning,
                      let connection = self.photoOutput.connection(with: .video) else {
                    continuation.resume(returning: nil)
                    return
                }

                if connection.isVideoRotationAngleSupported(rotationAngle) {
                    connection.videoRotationAngle = rotationAngle
                }
                // Fotonya TIDAK dicerminkan saat dijepret; cerminan yang terlihat
                // dan terkirim dibuat sesudahnya (SelfieShot.mirrored). Dengan
                // begitu penanda orientasi foto hanya berisi putaran, dan
                // putaran itulah satu-satunya yang perlu diterapkan ke peta
                // kedalaman supaya kotak wajah jatuh di tempat yang sama. Cara
                // kamera menyerahkan peta untuk jepretan yang dicerminkan
                // tidak terdokumentasi, dan peta yang tercermin terhadap
                // fotonya akan membuat pemeriksaan kedalaman mengukur tembok.
                if connection.isVideoMirroringSupported {
                    connection.automaticallyAdjustsVideoMirroring = false
                    connection.isVideoMirrored = false
                }

                let settings = AVCapturePhotoSettings()
                if self.photoOutput.isDepthDataDeliveryEnabled {
                    settings.isDepthDataDeliveryEnabled = true
                    settings.embedsDepthDataInPhoto = false
                    // Peta MENTAH, bukan yang difilter (bawaannya). Filter
                    // mengisi lubang dengan nilai karangan dari tetangganya -
                    // bagus untuk efek potret, tapi yang diukur FaceDepth lalu
                    // bukan lagi bacaan sensor. Lubang di peta mentah berupa
                    // NaN dan dilewati saat mengukur.
                    settings.isDepthDataFiltered = false
                }
                let id = settings.uniqueID
                let processor = PhotoCaptureProcessor { shot in
                    self.queue.async { self.inFlight[id] = nil }
                    continuation.resume(returning: shot)
                }
                self.inFlight[id] = processor
                self.photoOutput.capturePhoto(with: settings, delegate: processor)
            }
        }
    }

    private func startOnQueue() -> (device: AVCaptureDevice, depth: Bool)? {
        if input == nil {
            let front = AVCaptureDevice.default(.builtInTrueDepthCamera, for: .video, position: .front)
                ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
            guard let device = front,
                  let newInput = try? AVCaptureDeviceInput(device: device) else {
                return nil
            }

            session.beginConfiguration()
            session.sessionPreset = .photo
            guard session.canAddInput(newInput), session.canAddOutput(photoOutput) else {
                session.commitConfiguration()
                return nil
            }
            session.addInput(newInput)
            session.addOutput(photoOutput)
            photoOutput.isDepthDataDeliveryEnabled = photoOutput.isDepthDataDeliverySupported
            session.commitConfiguration()
            input = newInput
        }

        if !session.isRunning {
            session.startRunning()
        }

        guard let device = input?.device else { return nil }

        return (device, photoOutput.isDepthDataDeliveryEnabled)
    }
}

nonisolated private final class PhotoCaptureProcessor: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: (SelfieShot?) -> Void
    private var shot: SelfieShot?

    init(completion: @escaping (SelfieShot?) -> Void) {
        self.completion = completion
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: (any Swift.Error)?
    ) {
        guard error == nil,
              let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        shot = SelfieShot(image: image, depth: photo.depthData)
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
        error: (any Swift.Error)?
    ) {
        completion(shot)
    }
}

struct SelfieCameraPreview: UIViewRepresentable {
    let camera: SelfieCamera

    func makeUIView(context: Context) -> PreviewView {
        PreviewView(previewLayer: camera.previewLayer)
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        private let previewLayer: AVCaptureVideoPreviewLayer

        init(previewLayer: AVCaptureVideoPreviewLayer) {
            self.previewLayer = previewLayer
            super.init(frame: .zero)
            backgroundColor = .black
            layer.addSublayer(previewLayer)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            previewLayer.frame = bounds
            CATransaction.commit()
        }
    }
}
