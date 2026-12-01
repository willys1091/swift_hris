import Foundation
import Observation

@MainActor
@Observable
final class ModuleAccessViewModel {
    private let api: ApiService
    private let storage: StorageService

    private var modules: [String]?
    private(set) var packageStatus: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
        modules = storage.getModules()
    }

    func has(_ module: String) -> Bool {
        guard let modules else { return true }
        return modules.contains(module)
    }

    func refresh() async {
        do {
            let data = try await api.get("/me")
            let response = try api.decode(ModuleAccessResponse.self, from: data)
            guard let access = response.access else { return }
            modules = access.modules
            packageStatus = access.packageStatus
            storage.saveModules(access.modules)
        } catch {
            return
        }
    }

    func clear() {
        modules = nil
        packageStatus = nil
        storage.clearModules()
    }
}
