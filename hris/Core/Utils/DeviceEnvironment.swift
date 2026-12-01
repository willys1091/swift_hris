import Foundation

/// Penjaga absen dari Mac atau simulator, bukan iPhone/iPad sungguhan.
///
/// Mac Apple Silicon bisa memasang app iPhone dari App Store. Mac itu bisa
/// ditinggal menyala di kantor lalu diremote dari rumah: lokasi yang terbaca
/// tetap kantor (dari Wi-Fi) dan tidak berstatus simulasi, jadi geofence dan
/// pemeriksaan lokasi palsu di LocationManager tidak menangkapnya.
///
/// Build Debug - yang dijalankan dari Xcode ke simulator - TIDAK diblokir,
/// supaya pengembangan tetap jalan. Untuk menguji layar blokirnya di build
/// Debug: Edit Scheme > Run > Arguments > Environment Variables, tambahkan
/// HRIS_ENFORCE_DEVICE_CHECK = 1.
///
/// Kode alasan dan urutan kode bantuannya sama dengan app Flutter
/// (lib/core/utils/device_check.dart dan ios/Runner/AppDelegate.swift).
enum DeviceEnvironment {
    /// Alasan perangkat ini dianggap bukan iPhone/iPad; kosong = perangkat asli.
    static let findings: [String] = {
        var found: [String] = []
        let info = ProcessInfo.processInfo
        if info.isiOSAppOnMac { found.append("ios-app-on-mac") }
        if info.isMacCatalystApp { found.append("mac-catalyst") }

        // Simulator diperiksa saat runtime, bukan hanya saat kompilasi: build
        // App Store yang didekripsi bisa dipasang ulang ke Simulator (mis.
        // simforge), dan blok #if targetEnvironment(simulator) tidak ada di
        // binary itu.
        #if targetEnvironment(simulator)
        let simulator = true
        #else
        let simulator = info.environment["SIMULATOR_UDID"] != nil
            || NSHomeDirectory().contains("/Library/Developer/CoreSimulator/")
        #endif
        if simulator { found.append("simulator") }

        // Sinyal Mac kedua yang tidak bergantung pada ProcessInfo: container
        // app iOS di Mac (dan di Simulator) ada di bawah /Users/, sedangkan di
        // iPhone/iPad asli selalu di /var/mobile atau /private/var/mobile.
        if NSHomeDirectory().hasPrefix("/Users/") { found.append("home-on-mac") }

        return found
    }()

    /// true bila absen harus ditolak di perangkat ini (sebelum saklar darurat
    /// device_check di config cabang; lihat ConfigViewModel.isDeviceCheckEnabled).
    static let isRestricted: Bool = {
        #if DEBUG
        guard ProcessInfo.processInfo.environment["HRIS_ENFORCE_DEVICE_CHECK"] == "1" else { return false }
        #endif
        return !findings.isEmpty
    }()

    /// Urutan bit kode bantuan. HANYA boleh ditambah di belakang; sama dengan
    /// DeviceCheck.codeOrder di app Flutter, yang juga memuat kode Android.
    static let codeOrder = [
        "build.fingerprint", "build.model", "build.manufacturer", "build.product", "build.hardware",
        "cpu.x86", "prop.qemu", "prop.service", "prop.hardware", "prop.vendor",
        "file", "package", "cpu.apple", "os.chromeos",
        "ios-app-on-mac", "mac-catalyst", "simulator", "home-on-mac",
    ]

    /// Kode kecil di layar blokir. Bagi karyawan tidak bermakna, tapi dari
    /// screenshot-nya tim IT tahu sinyal mana yang menyala bila ada perangkat
    /// asli yang salah tertangkap: tiap bit satu alasan menurut codeOrder, bit
    /// 30 untuk alasan yang tidak dikenal.
    static var supportCode: String {
        let mask = findings.reduce(0) { mask, reason in
            mask | (1 << (codeOrder.firstIndex(of: reason) ?? 30))
        }
        return String(mask, radix: 16, uppercase: true)
    }
}
