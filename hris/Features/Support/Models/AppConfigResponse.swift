import Foundation

struct AppConfigResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: AppConfigPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        // Endpoint /config dan /config/{key} sama-sama membalas di bawah kunci
        // 'payload', bukan 'data'. Selama ini payload selalu nil sehingga tidak
        // satu pun setting server pernah terbaca app - termasuk 'selfie'.
        payload = container.flexDecode(AppConfigPayload.self, "payload")
    }
}

/// Balasan `GET /api/config`: seluruh setting cabang sekaligus titik geofence.
struct AppConfigListResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [AppConfigPayload]
    let locations: [GeofenceLocation]
    let gpsTolerance: Int

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([AppConfigPayload].self, "payload") ?? []
        locations = container.flexDecode([GeofenceLocation].self, "locations") ?? []
        gpsTolerance = container.flexInt("gps_tolerance") ?? 0
    }
}
