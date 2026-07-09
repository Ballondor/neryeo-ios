import Foundation

final class AppDependencies {
    static let shared = AppDependencies()

    let locationService: LocationServiceProtocol
    let parkingRepository: ParkingRepositoryProtocol
    let parkingService: ParkingServiceProtocol
    let carPlayConnectionService: CarPlayConnectionService
    let spotlightIndexingService: SpotlightIndexingService

    private init() {
        let locationService = LocationService()
        let repository = ParkingRepository()

        self.locationService = locationService
        self.parkingRepository = repository
        self.carPlayConnectionService = .shared
        self.spotlightIndexingService = .shared
        self.parkingService = ParkingService(
            locationService: locationService,
            repository: repository
        )
    }
}

