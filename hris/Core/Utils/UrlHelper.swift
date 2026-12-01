enum UrlHelper {
    private static let storageBase = "https://hris.aglift.app/storage"
    private static let placeholder = "https://via.placeholder.com/150"

    static func photo(_ filename: String?) -> String {
        guard let filename, !filename.isEmpty else { return placeholder }
        if filename.hasPrefix("http") { return filename }
        return "\(storageBase)/\(filename)"
    }
}
