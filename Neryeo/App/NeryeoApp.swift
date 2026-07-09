import SwiftUI

@main
struct NeryeoApp: App {
    init() {
        AppDependencies.shared.spotlightIndexingService.indexAppShortcut()
    }

    @StateObject private var viewModel = HomeViewModel(
        parkingService: AppDependencies.shared.parkingService,
        repository: AppDependencies.shared.parkingRepository,
        locationService: AppDependencies.shared.locationService,
        carPlayConnectionService: AppDependencies.shared.carPlayConnectionService,
        spotlightIndexingService: AppDependencies.shared.spotlightIndexingService
    )

    var body: some Scene {
        WindowGroup {
            HomeView(viewModel: viewModel)
        }
    }
}

