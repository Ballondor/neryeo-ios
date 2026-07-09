import Combine
import CoreLocation
import Foundation
import MapKit
import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var parkingRecord: ParkingRecord?
    @Published private(set) var saveState: ParkingSaveState = .idle
    @Published private(set) var authorizationStatus: CLAuthorizationStatus
    @Published private(set) var carPlayState: CarPlayConnectionState

    private let parkingService: ParkingServiceProtocol
    private let repository: ParkingRepositoryProtocol
    private let locationService: LocationServiceProtocol
    private let carPlayConnectionService: CarPlayConnectionService
    private let spotlightIndexingService: SpotlightIndexingService
    private var cancellables = Set<AnyCancellable>()

    init(
        parkingService: ParkingServiceProtocol,
        repository: ParkingRepositoryProtocol,
        locationService: LocationServiceProtocol,
        carPlayConnectionService: CarPlayConnectionService,
        spotlightIndexingService: SpotlightIndexingService
    ) {
        self.parkingService = parkingService
        self.repository = repository
        self.locationService = locationService
        self.carPlayConnectionService = carPlayConnectionService
        self.spotlightIndexingService = spotlightIndexingService
        self.authorizationStatus = locationService.authorizationStatus
        self.carPlayState = carPlayConnectionService.state
        bindCarPlayEvents()
    }

    func onAppear() {
        parkingRecord = repository.fetchLastRecord()
        if let parkingRecord {
            spotlightIndexingService.indexLastParkingRecord(parkingRecord)
        }
        authorizationStatus = locationService.authorizationStatus
    }

    func requestLocationPermission() {
        locationService.requestWhenInUseAuthorization()
        refreshAuthorizationStatus()
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = locationService.authorizationStatus
    }

    func saveCurrentLocation() {
        saveParking(source: .manual)
    }

    func saveCarPlayDisconnectLocation() {
        saveParking(source: .carPlayDisconnect)
    }

    func deleteParkingRecord() {
        repository.deleteLastRecord()
        spotlightIndexingService.deleteLastParkingRecordIndex()
        parkingRecord = nil
        saveState = .idle
    }

    func openParkingLocationInMaps() {
        guard let parkingRecord else {
            return
        }

        let placemark = MKPlacemark(coordinate: parkingRecord.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = "마지막 주차 위치"
        mapItem.openInMaps(
            launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
            ]
        )
    }

    var statusMessage: String? {
        switch saveState {
        case .idle:
            return nil
        case .requestingLocation:
            return "현재 위치를 확인하고 있습니다."
        case .saved:
            return "주차 위치를 저장했습니다."
        case .permissionDenied:
            return "주차 위치를 저장하려면 위치 권한이 필요합니다."
        case .locationUnavailable:
            return "현재 위치를 확인하지 못했습니다. 잠시 후 다시 시도해주세요."
        case .failed(let message):
            return message
        }
    }


    var automaticSaveStatusText: String {
        switch carPlayState {
        case .connected:
            return "CarPlay 연결 중"
        case .disconnected:
            return "연결 해제 시 자동 저장 시도 완료"
        case .unknown:
            return "CarPlay 연결 환경에서 자동 저장을 확인할 수 있습니다."
        }
    }

    var isLocationAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    var shouldShowPermissionActions: Bool {
        authorizationStatus == .notDetermined || authorizationStatus == .denied || authorizationStatus == .restricted
    }


    private func bindCarPlayEvents() {
        carPlayConnectionService.$state
            .sink { [weak self] state in
                Task { @MainActor in
                    self?.carPlayState = state
                }
            }
            .store(in: &cancellables)

        carPlayConnectionService.disconnectPublisher
            .sink { [weak self] in
                Task { @MainActor in
                    self?.saveCarPlayDisconnectLocation()
                }
            }
            .store(in: &cancellables)
    }

    private func saveParking(source: ParkingRecordSource) {
        saveState = .requestingLocation

        Task {
            do {
                let record = try await parkingService.saveParking(source: source)
                parkingRecord = record
                spotlightIndexingService.indexLastParkingRecord(record)
                saveState = .saved(record)
                authorizationStatus = locationService.authorizationStatus
            } catch let error as ParkingServiceError {
                saveState = state(for: error)
                authorizationStatus = locationService.authorizationStatus
            } catch {
                saveState = .failed(message: "주차 위치를 저장하지 못했습니다.")
                authorizationStatus = locationService.authorizationStatus
            }
        }
    }

    private func state(for error: ParkingServiceError) -> ParkingSaveState {
        switch error {
        case .permissionDenied:
            return .permissionDenied
        case .locationUnavailable:
            return .locationUnavailable
        case .inaccurateLocation, .staleLocation, .saveFailed:
            return .failed(message: error.errorDescription ?? "주차 위치를 저장하지 못했습니다.")
        }
    }
}

