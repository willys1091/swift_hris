#if DEBUG
import Foundation

extension PerformanceViewModel {
    static func preview(
        tasks: [PerformanceTask]? = nil,
        results: [PerformanceResult]? = nil,
        pendingCount: Int = 2
    ) -> PerformanceViewModel {
        let storage = StorageService()
        let api = ApiService(storage: storage, sessionManager: SessionManager())
        let viewModel = PerformanceViewModel(api: api, storage: storage)
        viewModel.tasks = tasks ?? PerformanceSamples.tasks
        viewModel.results = results ?? PerformanceSamples.results
        viewModel.pendingCount = pendingCount
        return viewModel
    }
}
#endif
