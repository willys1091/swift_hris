import Foundation

/// Rentang hari libur cabang dari meta `/leave-type` (inklusif, format "YYYY-MM-DD").
struct HolidayRange: Decodable, Hashable {
    let startDate: String
    let endDate: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        startDate = container.flexString("start_date") ?? ""
        endDate = container.flexString("end_date") ?? ""
    }
}
