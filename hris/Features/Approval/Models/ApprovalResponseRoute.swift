import Foundation

struct ApprovalResponseRoute: Hashable {
    let actId: Int
    let modul: String
    let actionType: String
    let title: String
    let requester: String?
}
