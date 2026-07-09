import CoreLocation
import Foundation

protocol ParkingServiceProtocol {
    func saveManualParking() async throws -> ParkingRecord
    func saveParking(source: ParkingRecordSource) async throws -> ParkingRecord
}

enum ParkingServiceError: LocalizedError, Equatable {
    case permissionDenied
    case locationUnavailable
    case inaccurateLocation
    case staleLocation
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "주차 위치를 저장하려면 위치 권한이 필요합니다."
        case .locationUnavailable:
            return "현재 위치를 확인하지 못했습니다. 잠시 후 다시 시도해주세요."
        case .inaccurateLocation:
            return "위치 정확도가 낮아 주차 위치를 저장하지 않았습니다."
        case .staleLocation:
            return "최근 위치를 확인하지 못해 주차 위치를 저장하지 않았습니다."
        case .saveFailed:
            return "주차 위치를 저장하지 못했습니다."
        }
    }
}

final class ParkingService: ParkingServiceProtocol {
    private let locationService: LocationServiceProtocol
    private let repository: ParkingRepositoryProtocol
    private let now: () -> Date

    init(
        locationService: LocationServiceProtocol,
        repository: ParkingRepositoryProtocol,
        now: @escaping () -> Date = Date.init
    ) {
        self.locationService = locationService
        self.repository = repository
        self.now = now
    }

    func saveManualParking() async throws -> ParkingRecord {
        try await saveParking(source: .manual)
    }

    func saveParking(source: ParkingRecordSource) async throws -> ParkingRecord {
        let location: CLLocation

        do {
            location = try await locationService.requestCurrentLocation()
        } catch LocationServiceError.permissionDenied {
            throw ParkingServiceError.permissionDenied
        } catch {
            throw ParkingServiceError.locationUnavailable
        }

        guard location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= 100 else {
            throw ParkingServiceError.inaccurateLocation
        }

        guard abs(location.timestamp.timeIntervalSince(now())) <= 60 else {
            throw ParkingServiceError.staleLocation
        }

        let record = ParkingRecord(
            parkedAt: now(),
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            horizontalAccuracy: location.horizontalAccuracy,
            source: source
        )

        do {
            try repository.save(record)
            return record
        } catch {
            throw ParkingServiceError.saveFailed
        }
    }
}

