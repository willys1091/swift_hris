import Foundation

struct ModuleAccess: Decodable {
    let modules: [String]
    let packageStatus: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        modules = container.flexDecode([String].self, "modules") ?? []
        packageStatus = container.flexString("package_status")
    }
}

private struct ModuleAccessData: Decodable {
    let access: ModuleAccess?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        access = container.flexDecode(ModuleAccess.self, "access")
    }
}

struct ModuleAccessResponse: Decodable {
    let access: ModuleAccess?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        access = container.flexDecode(ModuleAccessData.self, "data")?.access
    }
}
