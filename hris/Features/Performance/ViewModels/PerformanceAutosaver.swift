import Foundation
import Observation

struct PerformanceFormDraft: Equatable {
    var scores: [String: Int]
    var behaviorComment: String
    var kpiComment: String

    init(scores: [String: Int] = [:], behaviorComment: String = "", kpiComment: String = "") {
        self.scores = scores
        self.behaviorComment = behaviorComment
        self.kpiComment = kpiComment
    }

    init(detail: PerformanceTaskDetail) {
        self.init(
            scores: detail.scores,
            behaviorComment: detail.behavior.comment ?? "",
            kpiComment: detail.kpi?.comment ?? ""
        )
    }
}

enum PerformanceAutosaveState: Equatable {
    case idle
    case saving
    case saved(Date)
    case failed
}

@MainActor
@Observable
final class PerformanceAutosaver {
    private(set) var state = PerformanceAutosaveState.idle
    private(set) var saved: PerformanceFormDraft?
    private(set) var isEnabled = true

    @ObservationIgnored var perform: ((PerformanceFormDraft) async -> Bool)?
    @ObservationIgnored private let delay: Duration
    @ObservationIgnored private var pending: Task<Void, Never>?
    @ObservationIgnored private var running: Task<Void, Never>?
    @ObservationIgnored private var queued: PerformanceFormDraft?

    init(delay: Duration = .seconds(5)) {
        self.delay = delay
    }

    var isSaving: Bool { running != nil }

    func isDirty(_ draft: PerformanceFormDraft) -> Bool {
        guard let saved else { return false }
        return draft != saved
    }

    func reset(to draft: PerformanceFormDraft) {
        cancel()
        saved = draft
        state = .idle
    }

    func markSaved(_ draft: PerformanceFormDraft) {
        saved = draft
        state = .saved(Date())
    }

    func schedule(_ draft: PerformanceFormDraft) {
        pending?.cancel()
        pending = nil
        guard isEnabled, saved != nil, draft != saved else { return }
        let delay = delay
        pending = Task { [weak self] in
            do {
                try await Task.sleep(for: delay)
            } catch {
                return
            }
            await self?.save(draft)
        }
    }

    func flush(_ draft: PerformanceFormDraft) async {
        pending?.cancel()
        pending = nil
        await save(draft)
    }

    func cancel() {
        pending?.cancel()
        pending = nil
        queued = nil
    }

    func suspend() async {
        isEnabled = false
        cancel()
        if let running {
            await running.value
        }
    }

    func resume() {
        isEnabled = true
    }

    private func save(_ draft: PerformanceFormDraft) async {
        guard isEnabled, saved != nil, draft != saved, let perform else { return }
        if running != nil {
            queued = draft
            return
        }
        state = .saving
        let task = Task { [weak self] in
            let success = await perform(draft)
            guard let self else { return }
            if success {
                saved = draft
                state = .saved(Date())
            } else {
                state = .failed
            }
        }
        running = task
        await task.value
        running = nil
        if let next = queued {
            queued = nil
            await save(next)
        }
    }
}
