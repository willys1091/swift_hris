import Foundation

struct PerformancePerson: Decodable, Hashable {
    let id: Int
    let name: String
    let employeeId: String?
    let department: String?
    let designation: String?
    let photo: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        name = container.flexString("name") ?? ""
        employeeId = container.flexString("employee_id")
        department = container.flexString("department")
        designation = container.flexString("designation")
        photo = container.flexString("photo")
    }

    init(
        id: Int,
        name: String,
        employeeId: String? = nil,
        department: String? = nil,
        designation: String? = nil,
        photo: String? = nil
    ) {
        self.id = id
        self.name = name
        self.employeeId = employeeId
        self.department = department
        self.designation = designation
        self.photo = photo
    }
}

struct PerformanceLevel: Decodable, Hashable {
    let code: String
    let name: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        name = container.flexString("name") ?? ""
    }

    init(code: String, name: String) {
        self.code = code
        self.name = name
    }
}

struct PerformanceProgress: Decodable, Hashable {
    let answered: Int
    let total: Int

    var fraction: Double {
        total > 0 ? min(Double(answered) / Double(total), 1) : 0
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        answered = container.flexInt("answered") ?? 0
        total = container.flexInt("total") ?? 0
    }

    init(answered: Int, total: Int) {
        self.answered = answered
        self.total = total
    }
}
