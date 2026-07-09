import Combine
import Foundation

enum CarPlayConnectionState: Equatable {
    case unknown
    case connected
    case disconnected

    var displayName: String {
        switch self {
        case .unknown:
            return "알 수 없음"
        case .connected:
            return "연결됨"
        case .disconnected:
            return "연결 안 됨"
        }
    }
}

final class CarPlayConnectionService: ObservableObject {
    static let shared = CarPlayConnectionService()

    @Published private(set) var state: CarPlayConnectionState = .unknown
    let disconnectPublisher = PassthroughSubject<Void, Never>()

    private init() {}

    func didConnect() {
        state = .connected
    }

    func didDisconnect() {
        state = .disconnected
        disconnectPublisher.send(())
    }
}
