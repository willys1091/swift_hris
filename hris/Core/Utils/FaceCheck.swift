import AVFoundation
import CoreImage
import UIKit
import Vision
import simd

/// Pemeriksa wajah untuk swafoto absensi. Ambangnya sengaja dikembarkan dengan
/// util `FaceCheck` di app Flutter dan halaman absen web supaya ketiganya
/// menolak hal yang sama: foto tanpa wajah, wajah yang cuma numpang di latar,
/// atau wajah yang terpotong dan menoleh.
nonisolated enum FaceCheck {
    enum Result {
        case ok
        /// Tidak ada wajah yang cukup besar.
        case noFace
        /// Ada wajah, tapi terpotong tepi foto atau tidak menghadap kamera.
        case notFull
        case multipleFaces
        case covered
        case eyesClosed
        /// Peta kedalaman membuktikan permukaannya rata: foto cetak atau layar.
        case notLive
    }

    /// Putusan berikut hasil ukur kedalamannya. Ukurannya ikut dibawa keluar
    /// supaya layar bisa menampilkan kode diagnosa saat menolak: tanpa angka
    /// itu, wajah asli yang salah ditolak di lapangan mustahil ditelusuri.
    nonisolated struct Report: Sendable {
        let result: Result
        /// nil bila kedalaman tidak diperiksa: HP tanpa TrueDepth, saklarnya
        /// dimatikan, atau fotonya sudah gugur di pemeriksaan sebelumnya.
        let depth: FaceDepth.Verdict?

        init(_ result: Result, depth: FaceDepth.Verdict? = nil) {
            self.result = result
            self.depth = depth
        }
    }

    /// Lebar wajah terkecil yang diterima, sebagai rasio terhadap lebar foto.
    ///
    /// Swafoto sejangkauan lengan mengisi 30-60% lebar; 15% sudah menolak
    /// wajah kecil di latar - poster, layar HP lain, orang lewat - tanpa
    /// menolak swafoto yang diambil agak jauh. Kotak wajah Vision sedikit
    /// lebih rapat daripada detektor web, tapi selisihnya jauh di bawah jarak
    /// antara swafoto dan ambang ini.
    static let minFaceRatio: CGFloat = 0.15

    /// Batas kepala menoleh ke samping dan mendongak/menunduk, dalam derajat.
    /// Swafoto biasa ada di bawah 25 derajat; lewat dari ini separuh wajah
    /// mulai tersembunyi di balik hidung atau dagu.
    static let maxYaw = 30.0
    static let maxPitch = 25.0

    static let otherFaceRatio: CGFloat = 0.4
    static let minHandJointsOnFace = 3
    static let minHandJointConfidence: Float = 0.3

    /// Selisih rasio lebar/tinggi yang masih dianggap "peta kedalaman dan foto
    /// membingkai hal yang sama". Lebih dari ini kotak wajahnya tidak bisa
    /// dipetakan ke peta kedalaman, jadi kedalamannya tidak dipakai.
    static let maxAspectMismatch = 0.03

    /// Fail-closed untuk WAJAH: kalau Vision sendiri gagal, fotonya dianggap
    /// tanpa wajah. Foto yang tidak bisa diperiksa sama tidak terbuktinya
    /// dengan foto tembok.
    ///
    /// Kedalaman sebaliknya, fail-open: `notLive` hanya keluar bila peta
    /// kedalaman MEMBUKTIKAN bidang datar. Kedalaman yang kosong atau tidak
    /// terbaca tidak menolak siapa pun; lihat FaceDepth.
    ///
    /// - Parameter checksDepth: false untuk HP tanpa TrueDepth atau bila
    ///   saklar `liveness_check` cabang dimatikan.
    @concurrent
    static func check(_ image: UIImage, depth: AVDepthData? = nil, checksDepth: Bool = false) async -> Report {
        guard let cgImage = image.cgImage else { return Report(.noFace) }

        let orientation = CGImagePropertyOrientation(image.imageOrientation)

        do {
            // Orientasinya WAJIB ikut. Foto kamera disimpan menyamping dengan
            // penanda orientasi; tanpa penanda itu Vision memang masih bisa
            // menemukan wajahnya, tapi kotaknya diukur terhadap sisi foto yang
            // salah sehingga rasio dan batas tepi di bawah tidak berarti apa-apa.
            let faces = try await DetectFaceRectanglesRequest().perform(
                on: cgImage,
                orientation: orientation
            )

            guard let face = faces.max(by: { $0.boundingBox.width < $1.boundingBox.width }),
                  face.boundingBox.width >= minFaceRatio else { return Report(.noFace) }

            let others = faces.filter {
                $0.uuid != face.uuid && $0.boundingBox.width >= face.boundingBox.width * otherFaceRatio
            }

            guard others.isEmpty else { return Report(.multipleFaces) }
            guard isFull(face) else { return Report(.notFull) }

            var handRequest = DetectHumanHandPoseRequest()
            handRequest.maximumHandCount = 4
            let hands = try await handRequest.perform(on: cgImage, orientation: orientation)

            guard !hands.contains(where: { covers(face, with: $0) }) else { return Report(.covered) }
            guard !eyesClosed(on: cgImage, orientation: orientation, face: face) else { return Report(.eyesClosed) }

            guard checksDepth else { return Report(.ok) }

            let verdict = depthVerdict(
                of: depth,
                orientation: orientation,
                imageSize: image.size,
                box: face.boundingBox.cgRect
            )

            return Report(verdict.isFlat ? .notLive : .ok, depth: verdict)
        } catch {
            return Report(.noFace)
        }
    }

    /// Vision menaksir kotak wajah UTUH walau sebagian wajahnya di luar foto -
    /// separuh wajah di tepi kiri menghasilkan kotak yang mulai di x negatif.
    /// Kotak yang keluar dari 0...1 karena itu berarti wajahnya terpotong.
    private static func isFull(_ face: FaceObservation) -> Bool {
        let box = face.boundingBox.cgRect

        guard box.minX >= 0, box.minY >= 0, box.maxX <= 1, box.maxY <= 1 else { return false }

        let yaw = abs(face.yaw.converted(to: .degrees).value)
        let pitch = abs(face.pitch.converted(to: .degrees).value)

        return yaw <= maxYaw && pitch <= maxPitch
    }

    private static func covers(_ face: FaceObservation, with hand: HumanHandPoseObservation) -> Bool {
        let box = face.boundingBox.cgRect
        let inner = box.insetBy(dx: box.width * 0.1, dy: box.height * 0.1)
        let onFace = hand.allJoints().values.filter {
            $0.confidence >= minHandJointConfidence && inner.contains($0.location.cgPoint)
        }

        return onFace.count >= minHandJointsOnFace
    }

    private static func eyesClosed(
        on cgImage: CGImage,
        orientation: CGImagePropertyOrientation,
        face: FaceObservation
    ) -> Bool {
        let oriented = CIImage(cgImage: cgImage).oriented(orientation)
        let scale = min(1, 1280 / max(oriented.extent.width, oriented.extent.height))
        let image = oriented.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let bounds = image.extent

        guard let detector = CIDetector(
            ofType: CIDetectorTypeFace,
            context: nil,
            options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
        ) else { return false }

        let target = face.boundingBox.cgRect
        let nearest = detector.features(in: image, options: [CIDetectorEyeBlink: true])
            .compactMap { $0 as? CIFaceFeature }
            .map { feature in
                let x = (feature.bounds.midX - bounds.minX) / bounds.width
                let y = (feature.bounds.midY - bounds.minY) / bounds.height
                return (feature: feature, distance: hypot(x - target.midX, y - target.midY))
            }
            .min { $0.distance < $1.distance }

        guard let nearest, nearest.distance < target.width else { return false }

        return nearest.feature.leftEyeClosed && nearest.feature.rightEyeClosed
    }

    /// Jembatan dari AVDepthData ke FaceDepth: menegakkan peta seperti fotonya,
    /// menjadikannya meter, lalu menyerahkan hitungannya.
    ///
    /// Apa pun yang gagal di sini berakhir sebagai `unmeasured`, bukan
    /// penolakan: peta yang tidak ada, jenisnya tidak bisa diubah, atau
    /// bentuknya tidak sama dengan foto.
    ///
    /// Tidak private supaya bisa diuji dengan AVDepthData buatan tanpa kamera.
    static func depthVerdict(
        of depth: AVDepthData?,
        orientation: CGImagePropertyOrientation,
        imageSize: CGSize,
        box: CGRect
    ) -> FaceDepth.Verdict {
        guard let depth else { return .unmeasured(.missing, FaceDepth.Reading()) }

        // Penanda orientasi foto berlaku juga untuk petanya: keduanya keluar
        // dari kamera dalam posisi sensor, dan fotonya ditegakkan lewat EXIF.
        let oriented = depth.applyingExifOrientation(orientation)
        let type = kCVPixelFormatType_DepthFloat32
        let data: AVDepthData
        if oriented.depthDataType == type {
            data = oriented
        } else if oriented.availableDepthDataTypes.contains(type) {
            // TrueDepth mengirim disparitas (1/meter) secara bawaan.
            data = oriented.converting(toDepthDataType: type)
        } else {
            return .unmeasured(.missing, FaceDepth.Reading())
        }

        let map = data.depthDataMap
        CVPixelBufferLockBaseAddress(map, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(map, .readOnly) }

        let width = CVPixelBufferGetWidth(map)
        let height = CVPixelBufferGetHeight(map)
        let rowBytes = CVPixelBufferGetBytesPerRow(map)

        guard let base = CVPixelBufferGetBaseAddress(map),
              width > 0, height > 0, rowBytes >= width * MemoryLayout<Float32>.stride else {
            return .unmeasured(.missing, FaceDepth.Reading())
        }

        // Kotak wajah diukur terhadap FOTO. Ia hanya berarti di peta kedalaman
        // kalau keduanya membingkai hal yang sama; kamera yang sensornya
        // berbentuk lain dari fotonya tidak boleh menghasilkan penolakan.
        guard imageSize.width > 0, imageSize.height > 0 else {
            return .unmeasured(.layout, FaceDepth.Reading())
        }

        let imageAspect = Double(imageSize.width / imageSize.height)
        let mapAspect = Double(width) / Double(height)

        guard abs(mapAspect / imageAspect - 1) <= maxAspectMismatch else {
            return .unmeasured(.layout, FaceDepth.Reading())
        }

        var values = [Float32](repeating: .nan, count: width * height)
        values.withUnsafeMutableBufferPointer { buffer in
            guard let target = buffer.baseAddress else { return }
            for y in 0..<height {
                let row = base.advanced(by: y * rowBytes).assumingMemoryBound(to: Float32.self)
                target.advanced(by: y * width).update(from: row, count: width)
            }
        }

        return FaceDepth.assess(
            values: values,
            width: width,
            height: height,
            box: box,
            focalLength: focalLength(of: data, mapWidth: width, mapHeight: height)
        )
    }

    /// Panjang fokus dalam piksel peta, dari kalibrasi yang ikut dengan peta.
    /// nil bila kalibrasinya tidak terkirim; FaceDepth lalu memakai taksiran.
    private static func focalLength(of depth: AVDepthData, mapWidth: Int, mapHeight: Int) -> Double? {
        guard let calibration = depth.cameraCalibrationData else { return nil }

        let reference = calibration.intrinsicMatrixReferenceDimensions
        let longest = Double(max(reference.width, reference.height))
        let matrix = calibration.intrinsicMatrix
        let focal = Double(max(matrix.columns.0.x, matrix.columns.1.y))

        guard longest > 0, focal > 0, focal.isFinite else { return nil }

        return focal * Double(max(mapWidth, mapHeight)) / longest
    }
}

nonisolated private extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .upMirrored: self = .upMirrored
        case .down: self = .down
        case .downMirrored: self = .downMirrored
        case .left: self = .left
        case .leftMirrored: self = .leftMirrored
        case .right: self = .right
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
