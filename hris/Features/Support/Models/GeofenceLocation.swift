import CoreLocation
import Foundation

/// Satu titik geofence yang dikirim server lewat `GET /api/config`.
///
/// Sebelum ini app buta terhadap zona absen yang sah: satu-satunya cara
/// mengetahuinya adalah mengirim absen lalu membaca penolakannya. Dengan
/// titiknya di tangan, layar Live Attendance bisa menggambar lingkarannya dan
/// menyebut jaraknya sebelum tombol ditekan.
struct GeofenceLocation: Decodable, Identifiable, Equatable {
    let locationId: Int?
    let name: String
    let latitude: Double
    let longitude: Double
    let radius: Int
    let address: String?

    /// ForEach butuh identitas yang tidak pernah nil dan tidak bertabrakan;
    /// id server sendiri boleh kosong pada titik yang belum tersimpan.
    var id: String { "\(locationId ?? -1)-\(name)" }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        locationId = container.flexInt("id")
        name = container.flexString("name") ?? ""
        latitude = container.flexDouble("latitude") ?? 0
        longitude = container.flexDouble("longitude") ?? 0
        radius = container.flexInt("radius") ?? 0
        address = container.flexString("address")
    }

    /// Jarak ke sebuah koordinat, dalam meter.
    ///
    /// Haversine dengan jari-jari bumi yang sama persis dengan
    /// `AttendanceService::haversineDistance()` di server, bukan
    /// `CLLocation.distance(from:)` yang memakai model elipsoid. Angka yang
    /// ditampilkan app harus angka yang dipakai server menolak atau menerima -
    /// selisih beberapa meter di tepi radius akan terbaca sebagai app berbohong.
    func distance(to coordinate: CLLocationCoordinate2D) -> Double {
        let earthRadius = 6_371_000.0

        let dLat = (coordinate.latitude - latitude) * .pi / 180
        let dLng = (coordinate.longitude - longitude) * .pi / 180

        let a = pow(sin(dLat / 2), 2)
            + cos(latitude * .pi / 180) * cos(coordinate.latitude * .pi / 180) * pow(sin(dLng / 2), 2)

        return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a))
    }
}

/// Titik terdekat dari sebuah koordinat, berikut jaraknya.
struct NearestGeofence {
    let location: GeofenceLocation
    let distance: Double

    /// Apakah koordinat itu sah menurut aturan server, dengan `tolerance` meter
    /// ketidakpastian GPS yang dimaafkan. Cerminan
    /// `AttendanceService::nearestLocationWithin()`.
    func isInside(tolerance: Double = 0) -> Bool {
        distance - tolerance <= Double(location.radius)
    }
}

extension Array where Element == GeofenceLocation {
    /// Titik terdekat dari `coordinate`, atau nil bila daftarnya kosong.
    func nearest(to coordinate: CLLocationCoordinate2D) -> NearestGeofence? {
        reduce(nil) { (best: NearestGeofence?, location: GeofenceLocation) in
            let distance = location.distance(to: coordinate)

            guard let best else { return NearestGeofence(location: location, distance: distance) }

            return distance < best.distance ? NearestGeofence(location: location, distance: distance) : best
        }
    }
}
