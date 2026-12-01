import Foundation

struct FaqItem: Decodable, Identifiable, Hashable {
    let id: Int?
    let question: String?
    let answer: String?
    let sortOrder: Int?

    init(
        id: Int? = nil,
        question: String? = nil,
        answer: String? = nil,
        sortOrder: Int? = nil
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.sortOrder = sortOrder
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        question = container.flexString("question")
        answer = container.flexString("answer")
        sortOrder = container.flexInt("sort_order")
    }

    func copyWith(answer: String?) -> FaqItem {
        FaqItem(
            id: id,
            question: question,
            answer: answer ?? self.answer,
            sortOrder: sortOrder
        )
    }
}
