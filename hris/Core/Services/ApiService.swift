import Foundation

struct MultipartFilePart {
    let data: Foundation.Data
    let name: String
    let filename: String
    let mimeType: String
}

final class ApiService: @unchecked Sendable {
    private let baseUrl: String
    private let storage: StorageService
    private let sessionManager: SessionManager
    private let session: URLSession

    init(storage: StorageService, sessionManager: SessionManager, baseUrl: String = AppStrings.baseUrl) {
        self.storage = storage
        self.sessionManager = sessionManager
        self.baseUrl = baseUrl
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        session = URLSession(configuration: configuration)
    }

    @discardableResult
    func get(_ path: String, query: [String: Any]? = nil) async throws -> Foundation.Data {
        try await send("GET", path, query: query, bodyData: nil, contentType: nil)
    }

    @discardableResult
    func post(_ path: String, body: [String: Any]? = nil) async throws -> Foundation.Data {
        try await send("POST", path, query: nil, bodyData: try jsonData(body), contentType: "application/json")
    }

    @discardableResult
    func post(_ path: String, body: some Encodable) async throws -> Foundation.Data {
        try await send("POST", path, query: nil, bodyData: try encode(body), contentType: "application/json")
    }

    @discardableResult
    func put(_ path: String, body: [String: Any]? = nil) async throws -> Foundation.Data {
        try await send("PUT", path, query: nil, bodyData: try jsonData(body), contentType: "application/json")
    }

    @discardableResult
    func put(_ path: String, body: some Encodable) async throws -> Foundation.Data {
        try await send("PUT", path, query: nil, bodyData: try encode(body), contentType: "application/json")
    }

    @discardableResult
    func patch(_ path: String, body: [String: Any]? = nil) async throws -> Foundation.Data {
        try await send("PATCH", path, query: nil, bodyData: try jsonData(body), contentType: "application/json")
    }

    @discardableResult
    func patch(_ path: String, body: some Encodable) async throws -> Foundation.Data {
        try await send("PATCH", path, query: nil, bodyData: try encode(body), contentType: "application/json")
    }

    @discardableResult
    func delete(_ path: String, body: [String: Any]? = nil) async throws -> Foundation.Data {
        try await send("DELETE", path, query: nil, bodyData: try jsonData(body), contentType: "application/json")
    }

    @discardableResult
    func delete(_ path: String, body: some Encodable) async throws -> Foundation.Data {
        try await send("DELETE", path, query: nil, bodyData: try encode(body), contentType: "application/json")
    }

    @discardableResult
    func postMultipart(
        _ path: String,
        fields: [String: Any] = [:],
        files: [MultipartFilePart] = []
    ) async throws -> Foundation.Data {
        let boundary = "Boundary-\(UUID().uuidString)"
        var body = Foundation.Data()
        for (name, value) in fields {
            body.append(Foundation.Data("--\(boundary)\r\n".utf8))
            body.append(Foundation.Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
            body.append(Foundation.Data("\(value)\r\n".utf8))
        }
        for file in files {
            body.append(Foundation.Data("--\(boundary)\r\n".utf8))
            body.append(Foundation.Data("Content-Disposition: form-data; name=\"\(file.name)\"; filename=\"\(file.filename)\"\r\n".utf8))
            body.append(Foundation.Data("Content-Type: \(file.mimeType)\r\n\r\n".utf8))
            body.append(file.data)
            body.append(Foundation.Data("\r\n".utf8))
        }
        body.append(Foundation.Data("--\(boundary)--\r\n".utf8))
        return try await send("POST", path, query: nil, bodyData: body, contentType: "multipart/form-data; boundary=\(boundary)")
    }

    func request<T: Decodable>(
        _ type: T.Type,
        method: String = "GET",
        path: String,
        query: [String: Any]? = nil,
        body: [String: Any]? = nil
    ) async throws -> T {
        let data = try await send(
            method.uppercased(),
            path,
            query: query,
            bodyData: try jsonData(body),
            contentType: body == nil ? nil : "application/json"
        )
        return try decode(type, from: data)
    }

    func decode<T: Decodable>(_ type: T.Type, from data: Foundation.Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            #if DEBUG
            print("✕ decode \(T.self) \(error)")
            #endif
            throw ApiError.generic
        }
    }

