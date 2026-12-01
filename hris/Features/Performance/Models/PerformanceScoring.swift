import Foundation

extension String {
    var nonBlank: String? {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : self
    }
}

struct PerformanceThresholds: Decodable, Hashable {
    let exceptional: Double
    let exceeds: Double
    let meets: Double
    let improvement: Double

    init?(exceptional: Double?, exceeds: Double?, meets: Double?, improvement: Double?) {
        guard let exceptional, let exceeds, let meets, let improvement else { return nil }
        self.exceptional = exceptional
        self.exceeds = exceeds
        self.meets = meets
        self.improvement = improvement
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        guard let value = PerformanceThresholds(
            exceptional: container.flexDouble("exceptional"),
            exceeds: container.flexDouble("exceeds"),
            meets: container.flexDouble("meets"),
            improvement: container.flexDouble("improvement")
        ) else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Incomplete thresholds")
            )
        }
        self = value
    }

    func classification(for score: Double) -> Int {
        if score > exceptional { return 1 }
        if score >= exceeds { return 2 }
        if score >= meets { return 3 }
        if score >= improvement { return 4 }
        return 5
    }
}

struct PerformanceScoring: Decodable, Hashable {
    static let behaviorKeys = ["self", "superior", "peer"]
    static let kpiKeys = ["self", "superior"]

    let behaviorWeights: [String: Double]
    let kpiWeights: [String: Double]
    let finalWeights: [String: Double]
    let multiplier: Double
    let maxScore: Double
    let thresholds: PerformanceThresholds?
    let missingRaterPolicy: String
    let minAnonymousPeers: Int
    let effectiveBehavior: [String: Double]?
    let effectiveKpi: [String: Double]?

    var isRenormalize: Bool { missingRaterPolicy == "renormalize" }

    var isRebalanced: Bool {
        Self.differs(effectiveBehavior, behaviorWeights, keys: Self.behaviorKeys)
            || Self.differs(effectiveKpi, kpiWeights, keys: Self.kpiKeys)
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        behaviorWeights = Self.weights(container, "behavior_weights") ?? [:]
        kpiWeights = Self.weights(container, "kpi_weights") ?? [:]
        finalWeights = Self.weights(container, "final_weights") ?? [:]
        let multiplier = container.flexDouble("multiplier") ?? 2
        self.multiplier = multiplier
        maxScore = container.flexDouble("max_score") ?? 4 * multiplier
        thresholds = container.flexDecode(PerformanceThresholds.self, "thresholds")
        missingRaterPolicy = container.flexString("missing_rater_policy")?.lowercased() ?? "zero"
        minAnonymousPeers = container.flexInt("min_anonymous_peers") ?? 3
        let effective = try? container.nestedContainer(keyedBy: AnyCodingKey.self, forKey: AnyCodingKey("effective_weights"))
        effectiveBehavior = effective.flatMap { Self.weights($0, "behavior") }
        effectiveKpi = effective.flatMap { Self.weights($0, "kpi") }
    }

    func behaviorWeight(_ key: String) -> Double {
        behaviorWeights[key] ?? 0
    }

    func kpiWeight(_ key: String) -> Double {
        kpiWeights[key] ?? 0
    }

    func finalWeight(_ key: String) -> Double {
        finalWeights[key] ?? 0
    }

    private static func weights(_ container: KeyedDecodingContainer<AnyCodingKey>, _ key: String) -> [String: Double]? {
        guard let nested = try? container.nestedContainer(keyedBy: AnyCodingKey.self, forKey: AnyCodingKey(key)) else {
            return nil
        }
        var result: [String: Double] = [:]
        for codingKey in nested.allKeys {
            if let value = nested.flexDouble(codingKey.stringValue) {
                result[codingKey.stringValue] = value
            }
        }
        return result
    }

    private static func differs(_ effective: [String: Double]?, _ configured: [String: Double], keys: [String]) -> Bool {
        guard let effective else { return false }
        let total = keys.reduce(0) { $0 + (configured[$1] ?? 0) }
        guard total > 0 else { return false }
        return keys.contains { key in
            abs((effective[key] ?? 0) - (configured[key] ?? 0) / total * 100) > 0.01
        }
    }
}
