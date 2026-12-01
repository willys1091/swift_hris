import Foundation

struct PerformanceScaleOption: Decodable, Identifiable, Hashable {
    let value: Int
    let label: String

    var id: Int { value }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        value = container.flexInt("value") ?? 0
        label = container.flexString("label") ?? ""
    }

    init(value: Int, label: String) {
        self.value = value
        self.label = label
    }

    static let defaults: [PerformanceScaleOption] = [
        PerformanceScaleOption(value: 1, label: "Not Yet Good"),
        PerformanceScaleOption(value: 2, label: "Fair"),
        PerformanceScaleOption(value: 3, label: "Good"),
        PerformanceScaleOption(value: 4, label: "Very Good")
    ]
}

struct PerformanceIndicator: Decodable, Identifiable, Hashable {
    let code: String
    let text: String

    var id: String { code }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        text = container.flexString("text") ?? ""
    }
}

struct PerformanceCompetency: Decodable, Identifiable, Hashable {
    let code: String
    let name: String
    let description: String?
    let indicators: [PerformanceIndicator]

    var id: String { code }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        name = container.flexString("name") ?? ""
        description = container.flexString("description")?.nonBlank
        indicators = container.flexDecode([PerformanceIndicator].self, "indicators") ?? []
    }
}

struct PerformanceBehaviorSection: Decodable, Hashable {
    let competencies: [PerformanceCompetency]
    let comment: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        competencies = container.flexDecode([PerformanceCompetency].self, "competencies") ?? []
        comment = container.flexString("comment")
    }

    init(competencies: [PerformanceCompetency] = [], comment: String? = nil) {
        self.competencies = competencies
        self.comment = comment
    }
}

struct PerformanceKpiItem: Decodable, Identifiable, Hashable {
    let code: String
    let name: String
    let nameEn: String?
    let description: String?

    var id: String { code }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexString("code") ?? ""
        name = container.flexString("name") ?? ""
        nameEn = container.flexString("name_en")
        description = container.flexString("description")
    }
}

struct PerformanceKpiSection: Decodable, Hashable {
    let items: [PerformanceKpiItem]
    let comment: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        items = container.flexDecode([PerformanceKpiItem].self, "items") ?? []
        comment = container.flexString("comment")
    }
}

struct PerformanceTaskDetail: Decodable, Identifiable, Hashable {
    let task: PerformanceTask
    let scale: [PerformanceScaleOption]
    let behavior: PerformanceBehaviorSection
    let kpi: PerformanceKpiSection?
    let scores: [String: Int]

    var id: Int { task.id }

    var scaleOptions: [PerformanceScaleOption] {
        scale.isEmpty ? PerformanceScaleOption.defaults : scale.sorted { $0.value < $1.value }
    }

    var showsKpi: Bool {
        task.hasKpi && !(kpi?.items.isEmpty ?? true)
    }

    var behaviorCodes: [String] {
        behavior.competencies.flatMap { $0.indicators.map(\.code) }
    }

    var kpiCodes: [String] {
        showsKpi ? (kpi?.items.map(\.code) ?? []) : []
    }

    var requiredCodes: [String] {
        behaviorCodes + kpiCodes
    }

    var itemNumbers: [String: Int] {
        Dictionary(requiredCodes.enumerated().map { ($1, $0 + 1) }, uniquingKeysWith: { first, _ in first })
    }

    func missingCodes(in scores: [String: Int]) -> [String] {
        requiredCodes.filter { scores[$0] == nil }
    }

    func nextMissing(after code: String?, in scores: [String: Int]) -> String? {
        let missing = Set(missingCodes(in: scores))
        guard !missing.isEmpty else { return nil }
        let codes = requiredCodes
        let start = code.flatMap { codes.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        let ordered = codes[min(start, codes.count)...] + codes[..<min(start, codes.count)]
        return ordered.first { missing.contains($0) }
    }

    init(from decoder: any Decoder) throws {
        task = try PerformanceTask(from: decoder)
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        scale = container.flexDecode([PerformanceScaleOption].self, "scale") ?? []
        behavior = container.flexDecode(PerformanceBehaviorSection.self, "behavior") ?? PerformanceBehaviorSection()
        kpi = container.flexDecode(PerformanceKpiSection.self, "kpi")
        scores = Self.decodeScores(container, "scores")
    }

    private static func decodeScores(_ container: KeyedDecodingContainer<AnyCodingKey>, _ key: String) -> [String: Int] {
        guard let nested = try? container.nestedContainer(keyedBy: AnyCodingKey.self, forKey: AnyCodingKey(key)) else {
            return [:]
        }
        var result: [String: Int] = [:]
        for codingKey in nested.allKeys {
            if let value = nested.flexInt(codingKey.stringValue) {
                result[codingKey.stringValue] = value
            }
        }
        return result
    }
}

struct PerformanceSaveRequest: Encodable {
    let action: String
    let scores: [String: Int]
    let behaviorComment: String
    let kpiComment: String?

    enum CodingKeys: String, CodingKey {
        case action
        case scores
        case behaviorComment = "behavior_comment"
        case kpiComment = "kpi_comment"
    }
}
