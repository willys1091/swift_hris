import SwiftUI
import MapKit
import CoreLocation
import UIKit

struct LiveAttendanceScreen: View {
    var type = "Clock In"

    @Environment(AttendanceViewModel.self) private var viewModel
    @Environment(ConfigViewModel.self) private var configViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @State private var locationManager: LocationManager?
    @State private var locationAccess: LocationManager.Access?
    @State private var isCheckingAccess = false
    @State private var isLoading = true
    @State private var isSubmitting = false
    @State private var isSelfieMandatory = false
    @State private var isSelfieMode = false
    @State private var isLocationDenied = false
    @State private var locationError = ""
    @State private var notes = ""
    @State private var notesExpanded = false
    @State private var capturedImage: UIImage?
    @State private var isCheckingFace = false
    /// Kode ukur kedalaman dari penolakan "bukan wajah asli" terakhir.
    @State private var faceCheckCode: String?
    @State private var camera: SelfieCamera?
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var currentCoordinate: CLLocationCoordinate2D?
    @State private var currentFix: CLLocation?
    @State private var isSharpening = false
    @State private var zones: [GeofenceLocation] = []
    @State private var gpsTolerance = 0
    @State private var toastMessage = ""
    @State private var toastStyle: SnackbarType = .info
    @State private var showToast = false
    /// Mac atau simulator, dan saklar device_check cabang menyala; lihat initData.
    @State private var isDeviceRestricted = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            if isDeviceRestricted {
                deviceGate
            } else if isLoading || locationAccess == nil {
                ProgressView()
                    .tint(AppColors.primaryText)
            } else if let locationAccess, locationAccess != .granted {
                locationGate(locationAccess)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        header
                        previewContainer
                            .padding(.top, 30)
                        if let faceCheckCode {
                            // Untuk tim IT bila yang ditolak ternyata wajah
                            // asli; lihat FaceDepth.Reading.code.
                            Text(L10n.Attendance.faceCheckCode(faceCheckCode))
                                .appFont(12)
                                .foregroundStyle(AppColors.grey.opacity(0.7))
                                .textSelection(.enabled)
                                .padding(.top, 8)
                        }
                        notesAccordion
                            .padding(.top, 20)
                        CustomButton(
                            label: localizedType,
                            action: handleSubmit,
                            isLoading: isSubmitting || isCheckingFace,
                            color: type == "Clock In" ? Color(hex: 0x2E7D32) : Color(hex: 0xD32F2F),
                            height: 55
                        )
                        .padding(.top, 30)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle(localizedType)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .customSnackbar(message: toastMessage, type: toastStyle, isPresented: $showToast)
        .task {
            await initData()
        }
        .task(id: isCameraLive) {
            guard isCameraLive else {
                camera?.stop()
                return
            }
            let active = camera ?? SelfieCamera()
            camera = active
            await active.start()
        }
        .onDisappear {
            camera?.stop()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, locationAccess != nil else { return }
            Task { await refreshLocationAccess() }
        }
    }

    private var isCameraLive: Bool {
        !isLoading && locationAccess == .granted && isSelfieMode && capturedImage == nil
    }

