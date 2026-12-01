import Foundation

struct PerformanceResult: Decodable, Identifiable, Hashable {
    let id: Int
    let cycle: PerformanceCycle?
    let level: PerformanceLevel?
    let behaviorScore: Double?
    let kpiScore: Double?
    let finalScore: Double?
    let classification: Int?
    let classificationLabel: String?
    let classificationColor: String?
    let publishedAt: String?
    let acknowledgedAt: String?
    let peerHidden: Bool

    var isAcknowledged: Bool {
        !(acknowledgedAt ?? "").isEmpty
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        cycle = container.flexDecode(PerformanceCycle.self, "cycle")
        level = container.flexDecode(PerformanceLevel.self, "level")
        behaviorScore = container.flexDouble("behavior_score")
        kpiScore = container.flexDouble("kpi_score")
        finalScore = container.flexDouble("final_score")
        classification = container.flexInt("classification")
        classificationLabel = container.flexString("classification_label")
        classificationColor = container.flexString("classification_color")
        publishedAt = container.flexString("published_at")
        acknowledgedAt = container.flexString("acknowledged_at")
        peerHidden = container.flexBool("peer_hidden") ?? false
    }

    init(
        id: Int,
        cycle: PerformanceCycle? = nil,
        level: PerformanceLevel? = nil,
        behaviorScore: Double? = nil,
        kpiScore: Double? = nil,
        finalScore: Double? = nil,
        classification: Int? = nil,
        classificationLabel: String? = nil,
        classificationColor: String? = nil,
        publishedAt: String? = nil,
        acknowledgedAt: String? = nil,
        peerHidden: Bool = false
    ) {
        self.id = id
        self.cycle = cycle
        self.level = level
        self.behaviorScore = behaviorScore
        self.kpiScore = kpiScore
        self.finalScore = finalScore
        self.classification = classification
        self.classificationLabel = classificationLabel
        self.classificationColor = classificationColor
        self.publishedAt = publishedAt
        self.acknowledgedAt = acknowledgedAt
        self.peerHidden = peerHidden
    }

    static let placeholder = PerformanceResult(
        id: 0,
        cycle: PerformanceCycle(id: 0, name: "Performance Review 2026", periodStart: "2026-01-01", periodEnd: "2026-10-31"),
        level: PerformanceLevel(code: "L1", name: "Line"),
        behaviorScore: 3.5,
        kpiScore: 3.5,
        finalScore: 7.0,
        classification: 2,
        classificationLabel: "Exceeds Expectation"
    )
}

struct PerformanceResultEmployee: Decodable, Hashable {
    let name: String
    let employeeId: String?
    let department: String?
    let designation: String?
    let joinDate: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        name = container.flexString("name") ?? ""
        employeeId = container.flexString("employee_id")
        department = container.flexString("department")
        designation = container.flexString("designation")
        joinDate = container.flexString("join_date")
    }
}

struct PerformanceResultSummary: Decodable, Hashable {
    let behaviorSelf: Double?
    let behaviorSuperior: Double?
    let behaviorPeer: Double?
    let peerCount: Int
    let kpiSelf: Double?
    let kpiSuperior: Double?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        behaviorSelf = container.flexDouble("behavior_self")
        behaviorSuperior = container.flexDouble("behavior_superior")
        behaviorPeer = container.flexDouble("behavior_peer")
        peerCount = container.flexInt("peer_count") ?? 0
        kpiSelf = container.flexDouble("kpi_self")
        kpiSuperior = container.flexDouble("kpi_superior")
    }
}

struct PerformanceCompetencyScore: Decodable, Identifiable, Hashable {
    let code: String
    let name: String
    let description: String?
    let weight: Double?
    let selfScore: Double?
    let superiorScore: Double?
    let peerScore: Double?

    var id: String { code }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        name = container.flexString("name") ?? ""
        description = container.flexString("description")?.nonBlank
        weight = container.flexDouble("weight")
        selfScore = container.flexDouble("self")
        superiorScore = container.flexDouble("superior")
        peerScore = container.flexDouble("peer")
    }
}

struct PerformanceKpiScore: Decodable, Identifiable, Hashable {
    let code: String
    let name: String
    let nameEn: String?
    let selfScore: Double?
    let superiorScore: Double?

    var id: String { code }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        name = container.flexString("name") ?? ""
        nameEn = container.flexString("name_en")
        selfScore = container.flexDouble("self")
        superiorScore = container.flexDouble("superior")
    }
}

struct PerformanceResultComments: Decodable, Hashable {
    let selfBehavior: String?
    let selfKpi: String?
    let superiorBehavior: String?
    let superiorKpi: String?
    let peers: [String]

    var isEmpty: Bool {
        [selfBehavior, selfKpi, superiorBehavior, superiorKpi].allSatisfy { ($0 ?? "").isEmpty } && peers.isEmpty
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        selfBehavior = container.flexString("self_behavior")
        selfKpi = container.flexString("self_kpi")
        superiorBehavior = container.flexString("superior_behavior")
        superiorKpi = container.flexString("superior_kpi")
        peers = (container.flexDecode([String?].self, "peers") ?? [])
            .compactMap { $0 }
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    init() {
        selfBehavior = nil
        selfKpi = nil
        superiorBehavior = nil
        superiorKpi = nil
        peers = []
    }
}

struct PerformanceResultDetail: Decodable, Identifiable, Hashable {
    let result: PerformanceResult
    let employee: PerformanceResultEmployee?
    let superiorName: String?
    let summary: PerformanceResultSummary?
    let competencies: [PerformanceCompetencyScore]
    let kpis: [PerformanceKpiScore]
    let comments: PerformanceResultComments
    let developmentPlan: String?
    let meetingDate: String?
    let canAcknowledge: Bool
    let acknowledgeNote: String?
    let scoring: PerformanceScoring?
    let flags: [String]

    var id: Int { result.id }

    var selfMissing: Bool { flags.contains("self_missing") }
    var superiorMissing: Bool { flags.contains("superior_missing") }

    init(from decoder: any Decoder) throws {
        result = try PerformanceResult(from: decoder)
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        employee = container.flexDecode(PerformanceResultEmployee.self, "employee")
        let superior = try? container.nestedContainer(keyedBy: AnyCodingKey.self, forKey: AnyCodingKey("superior"))
        superiorName = superior?.flexString("name")
        summary = container.flexDecode(PerformanceResultSummary.self, "summary")
        competencies = container.flexDecode([PerformanceCompetencyScore].self, "competencies") ?? []
        kpis = container.flexDecode([PerformanceKpiScore].self, "kpis") ?? []
        comments = container.flexDecode(PerformanceResultComments.self, "comments") ?? PerformanceResultComments()
        developmentPlan = container.flexString("development_plan")
        meetingDate = container.flexString("meeting_date")
        canAcknowledge = container.flexBool("can_acknowledge") ?? false
        acknowledgeNote = container.flexString("acknowledge_note")
        scoring = container.flexDecode(PerformanceScoring.self, "scoring")
        flags = (container.flexDecode([String?].self, "flags") ?? []).compactMap { $0 }
    }
}
