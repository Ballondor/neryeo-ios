import Foundation

extension ParkingRecord {
    var elapsedTimeText: String {
        let interval = max(0, Int(Date().timeIntervalSince(parkedAt)))
        let hours = interval / 3600
        let minutes = (interval % 3600) / 60

        if hours > 0 {
            return "\(hours)시간 \(minutes)분"
        }

        if minutes > 0 {
            return "\(minutes)분"
        }

        return "방금"
    }
}

extension Date {
    static func minutesAgo(_ minutes: Int) -> Date {
        Date().addingTimeInterval(TimeInterval(-minutes * 60))
    }
}