    /// Absen dari Mac atau simulator. Tidak ada tombol coba-lagi: tidak ada yang
    /// bisa diubah dari perangkat ini, dan alasannya sengaja tidak disebut
    /// supaya tidak menjadi petunjuk cara mengakalinya.
    private var deviceGate: some View {
        VStack(spacing: 0) {
            Image(systemName: "iphone.slash")
                .appFont(44)
                .foregroundStyle(AppColors.primary)
                .frame(width: 96, height: 96)
                .background(AppColors.primary.opacity(0.1), in: Circle())
            Text(L10n.Attendance.deviceBlockedTitle)
                .appFont(20, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 24)
            Text(L10n.Attendance.deviceBlockedBody)
                .appFont(14)
                .foregroundStyle(AppColors.grey)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            // Untuk tim IT bila ada perangkat asli yang salah tertangkap; lihat
            // DeviceEnvironment.supportCode.
            Text(L10n.Attendance.deviceBlockedCode(DeviceEnvironment.supportCode))
                .appFont(12)
                .foregroundStyle(AppColors.grey.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            CustomButton(label: L10n.Common.back, action: { dismiss() }, height: 50)
                .padding(.top, 30)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func locationGate(_ access: LocationManager.Access) -> some View {
        VStack(spacing: 0) {
            Image(systemName: "location.slash.fill")
                .appFont(44)
                .foregroundStyle(AppColors.primary)
                .frame(width: 96, height: 96)
                .background(AppColors.primary.opacity(0.1), in: Circle())
            Text(L10n.Attendance.locationRequiredTitle)
                .appFont(20, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 24)
            Text(locationGateMessage(access))
                .appFont(14)
                .foregroundStyle(AppColors.grey)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            CustomButton(
                label: access == .notDetermined ? L10n.Attendance.allowLocation : L10n.Attendance.openSettings,
                action: { resolveLocationGate(access) },
                isLoading: isCheckingAccess,
                height: 50
            )
            .padding(.top, 30)
            Button {
                dismiss()
            } label: {
                Text(L10n.Common.back)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.pressable)
            .padding(.top, 12)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func locationGateMessage(_ access: LocationManager.Access) -> String {
        switch access {
        case .servicesOff: L10n.Attendance.locationServicesOffGuide
        case .reducedAccuracy: L10n.Attendance.locationPreciseGuide
        case .denied: L10n.Attendance.locationDeniedGuide
        case .notDetermined, .granted: L10n.Attendance.locationRequiredBody
        }
    }

    private func resolveLocationGate(_ access: LocationManager.Access) {
        if access == .notDetermined {
            Task { await refreshLocationAccess() }
        } else if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private var localizedType: String {
        type == "Clock In" ? L10n.Attendance.clockIn : L10n.Attendance.clockOut
    }

    private var todayShift: AttendanceToday? {
        guard let today = viewModel.todaySummary, today.dateKey == AttendanceWidgetStore.dateKey() else { return nil }
        return today
    }

    private var shiftTitle: String {
        guard let today = todayShift else { return L10n.Attendance.shiftScheduleLoading }
        if let name = today.shiftName, !name.isEmpty, !(today.isDayOff && today.stage == .notStarted) {
            return L10n.Attendance.shiftSchedule(name)
        }
        switch today.offReason {
        case .leave: return L10n.Dashboard.todayOnLeave
        case .scheduled: return L10n.Dashboard.todayScheduledOff
        case .holiday: return L10n.Dashboard.todayHoliday
        case .weekend: return L10n.Dashboard.todayWeekend
        case nil: return L10n.Attendance.noShiftToday
        }
    }

    private var shiftChip: String {
        let key = todayShift?.branchDate ?? AttendanceWidgetStore.dateKey()
        let date = AttendanceFormatters.apiDate.date(from: key) ?? Foundation.Date()
        let day = AttendanceFormatters.simpleDate.string(from: date)
        guard let today = todayShift, !(today.isDayOff && today.stage == .notStarted),
              let start = today.shiftStart, let end = today.shiftEnd else { return day }
        return "\(day) (\(start.prefix(5)) - \(end.prefix(5)))"
    }

    private var header: some View {
        VStack(spacing: 0) {
            Text(shiftTitle)
                .appFont(20)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            Text(shiftChip)
                .appFont(13, weight: .bold)
                .monospacedDigit()
                .foregroundStyle(AppColors.primaryText)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppColors.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 20))
                .padding(.top, 8)
        }
        .redacted(reason: todayShift == nil && !viewModel.todayFailed ? .placeholder : [])
        .accessibilityElement(children: .combine)
        .task {
            if todayShift == nil { await viewModel.fetchToday() }
        }
    }

    private var previewContainer: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if isSelfieMode {
                    selfiePreview
                } else {
                    mapView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            locationStatus
                .padding(15)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            toggleButton
                .padding(15)
        }
        .containerRelativeFrame(.vertical) { length, _ in
            min(450, max(240, length - 300))
        }
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    private var toggleButton: some View {
        Button {
            withAnimation { isSelfieMode.toggle() }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: isSelfieMode ? "map.fill" : "camera.fill")
                    .appFont(15)
                    .foregroundStyle(AppColors.primary)
                Text(isSelfieMode ? L10n.Attendance.viewMap : L10n.Attendance.takeSelfie)
                    .appFont(12, weight: .bold)
                    .foregroundStyle(AppColors.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
        }
        .buttonStyle(.pressable)
    }

    @ViewBuilder
    private var selfiePreview: some View {
        if let capturedImage {
            Color.clear
                .overlay(
                    Image(uiImage: capturedImage)
                        .resizable()
                        .scaledToFill()
                )
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    Button {
                        withAnimation { self.capturedImage = nil }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.clockwise")
                                .appFont(15)
                            Text(L10n.Attendance.retakeSelfie)
                                .appFont(12, weight: .bold)
                        }
                        .foregroundStyle(AppColors.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
                    }
                    .buttonStyle(.pressable)
                    .disabled(isSubmitting)
                    .padding(15)
                }
        } else if let camera {
            liveCamera(camera)
        } else {
            Color.black
        }
    }

    private func liveCamera(_ camera: SelfieCamera) -> some View {
        SelfieCameraPreview(camera: camera)
            .overlay {
                cameraStatus(camera)
            }
            .overlay(alignment: .bottom) {
                if camera.isRunning {
                    shutterButton(camera)
                        .padding(.bottom, 15)
                }
            }
    }

    @ViewBuilder
    private func cameraStatus(_ camera: SelfieCamera) -> some View {
        switch camera.status {
        case .idle, .starting:
            ProgressView()
                .tint(AppColors.white)
        case .denied:
            cameraMessage(L10n.Attendance.cameraDenied, showsSettings: true)
        case .unavailable:
            cameraMessage(L10n.Attendance.cameraUnavailable, showsSettings: false)
        case .running:
            EmptyView()
        }
    }

    private func cameraMessage(_ message: String, showsSettings: Bool) -> some View {
        VStack(spacing: 0) {
            Image(systemName: "video.slash")
                .appFont(50)
                .foregroundStyle(AppColors.grey)
            Text(message)
                .appFont(14, weight: .bold)
                .foregroundStyle(AppColors.grey)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            if showsSettings {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text(L10n.Attendance.openSettings)
                        .appFont(14, weight: .semibold)
                        .foregroundStyle(AppColors.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.pressable)
                .padding(.top, 15)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }

    private func shutterButton(_ camera: SelfieCamera) -> some View {
        Button {
            captureSelfie(thenSubmit: false)
        } label: {
            ZStack {
                Circle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: 64, height: 64)
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 52, height: 52)
                if isCheckingFace {
                    ProgressView()
                        .tint(AppColors.primary)
                }
            }
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
        }
        .buttonStyle(.pressable)
        .disabled(isCheckingFace || isSubmitting || camera.isBusy)
        .accessibilityLabel(L10n.Attendance.takeSelfie)
    }

    @ViewBuilder
    private var mapView: some View {
        if isLocationDenied {
            locationDeniedView
        } else if let currentCoordinate {
            Map(position: $cameraPosition) {
                UserAnnotation()
                Marker(L10n.Attendance.yourLocation, coordinate: currentCoordinate)
                ForEach(zones) { zone in
                    MapCircle(center: zone.coordinate, radius: CLLocationDistance(zone.radius))
                        .foregroundStyle(AppColors.primary.opacity(0.12))
                        .stroke(AppColors.primary.opacity(0.6), lineWidth: 2)
                }
                // Lingkaran ketidakpastian fix. Digambar, bukan disimpan: satu
                // halo di peta langsung memperlihatkan apakah pembacaan HP cukup
                // tajam untuk menjawab di dalam atau di luar zona - kalau ia
                // menelan seluruh lingkaran kantor, angka jaraknya memang belum
                // berarti apa-apa.
                if let fix = currentFix, fix.horizontalAccuracy > 0 {
                    MapCircle(center: fix.coordinate, radius: fix.horizontalAccuracy)
                        .foregroundStyle(AppColors.quickLog.opacity(0.15))
                        .stroke(AppColors.quickLog.opacity(0.5), lineWidth: 1)
                }
            }
            .mapControlVisibility(.hidden)
        } else {
            waitingView
        }
    }

    private var locationDeniedView: some View {
        VStack(spacing: 0) {
            Image(systemName: "exclamationmark.circle")
                .appFont(50)
                .foregroundStyle(AppColors.red)
            Text(locationError.isEmpty ? L10n.Attendance.unableToGetLocation : locationError)
                .appFont(14, weight: .bold)
                .foregroundStyle(AppColors.red)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            Button {
                Task { await checkPermissionsAndGetLocation() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.clockwise")
                        .appFont(15)
                    Text(L10n.Attendance.retryLocation)
                        .appFont(14, weight: .semibold)
                }
                .foregroundStyle(AppColors.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.pressable)
            .padding(.top, 15)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var waitingView: some View {
        VStack(spacing: 0) {
            ProgressView()
                .tint(AppColors.primaryText)
            Text(L10n.Attendance.waitingGps)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .padding(.top, 15)
            Button {
                Task { await checkPermissionsAndGetLocation() }
            } label: {
                Text(L10n.Attendance.forceRetry)
                    .appFont(12)
                    .underline()
                    .foregroundStyle(AppColors.primaryText)
            }
            .buttonStyle(.pressable)
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var notesAccordion: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) { notesExpanded.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "square.and.pencil")
                        .appFont(18)
                        .foregroundStyle(AppColors.primaryText)
                    Text(L10n.Attendance.notesOptional)
                        .appFont(15, weight: .semibold)
                        .foregroundStyle(AppColors.textTitle)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .appFont(15)
                        .foregroundStyle(AppColors.grey.opacity(0.6))
                        .rotationEffect(.degrees(notesExpanded ? 180 : 0))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
            if notesExpanded {
                VStack(spacing: 12) {
                    Divider()
                        .background(AppColors.grey.opacity(0.15))
                    TextField(L10n.Attendance.notesPlaceholder, text: $notes, axis: .vertical)
                        .appFont(14)
                        .lineLimit(4...6)
                        .padding(12)
                        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 2)
    }

    private func initData() async {
        // Satu panggilan mengambil seluruh setting cabang SEKALIGUS titik
        // geofence-nya. Endpoint per-kunci tidak memuat titiknya, dan tanpa
        // titik layar ini tidak bisa berkata apa pun soal jarak sebelum tombol
        // ditekan.
        await configViewModel.fetchAll()

        // Sebelum izin lokasi dan kamera: di Mac atau simulator layar ini tidak
        // meminta keduanya sama sekali; lihat DeviceEnvironment. device_check di
        // config cabang adalah saklar darurat bila ada perangkat asli yang salah
        // tertangkap. isLoading sengaja tetap true: kamera dan handler
        // scenePhase ikut diam.
        if configViewModel.isDeviceCheckEnabled && DeviceEnvironment.isRestricted {
            isDeviceRestricted = true
            return
        }

        let selfieRequired = configViewModel.isSelfieRequired
        isSelfieMandatory = selfieRequired
        isSelfieMode = selfieRequired
        zones = configViewModel.locations
        gpsTolerance = configViewModel.gpsTolerance
        isLoading = false
        await refreshLocationAccess()
    }

    private func activeLocationManager() -> LocationManager {
        if let locationManager {
            return locationManager
        }
        let manager = LocationManager()
        locationManager = manager
        return manager
    }

    private func refreshLocationAccess() async {
        guard !isCheckingAccess else { return }
        isCheckingAccess = true

        let manager = activeLocationManager()
        var access = await manager.access()
        if access == .notDetermined && scenePhase == .active {
            _ = await manager.requestWhenInUseAuthorization()
            access = await manager.access()
        }

        let wasGranted = locationAccess == .granted
        locationAccess = access
        isCheckingAccess = false

        if access == .granted && !wasGranted {
            await checkPermissionsAndGetLocation()
        }
    }

    /// Akurasi yang sudah cukup tajam untuk memutuskan di dalam atau di luar.
    ///
    /// Diikat ke radius terkecil yang berlaku: menunggu +/-10 m di area
    /// ber-radius 500 m hanya membuang waktu, sementara di area 50 m fix
    /// +/-40 m memang belum menjawab apa-apa.
    private var targetAccuracy: CLLocationDistance {
        guard let smallest = zones.map(\.radius).min() else { return 25 }

        return min(max(Double(smallest) / 2, 10), 30)
    }

    private func checkPermissionsAndGetLocation() async {
        isLocationDenied = false
        locationError = ""
        currentCoordinate = nil
        let manager = activeLocationManager()
        isSharpening = true
        defer { isSharpening = false }

        do {
            let location = try await manager.currentLocation(targetAccuracy: targetAccuracy)
            apply(location)
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: location.coordinate,
                    latitudinalMeters: 150,
                    longitudinalMeters: 150
                )
            )
        } catch let error as LocationError {
            isLocationDenied = true
            locationError = error.errorDescription ?? L10n.Attendance.failedToGetLocation
        } catch {
            isLocationDenied = true
            locationError = L10n.Attendance.failedToGetLocation
        }
    }

    private func apply(_ location: CLLocation) {
        currentFix = location
        currentCoordinate = location.coordinate
    }

    /// Fix untuk dikirim: yang sekarang, bukan yang tersisa dari layar dibuka.
    ///
    /// Orang membuka layar ini di lobi lalu menekan tombolnya di lantai kerja.
    /// Fix lama yang masih tajam tetap dipakai apa adanya supaya penekanan
    /// tombol tidak selalu menunggu beberapa detik tanpa alasan.
    private func freshFixForSubmit() async -> CLLocation? {
        if let currentFix,
           abs(currentFix.timestamp.timeIntervalSinceNow) <= 15,
           currentFix.horizontalAccuracy > 0,
           currentFix.horizontalAccuracy <= targetAccuracy {
            return currentFix
        }

        guard let locationManager else { return currentFix }

        isSharpening = true
        defer { isSharpening = false }

        guard let refreshed = try? await locationManager.currentLocation(
            window: .seconds(6),
            targetAccuracy: targetAccuracy
        ) else {
            return currentFix
        }

        apply(refreshed)

        return refreshed
    }

    /// Keadaan lokasi sebagai chip kecil di pojok peta, bukan baris tersendiri.
    ///
    /// Isinya sengaja cuma angka: nama zona, jarak, dan akurasi. Warna dan ikon
    /// yang menyampaikan di dalam atau di luar, dan lingkaran di peta yang
    /// menggambarkan sisanya - kalimat panjang di sini hanya menghabiskan ruang
    /// yang lebih berguna dipakai peta.
    @ViewBuilder
    private var locationStatus: some View {
        if let fix = currentFix {
            let accuracy = "\u{00b1}\(Int(fix.horizontalAccuracy.rounded())) m"

            if let nearest = zones.nearest(to: fix.coordinate) {
                // Cerminan AttendanceService::accuracyTolerance() - min(akurasi,
                // batas atas) - supaya yang ditampilkan app sama dengan yang
                // diputuskan server.
                let tolerance = fix.horizontalAccuracy <= 0
                    ? 0
                    : min(fix.horizontalAccuracy, Double(gpsTolerance))
                let inside = nearest.isInside(tolerance: tolerance)

                statusChip(
                    icon: inside ? "checkmark.circle.fill" : "exclamationmark.circle.fill",
                    color: inside ? AppColors.quickRequest : AppColors.red,
                    text: inside
                        ? "\(nearest.location.name) \u{00b7} \(accuracy)"
                        : "\(Int(nearest.distance.rounded())) m \u{00b7} \(accuracy)"
                )
            } else {
                // Cabang tanpa titik geofence tidak dinilai server, jadi app
                // tidak boleh berpura-pura tahu batasnya.
                statusChip(icon: "location.fill", color: AppColors.grey, text: accuracy)
            }
        } else if isSharpening {
            statusChip(icon: "location.fill", color: AppColors.grey, text: nil)
        }
    }

    private func statusChip(icon: String, color: Color, text: String?) -> some View {
        Button {
            Task { await checkPermissionsAndGetLocation() }
        } label: {
            HStack(spacing: 6) {
                if isSharpening {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(color)
                } else {
                    Image(systemName: icon)
                        .appFont(13)
                }
                if let text {
                    Text(text)
                        .appFont(11, weight: .bold)
                }
            }
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
        }
        .buttonStyle(.plain)
        .disabled(isSharpening)
    }

    private func captureSelfie(thenSubmit shouldSubmit: Bool) {
        guard !isCheckingFace else { return }

        isCheckingFace = true
        Task {
            guard let camera, let shot = await camera.capture() else {
                isCheckingFace = false
                Haptics.error()
                showToastMessage(L10n.Attendance.failedTakePhoto, style: .error)
                return
            }

            // Kamera sendiri tidak peduli apa yang dibidiknya: tembok, meja, atau
            // langit-langit lolos sama mulusnya dengan wajah. Foto tanpa wajah
            // karena itu dibuang di sini, sebelum sempat tampil atau terkirim.
            // Kedalaman hanya diperiksa di iPhone ber-TrueDepth, dan bisa
            // dimatikan per cabang lewat config `liveness_check`.
            let report = await FaceCheck.check(
                shot.image,
                depth: shot.depth,
                checksDepth: camera.capturesDepth && configViewModel.isLivenessCheckEnabled
            )
            isCheckingFace = false

            #if DEBUG
            if let depth = report.depth {
                print("FaceDepth \(depth) kode \(depth.reading.code)")
            }
            #endif

            guard report.result == .ok else {
                capturedImage = nil
                // Kodenya juga ditaruh menetap di bawah pratinjau: toast hilang
                // dalam 3 detik, terlalu singkat untuk dicatat atau dipotret.
                faceCheckCode = report.result == .notLive ? report.depth?.reading.code : nil
                Haptics.error()
                showToastMessage(faceCheckMessage(report), style: .error)
                return
            }

            faceCheckCode = nil
            // Yang ditampilkan dan dikirim cerminannya, seperti pratinjau.
            capturedImage = shot.mirrored
            if shouldSubmit { performSubmit() }
        }
    }

    private func faceCheckMessage(_ report: FaceCheck.Report) -> String {
        switch report.result {
        case .notFull: return L10n.Attendance.faceNotFull
        case .multipleFaces: return L10n.Attendance.faceMultiple
        case .covered: return L10n.Attendance.faceCovered
        case .eyesClosed: return L10n.Attendance.eyesClosed
        case .notLive:
            // Kodenya ikut tampil: kalau yang ditolak ternyata wajah asli,
            // angka inilah yang menunjukkan apa yang dibaca sensornya.
            guard let depth = report.depth else { return L10n.Attendance.faceNotLive }
            return L10n.Attendance.faceNotLive + "\n" + L10n.Attendance.faceCheckCode(depth.reading.code)
        case .ok, .noFace: return L10n.Attendance.faceNotDetected
        }
    }

    private func handleSubmit() {
        guard !isSubmitting, !isCheckingFace else { return }
        if currentCoordinate == nil {
            showToastMessage(L10n.Attendance.locationNotDetected, style: .error)
            return
        }
        if capturedImage == nil && isSelfieMode && (isSelfieMandatory || camera?.isRunning == true) {
            captureSelfie(thenSubmit: true)
            return
        }
        if isSelfieMandatory && capturedImage == nil {
            showToastMessage(L10n.Attendance.selfieRequired, style: .error)
            return
        }
        performSubmit()
    }

    private func performSubmit() {
        // Pagar kedua tepat sebelum kirim, untuk jalur apa pun yang sampai ke sini.
        if configViewModel.isDeviceCheckEnabled && DeviceEnvironment.isRestricted {
            isDeviceRestricted = true
            return
        }
        isSubmitting = true
        Task {
            guard let fix = await freshFixForSubmit() else {
                isSubmitting = false
                Haptics.error()
                showToastMessage(L10n.Attendance.locationNotDetected, style: .error)
                return
            }

            let success = await viewModel.submitAttendance(
                type: type == "Clock In" ? "check-in" : "check-out",
                latitude: String(fix.coordinate.latitude),
                longitude: String(fix.coordinate.longitude),
                accuracy: fix.horizontalAccuracy,
                isMocked: fix.sourceInformation.map { $0.isSimulatedBySoftware || $0.isProducedByAccessory },
                imageData: capturedImage?.uploadData(),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            isSubmitting = false
            if success {
                Haptics.success()
                showToastMessage(L10n.Attendance.submitSuccess(localizedType), style: .success)
                try? await Task.sleep(for: .seconds(1.2))
                dismiss()
            } else {
                Haptics.error()
                showToastMessage(viewModel.errorMessage ?? L10n.Attendance.failedSubmitAttendance, style: .error)
            }
        }
    }

    private func showToastMessage(_ message: String, style: SnackbarType) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }
}
