import SwiftUI

enum AppStatus {
    static let approved = Color(hex: 0x66BB6A)
    static let rejected = Color(hex: 0xEF5350)
    static let pending = Color(hex: 0xFFA726)

    /// Pengajuan yang masih boleh dihapus pemiliknya: yang belum disentuh
    /// approver. Cerminan statusBelumDiproses() di server - yang sudah
    /// disetujui, DITOLAK, dibatalkan, atau sedang diproses ditolak server
    /// dengan 403, jadi tombol hapusnya tidak boleh muncul sama sekali.
    /// Salinannya ada di `AppStatus` app Flutter.
    static func canDeleteRequest(_ status: String?) -> Bool {
        ["pending", "active"].contains(status?.lowercased() ?? "")
    }

    /// Claim sengaja masih boleh dihapus saat "on progress"
    /// (ClaimMobileService::deleteRequest).
    static func canDeleteClaim(_ status: String?) -> Bool {
        canDeleteRequest(status) || status?.lowercased() == "on progress"
    }

    /// Visit hanya selama "active" (VisitAttendanceService::deleteRequest).
    static func canDeleteVisit(_ status: String?) -> Bool {
        status?.lowercased() == "active"
    }

    static func color(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "active", "pending": pending
        case "approved", "approve": approved
        case "rejected", "reject": rejected
        default: Color(hex: 0x9E9E9E)
        }
    }

    static func config(_ status: String?) -> (bg: Color, color: Color, icon: String, label: String) {
        switch status?.lowercased() {
        case "active", "pending":
            (bg: Color(hex: 0xFFF3CD), color: Color(hex: 0x856404), icon: "clock", label: L10n.Core.statusPending)
        case "approved", "approve":
            (bg: Color(hex: 0xD1E7DD), color: Color(hex: 0x0F5132), icon: "checkmark.circle.fill", label: L10n.Core.statusApproved)
        case "rejected", "reject":
            (bg: Color(hex: 0xF8D7DA), color: Color(hex: 0x721C24), icon: "xmark.circle.fill", label: L10n.Core.statusRejected)
        default:
            (bg: Color(hex: 0xE2E3E5), color: Color(hex: 0x41464B), icon: "hourglass", label: L10n.Core.statusPending)
        }
    }
}
