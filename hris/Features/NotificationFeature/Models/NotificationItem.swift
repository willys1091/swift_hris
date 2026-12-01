import Foundation

struct NotificationItem: Decodable, Identifiable {
    let id: Int?
    let title: String?
    let message: String?
    let type: String?
    let referenceId: Int?
    var isRead: Bool?
    let createdAt: String?
    let updatedAt: String?

    init(
        id: Int? = nil,
        title: String? = nil,
        message: String? = nil,
        type: String? = nil,
        referenceId: Int? = nil,
        isRead: Bool? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.type = type
        self.referenceId = referenceId
        self.isRead = isRead
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        title = container.flexString("title")
        message = container.flexString("message")
        type = container.flexString("type")
        referenceId = container.flexInt("reference_id")
        isRead = container.flexBool("is_read")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
    }

    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "dd MMM, yyyy - HH:mm"
        return formatter
    }()

    var createdDate: Foundation.Date? {
        DateFormatters.parse(createdAt)
    }

    var timeText: String {
        guard let date = createdDate else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    var formattedDateTime: String {
        guard let createdAt, !createdAt.isEmpty else { return "" }
        guard let date = DateFormatters.parse(createdAt) else { return createdAt }
        Self.displayFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return Self.displayFormatter.string(from: date)
    }
}
