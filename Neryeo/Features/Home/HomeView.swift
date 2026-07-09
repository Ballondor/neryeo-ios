import CoreLocation
import MapKit
import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    mapSection
                    contentSection
                    statusSection
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("주차위치")
            .onAppear {
                viewModel.onAppear()
                updateCameraPosition()
            }
            .onChange(of: viewModel.parkingRecord) {
                updateCameraPosition()
            }
            .onReceive(NotificationCenter.default.publisher(for: .locationAuthorizationDidChange)) { _ in
                viewModel.refreshAuthorizationStatus()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("마지막 주차 위치")
                .font(.title.bold())

            Text("차에서 내린 순간을 가볍게 기록해두고, 필요할 때 바로 지도에서 확인하세요.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var mapSection: some View {
        Map(position: $cameraPosition) {
            if let record = viewModel.parkingRecord {
                Marker("마지막 주차", coordinate: record.coordinate)
            }
        }
        .frame(minHeight: 280)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            if viewModel.parkingRecord == nil {
                ContentUnavailableView(
                    "아직 저장된 주차 위치가 없습니다.",
                    systemImage: "parkingsign.circle",
                    description: Text("현재 위치를 저장하면 이곳에 지도가 표시됩니다.")
                )
                .padding()
                .background(.thinMaterial)
            }
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        if let record = viewModel.parkingRecord {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("마지막 주차")
                        .font(.headline)

                    Text(record.parkedAt.formatted(date: .long, time: .shortened))
                        .font(.title3.weight(.semibold))

                    Text("주차 후 \(record.elapsedTimeText)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("위치 정확도 약 \(Int(record.horizontalAccuracy.rounded()))m")
                    Text(record.source.displayName)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                actionButtons(hasRecord: true)
            }
            .padding(18)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        } else {
            VStack(alignment: .leading, spacing: 14) {
                Text("아직 저장된 주차 위치가 없습니다.")
                    .font(.headline)

                Text("CarPlay 연결이 해제되면 자동 저장을 시도하고, 필요할 때 현재 위치를 직접 저장할 수도 있습니다.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                actionButtons(hasRecord: false)
            }
            .padding(18)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let statusMessage = viewModel.statusMessage {
                Text(statusMessage)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(statusColor)
            }

            if viewModel.shouldShowPermissionActions {
                VStack(alignment: .leading, spacing: 10) {
                    Text("주차 위치를 저장하려면 위치 권한이 필요합니다.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack {
                        if viewModel.authorizationStatus == .notDetermined {
                            Button("위치 권한 요청") {
                                viewModel.requestLocationPermission()
                            }
                            .buttonStyle(.borderedProminent)
                        }

                        Button("설정 열기") {
                            openSettings()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text("위치 권한: \(viewModel.authorizationStatus.displayName)")
                Text("CarPlay: \(viewModel.carPlayState.displayName)")
                Text("자동 기록: \(viewModel.automaticSaveStatusText)")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func actionButtons(hasRecord: Bool) -> some View {
        VStack(spacing: 10) {
            if hasRecord {
                Button {
                    viewModel.openParkingLocationInMaps()
                } label: {
                    Label("Apple 지도에서 열기", systemImage: "map")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }

            if hasRecord {
                Button {
                    viewModel.saveCurrentLocation()
                } label: {
                    Label("현재 위치에 다시 기록", systemImage: "location.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.saveState == .requestingLocation)
            } else {
                Button {
                    viewModel.saveCurrentLocation()
                } label: {
                    Label("현재 위치에 주차 기록", systemImage: "location.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.saveState == .requestingLocation)
            }

            if hasRecord {
                Button(role: .destructive) {
                    viewModel.deleteParkingRecord()
                } label: {
                    Label("기록 삭제", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var statusColor: Color {
        switch viewModel.saveState {
        case .saved:
            return .green
        case .permissionDenied, .locationUnavailable, .failed:
            return .red
        case .idle, .requestingLocation:
            return .secondary
        }
    }

    private func updateCameraPosition() {
        guard let record = viewModel.parkingRecord else {
            cameraPosition = .automatic
            return
        }

        cameraPosition = .region(
            MKCoordinateRegion(
                center: record.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
            )
        )
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else {
            return
        }

        UIApplication.shared.open(url)
    }
}

