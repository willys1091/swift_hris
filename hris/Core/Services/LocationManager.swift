import CoreLocation

enum LocationError: LocalizedError {
    case serviceDisabled
    case permissionDenied
    case unavailable
    case simulated
    case inaccurate

    var errorDescription: String? {
        switch self {
        case .serviceDisabled: L10n.Core.locationServiceDisabled
        case .permissionDenied: L10n.Core.locationPermissionDenied
        case .unavailable: L10n.Core.locationTimeout
        case .simulated: L10n.Core.locationSimulated
        case .inaccurate: L10n.Core.locationInaccurate
        }
    }
}

@MainActor
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var authorizationContinuations: [CheckedContinuation<CLAuthorizationStatus, Never>] = []
    private var fixContinuations: [CheckedContinuation<CLLocation?, Never>] = []

    /// Fix terbaik yang terkumpul selama satu permintaan berlangsung.
    private var bestFix: CLLocation?
    private var deadline: Task<Void, Never>?
    private var targetAccuracy: CLLocationDistance = 20

    private let maxHorizontalAccuracy: CLLocationDistance = 150
    private let maxLocationAge: TimeInterval = 120
    private let sharpeningWindow: Duration = .seconds(8)

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    enum Access {
        case granted
        case notDetermined
        case denied
        case servicesOff
        case reducedAccuracy
    }

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    func access() async -> Access {
        let servicesOn = await Task.detached { CLLocationManager.locationServicesEnabled() }.value
        guard servicesOn else { return .servicesOff }

        switch manager.authorizationStatus {
        case .notDetermined:
            return .notDetermined
        case .authorizedAlways, .authorizedWhenInUse:
            return manager.accuracyAuthorization == .reducedAccuracy ? .reducedAccuracy : .granted
        default:
            return .denied
        }
    }

    func requestWhenInUseAuthorization() async -> CLAuthorizationStatus {
        let status = manager.authorizationStatus
        guard status == .notDetermined else { return status }
        return await withCheckedContinuation { continuation in
            authorizationContinuations.append(continuation)
            manager.requestWhenInUseAuthorization()
        }
    }

    /// Fix TERBAIK dalam beberapa detik, bukan fix pertama yang datang.
    ///
    /// `requestLocation()` menyerahkan fix pertama yang dianggap layak oleh
    /// CoreLocation. Di dalam gedung itu sering hasil triangulasi WiFi dengan
    /// galat ratusan meter, dan justru itulah yang selama ini terkirim sebagai
    /// koordinat absensi lalu ditolak server sebagai di luar radius. Pembaruan
    /// karena itu dibiarkan menajam beberapa detik dan yang terbaik yang
    /// dipakai - ditutup lebih awal begitu akurasinya sudah cukup menjawab,
    /// jadi di lapangan terbuka tetap terasa seketika.
    ///
    /// `targetAccuracy` sebaiknya diikat ke radius geofence yang berlaku:
    /// menunggu +/-10 m di area ber-radius 500 m hanya membuang waktu.
    func currentLocation(
        window: Duration? = nil,
        targetAccuracy: CLLocationDistance? = nil
    ) async throws -> CLLocation {
        let status = await requestWhenInUseAuthorization()
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            throw LocationError.permissionDenied
        }

        let location = await withCheckedContinuation { (continuation: CheckedContinuation<CLLocation?, Never>) in
            self.targetAccuracy = targetAccuracy ?? 20
            bestFix = nil
            fixContinuations.append(continuation)
            manager.startUpdatingLocation()

            let duration = window ?? sharpeningWindow

            deadline?.cancel()
            deadline = Task { [weak self] in
                try? await Task.sleep(for: duration)
                guard !Task.isCancelled else { return }
                self?.finishFix()
            }
        }

        guard let location else { throw LocationError.unavailable }

        try validate(location)
        return location
    }

    /// Tutup permintaan yang berjalan dan serahkan fix terbaik yang terkumpul.
    private func finishFix() {
        deadline?.cancel()
        deadline = nil
        manager.stopUpdatingLocation()

        let continuations = fixContinuations
        let result = bestFix
        fixContinuations = []
        bestFix = nil

        continuations.forEach { $0.resume(returning: result) }
    }

    private func collect(_ locations: [CLLocation]) {
        guard !fixContinuations.isEmpty else { return }

        for location in locations {
            // Akurasi negatif adalah cara CoreLocation menyatakan fix tak sahih.
            guard location.horizontalAccuracy >= 0 else { continue }

            if bestFix == nil || location.horizontalAccuracy < bestFix!.horizontalAccuracy {
                bestFix = location
            }
        }

        if let best = bestFix, best.horizontalAccuracy <= targetAccuracy {
            finishFix()
        }
    }

    private func validate(_ location: CLLocation) throws {
        // Simulator selalu melaporkan lokasi tersimulasi, jadi pemeriksaan ini
        // hanya berlaku di perangkat sungguhan.
        #if !targetEnvironment(simulator)
        if let source = location.sourceInformation,
           source.isSimulatedBySoftware || source.isProducedByAccessory {
            throw LocationError.simulated
        }
        #endif

        guard location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= maxHorizontalAccuracy else {
            throw LocationError.inaccurate
        }

        guard abs(location.timestamp.timeIntervalSinceNow) <= maxLocationAge else {
            throw LocationError.unavailable
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Foundation.Thread.isMainThread
            ? MainActor.assumeIsolated { resolveAuthorization(status) }
            : DispatchQueue.main.async { self.resolveAuthorization(status) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Foundation.Thread.isMainThread
            ? MainActor.assumeIsolated { collect(locations) }
            : DispatchQueue.main.async { self.collect(locations) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Swift.Error) {
        // Fix yang sudah terkumpul tetap dipakai: kegagalan di tengah jalan
        // tidak membatalkan yang sudah didapat sebelumnya.
        Foundation.Thread.isMainThread
            ? MainActor.assumeIsolated { finishFix() }
            : DispatchQueue.main.async { self.finishFix() }
    }

    private func resolveAuthorization(_ status: CLAuthorizationStatus) {
        guard status != .notDetermined else { return }
        let continuations = authorizationContinuations
        authorizationContinuations = []
        continuations.forEach { $0.resume(returning: status) }
    }

}
