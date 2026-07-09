import CoreLocation
import Foundation

struct ParkingRecord: Codable, Identifiable, Equatable {
    let id: UUID
    let parkedAt: Date
    let latitude: Double
    let longitude: Double
    let horizontalAccuracy: Double
    let source: ParkingRecordSource

    init(
        id: UUID = UUID(),
        parkedAt: Date,
        latitude: Double,
        longitude: Double,
        horizontalAccuracy: Double,
        source: ParkingRecordSource
    ) {
        self.id = id
        self.parkedAt = parkedAt
        self.latitude = latitude
        self.longitude = longitude
        self.horizontalAccuracy = horizontalAccuracy
        self.source = source
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

enum ParkingRecordSource: String, Codable, Equatable {
    case manual
    case carPlayDisconnect

    var displayName: String {
        switch self {
        case .manual:
            return "직접 저장됨"
        case .carPlayDisconnect:
            return "CarPlay 연결 해제로 저장됨"
        }
    }
}

enum ParkingSaveState: Equatable {
    case idle
    case requestingLocation
    case saved(ParkingRecord)
    case permissionDenied
    case locationUnavailable
    case failed(message: String)
}

