import Foundation

struct PerformanceTask: Decodable, Identifiable, Hashable {
    let id: Int
    let cycle: PerformanceCycle?
    let role: String
    let roleLabel: String?
    let status: String
    let statusLabel: String?
    let canEdit: Bool
    let hasKpi: Bool
    let reviewee: PerformancePerson?
    let level: PerformanceLevel?
    let progress: PerformanceProgress?
    let submittedAt: String?
    let updatedAt: String?

    var isSubmitted: Bool { status.lowercased() == "submitted" }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        cycle = container.flexDecode(PerformanceCycle.self, "cycle")
        let role = container.flexString("role")?.lowercased() ?? ""
        self.role = role
        roleLabel = container.flexString("role_label")
        status = container.flexString("status")?.lowercased() ?? "pending"
        statusLabel = container.flexString("status_label")
        canEdit = container.flexBool("can_edit") ?? false
        hasKpi = container.flexBool("has_kpi") ?? (role == "self" || role == "superior")
        reviewee = container.flexDecode(PerformancePerson.self, "reviewee")
        level = container.flexDecode(PerformanceLevel.self, "level")
        progress = container.flexDecode(PerformanceProgress.self, "progress")
        submittedAt = container.flexString("submitted_at")
        updatedAt = container.flexString("updated_at")
    }

    init(
        id: Int,
        cycle: PerformanceCycle? = nil,
        role: String = "self",
        roleLabel: String? = nil,
        status: String = "pending",
        statusLabel: String? = nil,
        canEdit: Bool = false,
        hasKpi: Bool = false,
        reviewee: PerformancePerson? = nil,
        level: PerformanceLevel? = nil,
        progress: PerformanceProgress? = nil,
        submittedAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.cycle = cycle
        self.role = role
        self.roleLabel = roleLabel
        self.status = status
        self.statusLabel = statusLabel
        self.canEdit = canEdit
        self.hasKpi = hasKpi
        self.reviewee = reviewee
        self.level = level
        self.progress = progress
        self.submittedAt = submittedAt
        self.updatedAt = updatedAt
    }

    static let placeholder = PerformanceTask(
        id: 0,
        cycle: PerformanceCycle(id: 0, name: "Performance Review 2026", reviewEnd: "2026-11-30", status: "open"),
        roleLabel: "Self Review",
        statusLabel: "Not started",
        reviewee: PerformancePerson(id: 0, name: "Employee Name", department: "Department", designation: "Designation"),
        level: PerformanceLevel(code: "L1", name: "Line"),
        progress: PerformanceProgress(answered: 0, total: 28)
    )
}
