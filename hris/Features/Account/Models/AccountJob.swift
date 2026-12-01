import Foundation

struct AccountJob: Decodable {
    let departmentName: String?
    let designationName: String?
    let joinDate: String?
    let reportingToName: String?
    let branchName: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        departmentName = container.flexString("department_name")
        designationName = container.flexString("designation_name")
        joinDate = container.flexString("join_date")
        reportingToName = container.flexString("reporting_to_name")
        branchName = container.flexString("branch_name")
    }
}
