import Foundation
import Network
import Observation

@MainActor
@Observable
final class ConnectivityMonitor {
    private let monitor = NWPathMonitor()
    private var isOffline = false
    private var hasInitialStatus = false
    private var canNotify = false
    private var isStarted = false

    var onStatusChange: ((Bool) -> Void)?

    func start() {
        guard !isStarted else { return }
        isStarted = true
        monitor.pathUpdateHandler = { [weak self] path in
            let offline = path.status != .satisfied
            Task { @MainActor [weak self] in
                self?.handleUpdate(offline: offline)
            }
        }
        monitor.start(queue: .main)
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(4))
            self?.canNotify = true
        }
    }

    func stop() {
        monitor.cancel()
    }

    private func handleUpdate(offline: Bool) {
        guard hasInitialStatus else {
            hasInitialStatus = true
            isOffline = offline
            return
        }
        guard offline != isOffline else { return }
        isOffline = offline
        guard canNotify else { return }
        onStatusChange?(offline)
    }
}
