import Foundation
import Observation

@MainActor
@Observable
final class FaqViewModel {
    private let api: ApiService
    private let storage: StorageService

    var faqs: [FaqItem] = []
    var isLoading = false
    var hasFetched = false
    var errorMessage: String?
    var loadingDetails: Set<Int> = []

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func isDetailLoading(_ id: Int) -> Bool {
        loadingDetails.contains(id)
    }

    func fetchFaqs(force: Bool = false) async {
        if isLoading { return }
        if hasFetched && !force { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data = try await api.get("/faq")
            let response = try api.decode(FaqListResponse.self, from: data)
            faqs = response.data
            hasFetched = true
        } catch {
            errorMessage = L10n.Faq.loadFailed
        }
    }

    func fetchFaqDetail(_ id: Int) async {
        loadingDetails.insert(id)
        defer { loadingDetails.remove(id) }

        do {
            let data = try await api.get("/faq/\(id)")
            let response = try api.decode(FaqDetailResponse.self, from: data)
            guard let detail = response.data else { return }
            guard let index = faqs.firstIndex(where: { $0.id == id }) else { return }
            faqs[index] = faqs[index].copyWith(answer: detail.answer)
        } catch {
            return
        }
    }
}
