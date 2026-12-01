import CoreGraphics
import Foundation

/// Menilai dari peta kedalaman kamera TrueDepth apakah permukaan di dalam
/// kotak wajah berbentuk wajah atau bidang datar (kertas cetak, layar HP).
///
/// Aturan dasarnya: HANYA bukti bidang datar yang boleh menolak swafoto.
/// Kedalaman yang kosong, berlubang, terlalu jauh, atau tidak cocok dengan
/// fotonya bukan bukti apa pun, dan orang yang benar-benar berdiri di depan
/// kamera tidak boleh gagal absen karena sensornya sedang tidak bisa membaca.
///
/// Versi sebelumnya menolak di luar rentang relief 8-80 mm dan menolak juga
/// bila kedalamannya tidak ada, dan wajah asli ikut tertolak. Di simulasi
/// batas atasnya yang rapuh: segelintir piksel leher, kerah, atau latar di
/// dalam kotak - cukup dengan kotak yang longgar atau peta yang bergeser 15%
/// lebar kotak - memiringkan bidang kuadrat-terkecil sampai sebarannya
/// ratusan milimeter. Sebab pastinya di iPhone belum pernah terukur.
///
/// Sengaja tanpa UIKit/AVFoundation supaya hitungannya bisa diuji di Mac
/// dengan peta sintetis; lihat FaceCheck untuk jembatan ke AVDepthData.
nonisolated enum FaceDepth {
    /// Bagian tepi kotak wajah Vision yang dibuang sebelum mengukur, supaya
    /// yang terukur pipi, hidung, dan mulut - bukan rambut, telinga, dan dagu.
    static let insetX = 0.2
    static let insetY = 0.15

    /// Bacaan di luar rentang ini bukan pantulan yang bisa dipercaya dari
    /// sensor jarak dekat, jadi diperlakukan sama dengan lubang (NaN).
    static let validDepth: ClosedRange<Double> = 0.07...2.0

    /// Jarak yang masih dinilai. Batas bawahnya sengaja rendah: wajah utuh
    /// tidak mungkin muat di foto dari 10 cm, jadi permukaan rata sedekat itu
    /// pasti layar atau kertas yang disodorkan ke kamera - dan justru itu yang
    /// harus tertangkap. Batas atasnya sekadar ujung jangkauan sensor.
    static let faceDistance: ClosedRange<Double> = 0.08...1.5

    /// Setengah lebar jendela di sekitar jarak median. Wajah yang menoleh
    /// 30 derajat pun masih di dalamnya; tembok di belakang orangnya tidak.
    static let gate = 0.10

    /// Kotak inti dibagi kisi, tiap sel dirata-rata. Derau per piksel sensor
    /// ikut terata-rata, sehingga yang tersisa bentuk permukaannya.
    static let gridColumns = 14
    /// Sisi sel terkecil, piksel. Derau sensor tumbuh kira-kira kuadrat jarak
    /// sementara wajah yang jauh mengecil di peta; sel 6x6 masih merata-rata
    /// 36 piksel sehingga kertas yang dipegang sejauh lengan tetap terbaca rata.
    static let minCellSide = 6
    /// Sel dipakai bila sebanyak ini pikselnya terbaca; data yang berlubang
    /// (kacamata, pantulan layar) tetap terukur selama lubangnya tidak total.
    static let cellFill = 0.15
    static let minCellPoints = 4
    /// Di bawah ini datanya terlalu sedikit untuk memutuskan apa pun.
    static let minCells = 40

    /// Sebaran sisa bidang di bawah ini berarti permukaannya rata.
    ///
    /// Angkanya dari simulasi, BELUM dikalibrasi di iPhone. Wajah sungguhan
    /// yang menghadap kamera punya sebaran 20-40 mm; yang menoleh 30 derajat
    /// masih sekitar 7 mm. Kertas dan layar tinggal derau sensor yang sudah
    /// terata-rata, sekitar 1-2 mm. 4 mm dipilih condong ke "terima": lebih
    /// baik kertas yang agak melengkung lolos daripada wajah asli ditolak.
    static let flatRelief = 0.004

    /// Syarat tambahan sebelum berani menyebut "datar": selnya harus
    /// menjangkau hampir seluruh kotak inti dan cukup rapat. Sepetak wajah saja
    /// memang hampir rata - pipi orang yang menoleh ke jendela, saat sisi
    /// hidungnya tidak terbaca sensor, sebarannya cuma 4-5 mm walau menjangkau
    /// 60-70% lebar kotak. Itu bukan bukti kertas.
    static let flatSpan = 0.85
    static let flatCoverage = 0.6

    /// Lebar kotak wajah di dunia nyata yang masih mungkin milik wajah atau
    /// gambar wajah. Lebih dari ini berarti permukaan yang terukur jauh di
    /// belakang wajahnya (tembok), jadi peta kedalamannya tidak sedang
    /// mengukur wajah itu dan tidak boleh dipakai untuk menolak.
    static let maxFaceWidth = 0.30

    /// Panjang fokus kira-kira, sebagai kelipatan sisi terpanjang peta, bila
    /// kalibrasi kameranya tidak ikut terkirim. Kamera depan iPhone ada di
    /// 0,66-0,92; nilai tengahnya cukup untuk pagar selonggar `maxFaceWidth`.
    static let fallbackFocalRatio = 0.75

    nonisolated struct Reading: Sendable, Equatable {
        /// Sebaran sisa bidang (P95 - P5) atas rata-rata sel, meter.
        var relief = 0.0
        /// Jarak median permukaan di kotak inti, meter.
        var distance = 0.0
        /// Bagian sel kisi yang terukur, 0...1.
        var coverage = 0.0
        var cells = 0
        /// Jangkauan sel terukur terhadap lebar dan tinggi kotak inti, 0...1.
        var spanX = 0.0
        var spanY = 0.0
        /// Lebar kotak wajah di dunia nyata menurut jaraknya, meter.
        var width = 0.0

        /// Kode ringkas untuk tim IT bila ada wajah asli yang salah ditolak:
        /// R = relief (mm), C = cakupan (%), J = jarak (cm). Contoh R01C97J28.
        var code: String {
            let reliefMm = min(99, Int((relief * 1000).rounded()))
            let coveragePercent = min(99, Int((coverage * 100).rounded()))
            let distanceCm = min(999, Int((distance * 100).rounded()))

            return String(format: "R%02dC%02dJ%02d", reliefMm, coveragePercent, distanceCm)
        }
    }

    /// Kenapa kedalamannya tidak bisa dipakai memutuskan.
    nonisolated enum Reason: String, Sendable {
        /// Peta kedalaman tidak ikut terkirim, atau jenisnya tidak bisa dibaca.
        case missing
        /// Bentuk peta tidak sama dengan fotonya, jadi kotaknya tidak bisa dipetakan.
        case layout
        /// Kotak wajah terlalu kecil di peta kedalaman.
        case box
        /// Hampir tidak ada piksel yang terbaca.
        case empty
        /// Jaraknya di luar jarak swafoto.
        case distance
        /// Sel yang terbaca terlalu sedikit.
        case sparse
        /// Bidangnya tidak bisa dicocokkan.
        case plane
        /// Rata, tapi hanya di sepetak kecil.
        case narrow
        /// Rata, tapi permukaannya terlalu jauh untuk jadi wajah yang difoto.
        case behind
    }

    nonisolated enum Verdict: Sendable, Equatable {
        /// Permukaannya berelief: wajah sungguhan.
        case real(Reading)
        /// Permukaannya terbukti rata: kertas atau layar.
        case flat(Reading)
        /// Tidak bisa diputuskan; swafotonya TIDAK ditolak karena ini.
        case unmeasured(Reason, Reading)

        var reading: Reading {
            switch self {
            case .real(let reading), .flat(let reading), .unmeasured(_, let reading): reading
            }
        }

        var isFlat: Bool {
            if case .flat = self { return true }
            return false
        }
    }

    /// - Parameters:
    ///   - values: kedalaman dalam meter, baris demi baris dari atas; lubang = NaN.
    ///   - box: kotak wajah Vision, ternormalisasi dengan asal di kiri-bawah,
    ///     terhadap gambar yang orientasinya sama dengan peta ini.
    ///   - focalLength: panjang fokus dalam piksel peta; nil bila tidak diketahui.
    static func assess(
        values: [Float32],
        width: Int,
        height: Int,
        box: CGRect,
        focalLength: Double? = nil
    ) -> Verdict {
        var reading = Reading()

        guard width > 0, height > 0, values.count == width * height else {
            return .unmeasured(.missing, reading)
        }

        // Kotak yang tidak wajar (NaN, tak hingga, kosong) tidak boleh sampai
        // ke konversi Int di bawah, yang akan menjatuhkan app.
        let core = box.insetBy(dx: box.width * insetX, dy: box.height * insetY)

        guard box.width > 0, box.height > 0,
              core.minX.isFinite, core.maxX.isFinite, core.minY.isFinite, core.maxY.isFinite else {
            return .unmeasured(.box, reading)
        }

        let x0 = Int(min(max(0, Double(core.minX) * Double(width)), Double(width)))
        let x1 = Int(min(max(0, Double(core.maxX) * Double(width)), Double(width)))
        let y0 = Int(min(max(0, (1 - Double(core.maxY)) * Double(height)), Double(height)))
        let y1 = Int(min(max(0, (1 - Double(core.minY)) * Double(height)), Double(height)))
        let side = max(minCellSide, Int((Double(max(0, x1 - x0)) / Double(gridColumns)).rounded()))

        guard x1 > x0, y1 > y0 else { return .unmeasured(.box, reading) }

        let columns = (x1 - x0) / side
        let rows = (y1 - y0) / side

        guard columns >= 4, rows >= 4 else { return .unmeasured(.box, reading) }

        // 1. Jarak wajah = median kedalaman kotak inti. Median, bukan rata-rata:
        // latar yang ikut terbawa tidak boleh menggesernya.
        var depths: [Float32] = []
        depths.reserveCapacity((x1 - x0) * (y1 - y0))
        for y in y0..<y1 {
            for x in x0..<x1 {
                let z = values[y * width + x]
                if z.isFinite, validDepth.contains(Double(z)) { depths.append(z) }
            }
        }

        guard depths.count >= minCells * minCellPoints else { return .unmeasured(.empty, reading) }

        depths.sort()
        let median = Double(depths[depths.count / 2])
        reading.distance = median
        reading.width = Double(box.width) * Double(width) * median
            / (focalLength ?? fallbackFocalRatio * Double(max(width, height)))

        guard faceDistance.contains(median) else { return .unmeasured(.distance, reading) }

        // 2. Rata-rata per sel, hanya dari piksel di sekitar jarak wajah. Yang
        // dirata-rata 1/kedalaman: bidang datar di dunia nyata linear terhadap
        // piksel hanya dalam 1/z (perspektif), jadi kertas yang dipegang miring
        // tetap terbaca rata dan tidak lolos sebagai "berelief".
        let needed = max(minCellPoints, Int((Double(side * side) * cellFill).rounded(.up)))
        var points: [SIMD3<Double>] = []
        points.reserveCapacity(columns * rows)
        var minColumn = columns, maxColumn = -1, minRow = rows, maxRow = -1
        for row in 0..<rows {
            for column in 0..<columns {
                var sum = 0.0
                var count = 0
                for y in (y0 + row * side)..<(y0 + (row + 1) * side) {
                    for x in (x0 + column * side)..<(x0 + (column + 1) * side) {
                        let z = Double(values[y * width + x])
                        if z.isFinite, validDepth.contains(z), abs(z - median) <= gate {
                            sum += 1 / z
                            count += 1
                        }
                    }
                }
                guard count >= needed else { continue }

                points.append(SIMD3(Double(column), Double(row), sum / Double(count)))
                minColumn = min(minColumn, column)
                maxColumn = max(maxColumn, column)
                minRow = min(minRow, row)
                maxRow = max(maxRow, row)
            }
        }

        reading.cells = points.count
        reading.coverage = Double(points.count) / Double(columns * rows)

        guard points.count >= minCells else { return .unmeasured(.sparse, reading) }

        reading.spanX = Double(maxColumn - minColumn + 1) / Double(columns)
        reading.spanY = Double(maxRow - minRow + 1) / Double(rows)

        // 3. Bidang kuadrat-terkecil atas sel, lalu sebaran sisanya dalam meter.
        let mean = points.reduce(SIMD3<Double>.zero, +) / Double(points.count)
        var sxx = 0.0, sxy = 0.0, syy = 0.0, sxz = 0.0, syz = 0.0
        for point in points {
            let d = point - mean
            sxx += d.x * d.x
            sxy += d.x * d.y
            syy += d.y * d.y
            sxz += d.x * d.z
            syz += d.y * d.z
        }

        let determinant = sxx * syy - sxy * sxy

        guard determinant > 0 else { return .unmeasured(.plane, reading) }

        let slopeX = (sxz * syy - syz * sxy) / determinant
        let slopeY = (syz * sxx - sxz * sxy) / determinant
        var residuals: [Double] = []
        residuals.reserveCapacity(points.count)
        for point in points {
            let d = point - mean
            let fitted = mean.z + slopeX * d.x + slopeY * d.y

            guard fitted > 0 else { continue }

            residuals.append(1 / point.z - 1 / fitted)
        }

        guard residuals.count >= minCells else { return .unmeasured(.plane, reading) }

        residuals.sort()
        let last = Double(residuals.count - 1)
        reading.relief = residuals[Int(last * 0.95)] - residuals[Int(last * 0.05)]

        // 4. Relief berarti wajah. Sebaran yang besar tidak pernah jadi alasan
        // menolak: itu tanda ada leher atau rambut yang ikut terukur, bukan
        // tanda fotonya palsu.
        guard reading.relief < flatRelief else { return .real(reading) }

        guard reading.spanX >= flatSpan, reading.spanY >= flatSpan, reading.coverage >= flatCoverage else {
            return .unmeasured(.narrow, reading)
        }
        guard reading.width <= maxFaceWidth else { return .unmeasured(.behind, reading) }

        return .flat(reading)
    }
}
