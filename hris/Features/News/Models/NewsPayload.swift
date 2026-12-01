import Foundation

struct NewsPayload: Decodable, Identifiable, Hashable {
    let id: Int?
    let title: String?
    let description: String?
    /// URL lampiran berita: sudah absolut dan bertanda tangan dari server,
    /// bisa gambar atau PDF. nil bila beritanya tanpa lampiran.
    let file: String?
    let type: String?
    let active: Bool?
    let createdAt: String?
    let updatedAt: String?

    init(
        id: Int? = nil,
        title: String? = nil,
        description: String? = nil,
        file: String? = nil,
        type: String? = nil,
        active: Bool? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.file = file
        self.type = type
        self.active = active
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        title = container.flexString("title")
        description = container.flexString("description")
        // Server hris2 mengirim lampirannya di kunci `file`. Model ini dulu
        // membaca `image`, kunci yang tidak pernah dikirim, sehingga lampiran
        // berita tidak pernah tampil. `image` tetap dibaca sebagai cadangan
        // untuk server lama.
        file = container.flexString("file") ?? container.flexString("image")
        type = container.flexString("type")
        active = container.flexBool("active")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
    }

    func toJson() -> [String: String?] {
        [
            "id": id.map { String($0) },
            "title": title,
            "description": description,
            "file": file,
            "type": type,
            "active": active.map { String($0) },
            "created_at": createdAt,
            "updated_at": updatedAt
        ]
    }

    var newsType: NewsType { NewsType(type) }
}
