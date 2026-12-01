import AppIntents
import SwiftUI
import WidgetKit

@main
struct HrisWidgetBundle: WidgetBundle {
    var body: some Widget {
        AttendanceStatusWidget()
        ClockControl()
    }
}

/// Tombol di Control Center. Aksinya membuka app, bukan mengirim absensi
/// langsung: endpoint absensi butuh koordinat, harus lolos IP whitelist, dan
/// bisa mewajibkan selfie — tidak ada yang bisa dijamin dari tombol pintasan.
struct ClockControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "app.aglift.hris.control.clock") {
            ControlWidgetButton(action: OpenAttendanceIntent()) {
                Label("Absensi", systemImage: "clock.badge.checkmark")
            }
        }
        .displayName("Absensi")
        .description("Buka layar absensi AGLIFT HRIS.")
    }
}

struct OpenAttendanceIntent: AppIntent {
    static var title: LocalizedStringResource = "Buka Absensi"
    static var description = IntentDescription("Membuka AGLIFT HRIS di layar absensi.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        AttendanceWidgetStore.requestRoute(.attendance)
        return .result()
    }
}

struct ClockInIntent: AppIntent {
    static var title: LocalizedStringResource = "Absen Masuk"
    static var description = IntentDescription("Membuka layar absen masuk AGLIFT HRIS.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        AttendanceWidgetStore.requestRoute(.clockIn)
        return .result()
    }
}

struct ClockOutIntent: AppIntent {
    static var title: LocalizedStringResource = "Absen Pulang"
    static var description = IntentDescription("Membuka layar absen pulang AGLIFT HRIS.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        AttendanceWidgetStore.requestRoute(.clockOut)
        return .result()
    }
}
