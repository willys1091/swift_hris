import Foundation

struct TeamMember: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let photo: String?
    let designation: String?
    let department: String?
    let branch: String?
    let phone: String?
    let whatsapp: String?
    let email: String?
    let birthday: TeamBirthday?
    let isBirthdayToday: Bool
    let onLeave: Bool
    let leaveUntil: String?

    init(
        id: Int,
        name: String,
        photo: String? = nil,
        designation: String? = nil,
        department: String? = nil,
        branch: String? = nil,
        phone: String? = nil,
        whatsapp: String? = nil,
        email: String? = nil,
        birthday: TeamBirthday? = nil,
        isBirthdayToday: Bool = false,
        onLeave: Bool = false,
        leaveUntil: String? = nil
    ) {
        self.id = id
        self.name = name
        self.photo = photo
        self.designation = designation
        self.department = department
        self.branch = branch
        self.phone = phone
        self.whatsapp = whatsapp
        self.email = email
        self.birthday = birthday
        self.isBirthdayToday = isBirthdayToday
        self.onLeave = onLeave
        self.leaveUntil = leaveUntil
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        name = Self.text(container.flexString("name")) ?? "-"
        photo = Self.text(container.flexString("photo"))
        designation = Self.text(container.flexString("designation"))
        department = Self.text(container.flexString("department"))
        branch = Self.text(container.flexString("branch"))
        phone = Self.text(container.flexString("phone"))
        whatsapp = Self.text(container.flexString("whatsapp"))
        email = Self.text(container.flexString("email"))
        birthday = container.flexDecode(TeamBirthday.self, "birthday")
        isBirthdayToday = container.flexBool("is_birthday_today") ?? false
        onLeave = container.flexString("status")?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "leave"
        leaveUntil = Self.text(container.flexString("leave_until"))
    }

    private static func text(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }
}
