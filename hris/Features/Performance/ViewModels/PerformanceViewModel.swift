import Foundation
import Observation

enum PerformanceTaskFilter: String, CaseIterable, Identifiable {
    case todo
    case done

    var id: String { rawValue }

    func includes(_ task: PerformanceTask) -> Bool {
        switch self {
        case .todo: !task.isSubmitted
        case .done: task.isSubmitted
        }
    }
}

enum PerformanceAutosaveOutcome {
    case saved(PerformanceTaskDetail?)
    case rejected(String)
    case failed
}

@MainActor
@Observable
final class PerformanceViewModel {
    private let api: ApiService
    private let storage: StorageService

    var tasks: [PerformanceTask] = []
    var taskFilter = PerformanceTaskFilter.todo
    var pendingCount = 0
    var results: [PerformanceResult] = []

    var isLoadingTasks = false
    var isLoadingResults = false
    var isSaving = false
    var tasksError: String?
    var resultsError: String?
    var errorMessage: String?

    var isLoading: Bool {
        isLoadingTasks || isLoadingResults || isSaving
    }

    var visibleTasks: [PerformanceTask] {
        tasks.filter { taskFilter.includes($0) }
    }

    private var tasksRequest = 0
    private var resultsRequest = 0
    @ObservationIgnored private var sessionKey: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    private func syncSession() {
        let key = Self.sessionKey(storage)
        guard key != sessionKey else { return }
        sessionKey = key
        tasksRequest += 1
        resultsRequest += 1
        tasks = []
        results = []
        pendingCount = 0
        tasksError = nil
        resultsError = nil
        isLoadingTasks = false
        isLoadingResults = false
    }

    private static func sessionKey(_ storage: StorageService) -> String? {
        guard let token = storage.getToken(), !token.isEmpty else { return nil }
        if let id = storage.getUserData()?["id"] {
            return "\(id)"
        }
        return token
    }

    func prepareForAppear() {
        syncSession()
        taskFilter = .todo
        tasks = []
        results = []
        pendingCount = 0
        tasksError = nil
        resultsError = nil
    }

    func setTaskFilter(_ filter: PerformanceTaskFilter) {
        taskFilter = filter
    }

    func fetchTasks() async {
        syncSession()
        tasksRequest += 1
        let request = tasksRequest
        isLoadingTasks = true
        tasksError = nil
        defer {
            if request == tasksRequest { isLoadingTasks = false }
        }

        do {
            let data = try await api.get("/performance/tasks")
            let parsed = try api.decode(PerformanceEnvelope<[PerformanceTask]>.self, from: data)
            guard request == tasksRequest else { return }
            tasks = parsed.payload ?? []
            if let count = parsed.pendingCount {
                pendingCount = count
            }
        } catch {
            guard request == tasksRequest else { return }
            tasksError = message(for: error)
        }
    }

    func fetchPendingCount() async {
        syncSession()
        let session = sessionKey
        do {
            let data = try await api.get("/performance/tasks/count")
            let parsed = try api.decode(PerformanceEnvelope<PerformanceCount>.self, from: data)
            guard session == sessionKey else { return }
            if let count = parsed.payload?.count {
                pendingCount = count
            }
        } catch {
            errorMessage = message(for: error)
        }
    }

    @discardableResult
    func refreshPendingCount() async -> Bool {
        syncSession()
        let session = sessionKey
        guard
            let data = try? await api.get("/performance/tasks/count"),
            let count = (try? api.decode(PerformanceEnvelope<PerformanceCount>.self, from: data))?.payload?.count,
            session == sessionKey
        else { return false }
        pendingCount = count
        return true
    }

    func fetchTask(id: Int) async -> PerformanceTaskDetail? {
        errorMessage = nil
        do {
            let data = try await api.get("/performance/tasks/\(id)")
            let parsed = try api.decode(PerformanceEnvelope<PerformanceTaskDetail>.self, from: data)
            guard let detail = parsed.payload else {
                errorMessage = L10n.Performance.loadFailed
                return nil
            }
            return detail
        } catch {
            errorMessage = message(for: error)
            return nil
        }
    }

    func saveTask(
        id: Int,
        submit: Bool,
        scores: [String: Int],
        behaviorComment: String,
        kpiComment: String?
    ) async -> (success: Bool, detail: PerformanceTaskDetail?) {
        guard !isSaving else { return (false, nil) }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let body = PerformanceSaveRequest(
            action: submit ? "submit" : "draft",
            scores: scores,
            behaviorComment: behaviorComment,
            kpiComment: kpiComment
        )

        do {
            let data = try await api.post("/performance/tasks/\(id)", body: body)
            let parsed = try? api.decode(PerformanceEnvelope<PerformanceTaskDetail>.self, from: data)
            if let task = parsed?.payload?.task {
                replaceTask(task)
            }
            Task { await self.fetchTasks() }
            return (true, parsed?.payload)
        } catch {
            errorMessage = message(for: error)
            return (false, nil)
        }
    }

    func autosaveTask(
        id: Int,
        scores: [String: Int],
        behaviorComment: String,
        kpiComment: String?
    ) async -> PerformanceAutosaveOutcome {
        let body = PerformanceSaveRequest(
            action: "draft",
            scores: scores,
            behaviorComment: behaviorComment,
            kpiComment: kpiComment
        )

        do {
            let data = try await api.post("/performance/tasks/\(id)", body: body)
            let detail = (try? api.decode(PerformanceEnvelope<PerformanceTaskDetail>.self, from: data))?.payload
            if let task = detail?.task {
                replaceTask(task)
            }
            return .saved(detail)
        } catch let error as ApiError {
            if case .server(let text) = error {
                return .rejected(text)
            }
            if case .forbidden = error {
                return .rejected(message(for: error))
            }
            return .failed
        } catch {
            return .failed
        }
    }

    private func replaceTask(_ task: PerformanceTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
    }

    func fetchResults() async {
        syncSession()
        resultsRequest += 1
        let request = resultsRequest
        isLoadingResults = true
        resultsError = nil
        defer {
            if request == resultsRequest { isLoadingResults = false }
        }

        do {
            let data = try await api.get("/performance/results")
            let parsed = try api.decode(PerformanceEnvelope<[PerformanceResult]>.self, from: data)
            guard request == resultsRequest else { return }
            results = parsed.payload ?? []
        } catch {
            guard request == resultsRequest else { return }
            resultsError = message(for: error)
        }
    }

    func fetchResult(id: Int) async -> PerformanceResultDetail? {
        errorMessage = nil
        do {
            let data = try await api.get("/performance/results/\(id)")
            let parsed = try api.decode(PerformanceEnvelope<PerformanceResultDetail>.self, from: data)
            guard let detail = parsed.payload else {
                errorMessage = L10n.Performance.loadFailed
                return nil
            }
            return detail
        } catch {
            errorMessage = message(for: error)
            return nil
        }
    }

    func acknowledge(id: Int, note: String) async -> (success: Bool, detail: PerformanceResultDetail?) {
        guard !isSaving else { return (false, nil) }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            let data = try await api.post("/performance/results/\(id)/acknowledge", body: ["note": note])
            let parsed = try? api.decode(PerformanceEnvelope<PerformanceResultDetail>.self, from: data)
            Task { await self.fetchResults() }
            return (true, parsed?.payload)
        } catch {
            errorMessage = message(for: error)
            return (false, nil)
        }
    }

    private func message(for error: Error) -> String {
        guard let apiError = error as? ApiError else {
            return L10n.Performance.unexpectedError(error.localizedDescription)
        }
        return apiError.errorDescription ?? L10n.Performance.loadFailed
    }
}
