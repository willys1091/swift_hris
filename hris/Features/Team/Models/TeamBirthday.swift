import Foundation

struct TeamBirthday: Decodable, Hashable {
    let month: Int
    let day: Int

    init(month: Int, day: Int) {
        self.month = month
        self.day = day
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        guard let month = container.flexInt("month"), (1...12).contains(month),
              let day = container.flexInt("day"), (1...31).contains(day) else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Invalid birthday")
            )
        }
        self.month = month
        self.day = day
    }
}
