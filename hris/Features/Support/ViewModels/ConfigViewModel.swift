import Foundation
import Observation

@MainActor
@Observable
final class ConfigViewModel {
    private let api: ApiService
    private let storage: StorageService

    private var configs: [String: AppConfigPayload] = [:]
    var isLoading = false
    var errorMessage: String?

    /// Titik geofence cabang karyawan ini. Kosong berarti server tidak menilai
    /// lokasi sama sekali, jadi app tidak boleh berpura-pura tahu batasnya.
    var locations: [GeofenceLocation] = []

    /// Ketidakpastian GPS maksimum yang dimaafkan server, dalam meter.
    var gpsTolerance = 0

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchConfig(_ key: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let data = try await api.get("/config/\(key)")
            let response = try api.decode(AppConfigResponse.self, from: data)
            if let payload = response.payload {
                configs[key] = payload
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Support.errorWithDetail(error.localizedDescription)
        }
    }

    /// Seluruh setting cabang sekaligus, berikut titik geofence-nya.
    ///
    /// Satu panggilan menggantikan beberapa fetchConfig() per kunci, dan hanya
    /// lewat sini titik geofence bisa didapat - endpoint per-kunci tidak
    /// memuatnya.
    func fetchAll() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let data = try await api.get("/config")
            let response = try api.decode(AppConfigListResponse.self, from: data)

            // Daftarnya MENGGANTIKAN isi lama, bukan menambal. Kunci yang
            // barisnya sudah dihapus di server (atau milik pengguna cabang lain
            // yang tadi login di HP ini) tidak boleh terus hidup di memori -
            // saklar darurat yang sudah dicabut akan tetap mematikan
            // pemeriksaannya sampai app ditutup.
            var fresh: [String: AppConfigPayload] = [:]
            for payload in response.payload {
                if let key = payload.key { fresh[key] = payload }
            }
            configs = fresh

            locations = response.locations
            gpsTolerance = response.gpsTolerance
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Support.errorWithDetail(error.localizedDescription)
        }
    }

    func getConfig(_ key: String) -> AppConfigPayload? {
        configs[key]
    }

    var isSelfieRequired: Bool {
        configs["selfie"]?.asBool ?? false
    }

    var isLocationChecked: Bool {
        configs["location_check"]?.asBool ?? false
    }

    /// Saklar darurat pemeriksaan Mac/simulator di layar absen (DeviceEnvironment).
    ///
    /// Kunci `device_check` sengaja tidak ada di cabang mana pun, dan tanpa
    /// kunci itu pemeriksaannya MENYALA. Hanya nilai "0" atau "false" yang
    /// eksplisit yang mematikannya - untuk membuka blokir seketika bila ternyata
    /// ada perangkat asli yang salah tertangkap, tanpa menunggu rilis app baru.
    /// asBool tidak dipakai: nilai kosong atau rusak tidak boleh diam-diam
    /// mematikannya. Sama dengan ConfigProvider.isDeviceCheckEnabled di Flutter.
    var isDeviceCheckEnabled: Bool {
        Self.deviceCheckEnabled(from: configs["device_check"]?.value)
    }

    static func deviceCheckEnabled(from value: String?) -> Bool {
        let normalized = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return normalized != "0" && normalized != "false"
    }

    /// Saklar darurat pemeriksaan "wajah asli" (peta kedalaman TrueDepth) pada
    /// swafoto absen; lihat FaceDepth.
    ///
    /// Kunci `liveness_check` sengaja tidak ada di cabang mana pun dan tanpa
    /// kunci itu pemeriksaannya MENYALA - supaya bila ada iPhone yang sensornya
    /// membuat wajah asli terbaca rata, cabangnya bisa dibuka seketika tanpa
    /// menunggu rilis app baru. Barisnya diisi tangan (belum ada layar admin),
    /// jadi selain "0" dan "false" diterima juga "off" dan "no": saklar yang
    /// tujuannya MEMBUKA blokir tidak boleh gagal karena ejaan nilainya.
    var isLivenessCheckEnabled: Bool {
        Self.livenessCheckEnabled(from: configs["liveness_check"]?.value)
    }

    static func livenessCheckEnabled(from value: String?) -> Bool {
        guard let normalized = value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() else {
            return true
        }

        return !["0", "false", "off", "no"].contains(normalized)
    }
}
