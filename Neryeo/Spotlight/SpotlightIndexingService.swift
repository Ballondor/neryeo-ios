import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

final class SpotlightIndexingService {
    static let shared = SpotlightIndexingService()

    private let domainIdentifier = "parking"
    private let appShortcutIdentifier = "parking.app.shortcut"
    private let lastRecordIdentifier = "parking.last-record"

    private init() {}

    func indexAppShortcut() {
        let attributes = CSSearchableItemAttributeSet(contentType: .application)
        attributes.title = "주차"
        attributes.displayName = "주차"
        attributes.contentDescription = "마지막 주차 위치를 저장하고 Apple 지도에서 확인합니다."
        attributes.keywords = [
            "주차",
            "주차 위치",
            "마지막 주차",
            "차 위치",
            "내 차",
            "Neryeo",
            "내려"
        ]

        let item = CSSearchableItem(
            uniqueIdentifier: appShortcutIdentifier,
            domainIdentifier: domainIdentifier,
            attributeSet: attributes
        )
        item.expirationDate = .distantFuture
        CSSearchableIndex.default().indexSearchableItems([item]) { error in
            Self.logIndexingError(error)
        }
    }

    func indexLastParkingRecord(_ record: ParkingRecord) {
        let attributes = CSSearchableItemAttributeSet(contentType: .item)
        attributes.title = "마지막 주차"
        attributes.displayName = "주차 위치"
        attributes.contentDescription = "저장된 마지막 주차 위치와 시간을 확인합니다."
        attributes.keywords = [
            "주차",
            "마지막 주차",
            "주차 위치",
            "차 위치",
            record.source.displayName
        ]
        attributes.latitude = NSNumber(value: record.latitude)
        attributes.longitude = NSNumber(value: record.longitude)
        attributes.timestamp = record.parkedAt

        let item = CSSearchableItem(
            uniqueIdentifier: lastRecordIdentifier,
            domainIdentifier: domainIdentifier,
            attributeSet: attributes
        )
        item.expirationDate = .distantFuture
        CSSearchableIndex.default().indexSearchableItems([item]) { error in
            Self.logIndexingError(error)
        }
    }

    func deleteLastParkingRecordIndex() {
        CSSearchableIndex.default().deleteSearchableItems(withIdentifiers: [lastRecordIdentifier]) { error in
            Self.logIndexingError(error)
        }
    }

    private static func logIndexingError(_ error: Error?) {
        #if DEBUG
        if error != nil {
            print("Spotlight indexing failed")
        }
        #endif
    }
}