    private func jsonData(_ body: [String: Any]?) throws -> Foundation.Data? {
        guard let body else { return nil }
        do {
            return try JSONSerialization.data(withJSONObject: body)
        } catch {
            throw ApiError.generic
        }
    }

    private func encode(_ body: some Encodable) throws -> Foundation.Data {
        do {
            return try JSONEncoder().encode(body)
        } catch {
            throw ApiError.generic
        }
    }

    private func send(
        _ method: String,
        _ path: String,
        query: [String: Any]?,
        bodyData: Foundation.Data?,
        contentType: String?
    ) async throws -> Foundation.Data {
        guard var components = URLComponents(string: baseUrl + path) else {
            throw ApiError.generic
        }
        if let query, !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
        }
        guard let url = components.url else {
            throw ApiError.generic
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method
        urlRequest.timeoutInterval = 30
        urlRequest.setValue(contentType ?? "application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.setValue(LanguageManager.shared.language.rawValue, forHTTPHeaderField: "Accept-Language")
        // Supaya server bisa menolak absen dari build lama: build tanpa
        // pemeriksaan Mac/simulator (DeviceEnvironment) yang dibiarkan menyala
        // tidak pernah melewati gerbang update di splash lagi. Sama dengan
        // header app Flutter.
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            urlRequest.setValue(version, forHTTPHeaderField: "X-App-Version")
        }
        urlRequest.setValue("ios", forHTTPHeaderField: "X-App-Platform")
        if let token = storage.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        urlRequest.httpBody = bodyData

        #if DEBUG
        print("→ \(method) \(path)")
        #endif

        let data: Foundation.Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let urlError as URLError {
            #if DEBUG
            print("✕ \(urlError.code.rawValue) \(urlError.localizedDescription)")
            #endif
            switch urlError.code {
            // .timedOut dipisah: koneksinya JADI dan servernya yang lambat
            // menjawab. Menyebutnya "tidak ada internet" membuat gangguan server
            // terbaca sebagai masalah jaringan karyawan - itu yang pernah
            // menyembunyikan clock-in yang menggantung selama berhari-hari.
            case .timedOut:
                throw ApiError.timedOut
            case .notConnectedToInternet,
                 .cannotConnectToHost,
                 .cannotFindHost,
                 .networkConnectionLost,
                 .dnsLookupFailed,
                 .dataNotAllowed:
                throw ApiError.noConnection
            default:
                throw ApiError.generic
            }
        } catch {
            #if DEBUG
            print("✕ \(error.localizedDescription)")
            #endif
            throw ApiError.generic
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ApiError.generic
        }

        #if DEBUG
        print("← \(httpResponse.statusCode) \(path)")
        #endif

        guard (200..<300).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 {
                if storage.getToken() != nil {
                    storage.clearAll()
                    await MainActor.run { sessionManager.expire() }
                }
                throw ApiError.unauthorized
            }
            if let message = serverMessage(from: data) {
                throw ApiError.server(message)
            }
            switch httpResponse.statusCode {
            case 403: throw ApiError.forbidden
            case 404: throw ApiError.notFound
            case 500: throw ApiError.serverError
            default: throw ApiError.status(httpResponse.statusCode)
            }
        }

        return data
    }

    private func serverMessage(from data: Foundation.Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let detail = firstFieldError(json["errors"], body: data) {
            return detail
        }
        guard let message = json["message"] as? String, !message.isEmpty else { return nil }
        return message
    }

    private func firstFieldError(_ errors: Any?, body data: Foundation.Data) -> String? {
        guard let errors = errors as? [String: Any], !errors.isEmpty else { return nil }
        let body = String(decoding: data, as: UTF8.self)
        let keys = errors.keys.sorted { lhs, rhs in
            let left = keyOffset(lhs, in: body)
            let right = keyOffset(rhs, in: body)
            return left == right ? lhs < rhs : left < right
        }
        for key in keys {
            let values = (errors[key] as? [Any]) ?? [errors[key] ?? ""]
            for case let text as String in values {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return nil
    }

    private func keyOffset(_ key: String, in body: String) -> Int {
        guard let range = body.range(of: "\"\(key)\":") else { return Int.max }
        return body.distance(from: body.startIndex, to: range.lowerBound)
    }
}
