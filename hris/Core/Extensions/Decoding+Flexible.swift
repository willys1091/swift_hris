import Foundation

struct AnyCodingKey: CodingKey {
    let stringValue: String
    let intValue: Int?

    init(_ string: String) {
        stringValue = string
        intValue = nil
    }

    init?(stringValue: String) {
        self.stringValue = stringValue
        intValue = nil
    }

    init?(intValue: Int) {
        stringValue = String(intValue)
        self.intValue = intValue
    }
}

extension KeyedDecodingContainer where K == AnyCodingKey {
    func flexInt(_ key: String) -> Int? {
        let codingKey = AnyCodingKey(key)
        if let value = try? decode(Int.self, forKey: codingKey) { return value }
        if let value = try? decode(Double.self, forKey: codingKey) { return Int(value) }
        if let value = try? decode(String.self, forKey: codingKey) { return Int(value) }
        return nil
    }

    func flexString(_ key: String) -> String? {
        let codingKey = AnyCodingKey(key)
        if let value = try? decode(String.self, forKey: codingKey) { return value }
        if let value = try? decode(Int.self, forKey: codingKey) { return String(value) }
        if let value = try? decode(Double.self, forKey: codingKey) { return String(value) }
        if let value = try? decode(Bool.self, forKey: codingKey) { return String(value) }
        return nil
    }

    func flexDouble(_ key: String) -> Double? {
        let codingKey = AnyCodingKey(key)
        if let value = try? decode(Double.self, forKey: codingKey) { return value }
        if let value = try? decode(Int.self, forKey: codingKey) { return Double(value) }
        if let value = try? decode(String.self, forKey: codingKey) { return Double(value) }
        return nil
    }

    func flexBool(_ key: String) -> Bool? {
        let codingKey = AnyCodingKey(key)
        if let value = try? decode(Bool.self, forKey: codingKey) { return value }
        if let value = try? decode(Int.self, forKey: codingKey) { return value != 0 }
        if let value = try? decode(String.self, forKey: codingKey) {
            if value.lowercased() == "true" { return true }
            if value.lowercased() == "false" { return false }
            return Int(value) != 0
        }
        return nil
    }

    func flexDecode<T: Decodable>(_ type: T.Type, _ key: String) -> T? {
        (try? decodeIfPresent(type, forKey: AnyCodingKey(key))) ?? nil
    }
}
