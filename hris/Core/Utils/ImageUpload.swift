import UIKit

/// Parameter unggahan gambar. Angkanya sengaja dikembarkan dengan util
/// `ImageUpload` di app Flutter supaya foto dari kedua platform mendarat
/// dengan ukuran yang setara di server.
enum ImageUpload {
    /// Sisi terpanjang hasil resize.
    static let maxDimension: CGFloat = 1080

    /// Kualitas JPEG hasil re-encode.
    static let quality: CGFloat = 0.8

    /// Batas keras server: rule `max:2048` di Laravel berarti 2048 KB.
    static let maxBytes = 2 * 1024 * 1024
}

extension UIImage {
    func uploadData(
        maxDimension: CGFloat = ImageUpload.maxDimension,
        quality: CGFloat = ImageUpload.quality
    ) -> Foundation.Data? {
        let longestSide = max(size.width, size.height)
        guard longestSide > 0 else { return nil }

        let ratio = min(1, maxDimension / longestSide)
        let target = CGSize(
            width: (size.width * ratio).rounded(),
            height: (size.height * ratio).rounded()
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true

        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }

        // Pada 1080 piksel kualitas pertama selalu muat (kasus terburuk yang
        // terukur, derau murni 1080x1080, sekitar 1,2 MB). Anak tangga
        // berikutnya jaring pengaman untuk ukuran yang lebih besar - swafoto
        // absen dikirim tanpa pemeriksaan ukuran di layarnya. Kalau anak
        // tangga terakhir pun masih kebesaran, hasil terkecil itu yang
        // dikembalikan dan pemanggil yang memeriksa ukuran akan menolaknya.
        var smallest: Foundation.Data?
        for step in [quality, 0.65, 0.5, 0.35] where step <= quality {
            guard let data = resized.jpegData(compressionQuality: step) else { continue }
            if data.count <= ImageUpload.maxBytes { return data }
            smallest = data
        }
        return smallest
    }
}
