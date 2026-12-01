extension L10n {
    enum NotificationFeature {
        static var title: String { L10n.t("Notifications", "Notifikasi") }
        static var noTitle: String { L10n.t("No Title", "Tanpa Judul") }
        static var noMoreNotifications: String { L10n.t("No more notifications", "Tidak ada notifikasi lagi") }
        static var emptyTitle: String { L10n.t("No notifications yet", "Belum ada notifikasi") }
        static var emptyMessage: String {
            L10n.t(
                "Updates on your requests and approvals will appear here.",
                "Kabar pengajuan dan persetujuan Anda akan muncul di sini."
            )
        }
        static func errorGeneric(_ message: String) -> String { L10n.t("Error: \(message)", "Kesalahan: \(message)") }
        static var today: String { L10n.t("Today", "Hari ini") }
        static var yesterday: String { L10n.t("Yesterday", "Kemarin") }
        static var markAllRead: String { L10n.t("Mark all read", "Tandai semua dibaca") }
        static var readAll: String { L10n.t("Read all", "Baca semua") }
        static var markAllReadFailed: String {
            L10n.t("Couldn't mark notifications as read. Try again.", "Gagal menandai notifikasi. Coba lagi.")
        }
        static var unread: String { L10n.t("Unread", "Belum dibaca") }
    }
}
