import Foundation

protocol ParkingRepositoryProtocol {
    func fetchLastRecord() -> ParkingRecord?
    func save(_ record: ParkingRecord) throws
    func deleteLastRecord()
}

final class ParkingRepository: ParkingRepositoryProtocol {
    private let key = "last_parking_record"
    private let defaults: UserDefaults
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(
        defaults: UserDefaults = .standard,
        decoder: JSONDecoder = JSONDecoder(),
        encoder: JSONEncoder = JSONEncoder()
    ) {
        self.defaults = defaults
        self.decoder = decoder
        self.encoder = encoder
    }

    func fetchLastRecord() -> ParkingRecord? {
        guard let data = defaults.data(forKey: key) else {
            return nil
        }

        return try? decoder.decode(ParkingRecord.self, from: data)
    }

    func save(_ record: ParkingRecord) throws {
        let data = try encoder.encode(record)
        defaults.set(data, forKey: key)
    }

    func deleteLastRecord() {
        defaults.removeObject(forKey: key)
    }
}

