import CoreLocation

extension CLAuthorizationStatus {
    var displayName: String {
        switch self {
        case .notDetermined:
            return "아직 결정되지 않음"
        case .restricted:
            return "제한됨"
        case .denied:
            return "거부됨"
        case .authorizedAlways:
            return "항상 허용"
        case .authorizedWhenInUse:
            return "사용 중 허용"
        @unknown default:
            return "알 수 없음"
        }
    }
}

