# Neryeo iOS MVP 기획서

> CarPlay 연결 해제 시점의 위치와 시간을 저장해 사용자가 주차한 장소를 빠르게 확인할 수 있는 심플한 iPhone 앱

---

## 1. 프로젝트 개요

### 프로젝트명

- 앱 이름: **Neryeo**
- 저장소명: `neryeo-ios`
- 플랫폼: iOS
- 최소 지원 버전: iOS 17.0+
- 개발 언어: Swift
- UI 프레임워크: SwiftUI

### 한 줄 소개

CarPlay 연결이 해제되면 현재 위치와 시간을 저장하고, 사용자가 마지막 주차 위치를 지도에서 확인할 수 있도록 돕는 앱이다.

### 해결하려는 문제

사용자는 대형 주차장, 낯선 장소, 골목 등에 차량을 주차한 뒤 정확한 위치와 주차 시간을 잊는 경우가 있다.

Neryeo는 차량에서 내린 것으로 추정되는 시점에 다음 정보를 저장한다.

- 주차 위치
- 주차 시각
- 위치 정확도
- 기록 방식

---

## 2. MVP 목표

이번 MVP의 목표는 기능을 많이 구현하는 것이 아니라 다음 흐름을 실제 기기에서 검증하는 것이다.

1. 사용자가 위치 권한을 허용한다.
2. 앱이 CarPlay 연결 상태를 감지한다.
3. CarPlay 연결이 해제된다.
4. 앱이 현재 위치를 요청한다.
5. 위치와 해제 시간을 로컬에 저장한다.
6. 메인 화면에서 마지막 주차 위치와 시간을 확인한다.
7. Apple 지도에서 해당 위치를 연다.

### MVP 성공 기준

- CarPlay 연결 및 해제 콜백을 수신할 수 있다.
- 연결 해제 후 위치 정보를 저장할 수 있다.
- 앱을 종료하고 다시 실행해도 마지막 기록이 유지된다.
- 지도에서 저장된 위치를 표시할 수 있다.
- 위치 권한 거부 및 위치 조회 실패 상황을 처리한다.

---

## 3. 중요한 기술 전제

CarPlay 연결 감지는 일반적인 시스템 전체 연결 알림이 아니라, 앱의 CarPlay Scene 생명주기 콜백을 기준으로 구현한다.

사용 예정 API:

```swift
CPTemplateApplicationSceneDelegate
```

주요 콜백:

```swift
templateApplicationScene(_:didConnect:)
templateApplicationScene(_:didDisconnect:)
```

### 주의사항

- CarPlay 앱 기능은 Apple의 지원 카테고리 및 entitlement 정책 영향을 받는다.
- 앱의 CarPlay Scene이 연결된 상황에서 콜백을 받는 구조다.
- 단순 주차 기록 서비스가 CarPlay entitlement 심사를 통과할 수 있는지는 별도 검증이 필요하다.
- MVP에서는 CarPlay 연결 해제를 주요 트리거로 구현하되, 테스트가 불가능한 환경을 위해 수동 저장 기능을 함께 제공한다.
- 블루투스 자동 감지, Core Motion 기반 하차 판정, 백그라운드 상시 위치 추적은 MVP 범위에서 제외한다.

---

## 4. 핵심 사용자 시나리오

### 시나리오 A: CarPlay 자동 기록

1. 사용자가 차량에서 CarPlay를 연결한다.
2. 앱이 CarPlay 연결 상태를 기록한다.
3. 차량 시동이 꺼지거나 CarPlay 연결이 해제된다.
4. 앱이 연결 해제 시각을 기록한다.
5. 앱이 현재 위치를 한 번 요청한다.
6. 위치 조회 성공 시 주차 기록을 저장한다.
7. 사용자가 앱을 열면 마지막 주차 위치와 경과 시간을 확인한다.

### 시나리오 B: 수동 기록

1. 사용자가 앱을 실행한다.
2. `현재 위치에 주차 기록` 버튼을 누른다.
3. 앱이 현재 위치를 요청한다.
4. 위치와 시간을 저장한다.
5. 지도와 주차 시간을 표시한다.

### 시나리오 C: 위치 권한 거부

1. 사용자가 위치 권한을 거부한다.
2. 앱은 자동 및 수동 위치 저장을 수행하지 않는다.
3. 권한이 필요한 이유와 설정 이동 버튼을 표시한다.

### 시나리오 D: 위치 조회 실패

1. CarPlay 연결이 해제되거나 수동 저장 버튼을 누른다.
2. 위치 조회가 실패한다.
3. 기존 주차 기록은 삭제하지 않는다.
4. 사용자에게 위치를 저장하지 못했다는 상태를 표시한다.

---

## 5. MVP 기능 범위

### 반드시 구현

- 위치 권한 요청
- 현재 위치 1회 조회
- CarPlay 연결 상태 수신
- CarPlay 연결 해제 시 위치 저장 시도
- 수동 주차 위치 저장
- 마지막 주차 위치 표시
- 마지막 주차 시각 표시
- 주차 후 경과 시간 표시
- Apple 지도에서 위치 열기
- 로컬 데이터 저장
- 마지막 기록 삭제
- 오류 및 권한 상태 표시

### 이번 버전에서 제외

- 회원가입 및 로그인
- 서버 API
- CloudKit 동기화
- 여러 차량 등록
- 주차 기록 목록
- 주차 요금 계산
- 사진 및 메모
- 블루투스 차량 연결 감지
- Core Motion 기반 이동 상태 판정
- 위젯
- Live Activity
- 푸시 알림
- 백그라운드 상시 GPS 추적
- Android 지원

---

## 6. 화면 구성

MVP는 최대 2개 화면으로 구성한다.

### 6.1 메인 화면

#### 주차 기록이 있는 경우

표시 요소:

- 앱 이름 또는 간단한 헤더
- 마지막 주차 위치 지도
- `마지막 주차`
- 주차 시각
- 현재 시각 기준 경과 시간
- 위치 정확도
- 저장 방식
- `Apple 지도에서 열기` 버튼
- `현재 위치에 다시 기록` 버튼
- `기록 삭제` 버튼

예시:

```text
마지막 주차

2026년 7월 9일 오전 10:32
주차 후 1시간 24분

위치 정확도 약 18m
CarPlay 연결 해제로 저장됨

[Apple 지도에서 열기]
[현재 위치에 다시 기록]
[기록 삭제]
```

#### 주차 기록이 없는 경우

```text
아직 저장된 주차 위치가 없습니다.

CarPlay 연결이 해제되면 자동으로 기록을 시도합니다.
직접 현재 위치를 저장할 수도 있습니다.

[현재 위치에 주차 기록]
```

#### 위치 권한이 없는 경우

```text
주차 위치를 저장하려면 위치 권한이 필요합니다.

[위치 권한 요청]
[설정 열기]
```

### 6.2 설정 및 정보 화면

MVP에서는 별도 설정 화면 없이 메인 화면 하단에 상태를 간단히 표시해도 된다.

표시 항목:

- 위치 권한 상태
- CarPlay 연결 상태
- 자동 저장 가능 여부
- 앱 버전

예시:

```text
위치 권한: 사용 중 허용
CarPlay: 연결 안 됨
자동 기록: 대기 중
```

---

## 7. 데이터 모델

```swift
import Foundation
import CoreLocation

struct ParkingRecord: Codable, Identifiable, Equatable {
    let id: UUID
    let parkedAt: Date
    let latitude: Double
    let longitude: Double
    let horizontalAccuracy: Double
    let source: ParkingRecordSource

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }
}

enum ParkingRecordSource: String, Codable {
    case carPlayDisconnect
    case manual
}
```

### 저장 정책

MVP에서는 마지막 주차 기록 1개만 저장한다.

새 기록 저장 시:

```text
기존 기록 덮어쓰기
```

저장 방식:

```text
UserDefaults + Codable
```

향후 기록 목록이 필요해지면 SwiftData로 전환한다.

---

## 8. 상태 모델

```swift
enum ParkingSaveState: Equatable {
    case idle
    case requestingLocation
    case saved(ParkingRecord)
    case permissionDenied
    case locationUnavailable
    case failed(message: String)
}
```

CarPlay 상태:

```swift
enum CarPlayConnectionState: Equatable {
    case unknown
    case connected
    case disconnected
}
```

---

## 9. 권장 프로젝트 구조

```text
Neryeo/
├── App/
│   ├── NeryeoApp.swift
│   └── AppDelegate.swift
│
├── CarPlay/
│   ├── CarPlaySceneDelegate.swift
│   └── CarPlayConnectionService.swift
│
├── Location/
│   └── LocationService.swift
│
├── Parking/
│   ├── ParkingRecord.swift
│   ├── ParkingRepository.swift
│   └── ParkingService.swift
│
├── Features/
│   └── Home/
│       ├── HomeView.swift
│       └── HomeViewModel.swift
│
├── Shared/
│   ├── Extensions/
│   └── Components/
│
└── Resources/
    └── Assets.xcassets
```

### 역할 분리

#### `CarPlaySceneDelegate`

- CarPlay Scene 연결 콜백 수신
- 연결 및 해제 이벤트를 `CarPlayConnectionService`에 전달

#### `CarPlayConnectionService`

- 현재 CarPlay 연결 상태 관리
- 연결 해제 이벤트 발행
- 위치 저장 로직을 직접 수행하지 않음

#### `LocationService`

- 위치 권한 상태 확인
- 위치 권한 요청
- `requestLocation()` 기반 위치 1회 요청
- 위치 성공 및 실패 전달

#### `ParkingRepository`

- 마지막 주차 기록 저장
- 마지막 주차 기록 조회
- 마지막 주차 기록 삭제

#### `ParkingService`

- CarPlay 연결 해제 이벤트 처리
- 위치 요청
- 위치 유효성 확인
- `ParkingRecord` 생성
- Repository 저장

#### `HomeViewModel`

- 화면 상태 관리
- 수동 주차 기록 실행
- 지도 열기
- 기록 삭제
- 권한 상태 반영

---

## 10. 핵심 처리 흐름

### 10.1 CarPlay 연결

```text
CarPlaySceneDelegate.didConnect
→ CarPlayConnectionService.update(.connected)
→ 화면 상태 갱신
```

### 10.2 CarPlay 연결 해제

```text
CarPlaySceneDelegate.didDisconnect
→ CarPlayConnectionService.update(.disconnected)
→ ParkingService.handleCarPlayDisconnect()
→ LocationService.requestCurrentLocation()
→ 위치 유효성 확인
→ ParkingRecord 생성
→ ParkingRepository.save()
→ HomeViewModel 갱신
```

### 10.3 수동 저장

```text
사용자가 저장 버튼 탭
→ HomeViewModel.saveCurrentLocation()
→ ParkingService.saveManualParking()
→ LocationService.requestCurrentLocation()
→ ParkingRecord 생성
→ ParkingRepository.save()
```

---

## 11. 위치 저장 기준

위치 조회 결과가 다음 조건을 만족하면 저장한다.

```swift
location.horizontalAccuracy >= 0
location.horizontalAccuracy <= 100
```

권장 추가 조건:

```swift
abs(location.timestamp.timeIntervalSinceNow) <= 60
```

즉:

- 정확도 100m 이하
- 최근 60초 이내 위치

조건을 만족하지 않으면 기존 기록을 유지하고 실패 상태를 표시한다.

### MVP 위치 요청 방식

```swift
CLLocationManager.requestLocation()
```

앱에서 GPS를 계속 추적하지 않는다.

이유:

- 배터리 사용 최소화
- 구현 복잡도 최소화
- 백그라운드 위치 권한 최소화
- MVP 기능 검증에 집중

---

## 12. 권한 정책

### 위치 권한

MVP 기본 정책:

```text
When In Use
```

Info.plist 문구:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>현재 주차 위치를 저장하고 지도에서 확인하기 위해 위치 정보가 필요합니다.</string>
```

Core Motion은 MVP에서 사용하지 않으므로 모션 권한은 요청하지 않는다.

### 권한 상태별 처리

| 상태 | 처리 |
|---|---|
| notDetermined | 권한 요청 버튼 표시 |
| authorizedWhenInUse | 위치 저장 기능 활성화 |
| authorizedAlways | 위치 저장 기능 활성화 |
| denied | 설정 이동 안내 |
| restricted | 기능 사용 불가 안내 |

---

## 13. CarPlay 구성

### Scene Delegate 예시

```swift
import CarPlay

final class CarPlaySceneDelegate: UIResponder,
                                  CPTemplateApplicationSceneDelegate {

    private let connectionService = CarPlayConnectionService.shared

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        connectionService.didConnect()
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnect interfaceController: CPInterfaceController
    ) {
        connectionService.didDisconnect()
    }
}
```

### 구현 원칙

- Scene Delegate 내부에서는 상태 전달만 수행한다.
- 위치 조회와 저장은 `ParkingService`가 담당한다.
- CarPlay UI는 MVP에서 최소한으로 구성한다.
- 연결 시 필요한 root template 설정 여부는 실제 entitlement와 앱 카테고리에 맞춰 구현한다.

---

## 14. Apple 지도 연동

저장된 위치를 Apple 지도에서 연다.

```swift
import MapKit

func openInAppleMaps(record: ParkingRecord) {
    let placemark = MKPlacemark(coordinate: record.coordinate)
    let mapItem = MKMapItem(placemark: placemark)
    mapItem.name = "마지막 주차 위치"
    mapItem.openInMaps()
}
```

길찾기 모드가 필요하면 도보 경로로 연다.

```swift
mapItem.openInMaps(
    launchOptions: [
        MKLaunchOptionsDirectionsModeKey:
            MKLaunchOptionsDirectionsModeWalking
    ]
)
```

---

## 15. 저장소 인터페이스

```swift
protocol ParkingRepositoryProtocol {
    func fetchLastRecord() -> ParkingRecord?
    func save(_ record: ParkingRecord) throws
    func deleteLastRecord()
}
```

UserDefaults 구현 예시:

```swift
final class ParkingRepository: ParkingRepositoryProtocol {
    private let key = "last_parking_record"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func fetchLastRecord() -> ParkingRecord? {
        guard let data = defaults.data(forKey: key) else {
            return nil
        }

        return try? JSONDecoder().decode(
            ParkingRecord.self,
            from: data
        )
    }

    func save(_ record: ParkingRecord) throws {
        let data = try JSONEncoder().encode(record)
        defaults.set(data, forKey: key)
    }

    func deleteLastRecord() {
        defaults.removeObject(forKey: key)
    }
}
```

---

## 16. HomeViewModel 책임

```swift
@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var parkingRecord: ParkingRecord?
    @Published private(set) var saveState: ParkingSaveState = .idle
    @Published private(set) var carPlayState: CarPlayConnectionState = .unknown

    func onAppear()
    func requestLocationPermission()
    func saveCurrentLocation()
    func deleteParkingRecord()
    func openParkingLocationInMaps()
}
```

### ViewModel에서 하지 않을 것

- 직접 `CLLocationManager` 생성
- 직접 UserDefaults 접근
- CarPlay Scene Delegate 역할 수행
- 위치 정확도 정책 판단

---

## 17. 오류 처리

### 사용자 표시 문구

| 상황 | 문구 |
|---|---|
| 위치 권한 없음 | 주차 위치를 저장하려면 위치 권한이 필요합니다. |
| 위치 조회 실패 | 현재 위치를 확인하지 못했습니다. 잠시 후 다시 시도해주세요. |
| 위치 정확도 부족 | 위치 정확도가 낮아 주차 위치를 저장하지 않았습니다. |
| 저장 실패 | 주차 위치를 저장하지 못했습니다. |
| 기록 없음 | 아직 저장된 주차 위치가 없습니다. |
| CarPlay 테스트 불가 | CarPlay 연결 환경에서 자동 저장을 확인할 수 있습니다. |

### 오류 처리 원칙

- 실패 시 기존 주차 기록을 삭제하지 않는다.
- 사용자에게 기술적인 오류 코드를 직접 노출하지 않는다.
- 디버그 빌드에서는 상세 로그를 출력한다.
- 릴리즈 빌드에서는 개인정보가 포함된 좌표 로그를 남기지 않는다.

---

## 18. UI 방향

### 디자인 원칙

- 한 화면에서 모든 핵심 정보를 확인
- 지도 영역을 가장 크게 노출
- 버튼은 최대 3개
- 복잡한 설정 제거
- 위치와 시간이 가장 먼저 보이도록 구성

### 권장 화면 배치

```text
NavigationStack
└── ScrollView
    ├── Header
    ├── Map
    ├── ParkingTimeCard
    ├── StatusCard
    ├── OpenMapsButton
    ├── SaveCurrentLocationButton
    └── DeleteButton
```

### 지도

SwiftUI `Map` 사용:

```swift
Map(position: $cameraPosition) {
    Marker(
        "마지막 주차",
        coordinate: record.coordinate
    )
}
```

---

## 19. 테스트 계획

### Unit Test

#### ParkingRepositoryTests

- 기록 저장 후 동일한 데이터 조회
- 기록 삭제 후 nil 반환
- 잘못된 데이터가 저장된 경우 nil 처리

#### ParkingServiceTests

- 유효한 위치를 전달하면 기록 저장
- 정확도 100m 초과 시 저장하지 않음
- 오래된 위치는 저장하지 않음
- 수동 저장 source가 `.manual`
- CarPlay 저장 source가 `.carPlayDisconnect`
- 저장 실패 시 기존 기록 유지

#### HomeViewModelTests

- 화면 진입 시 기존 기록 로드
- 수동 저장 성공 시 화면 갱신
- 기록 삭제 시 nil 반영
- 권한 거부 상태 표시

### 실제 기기 테스트

- 위치 권한 최초 허용
- 위치 권한 거부
- 위치 서비스 비활성화
- 실외 위치 저장
- 지하주차장 위치 저장 실패 또는 정확도 저하
- CarPlay 연결
- CarPlay 연결 해제
- 앱 foreground 상태
- 앱 background 상태
- 앱 재실행 후 기록 유지
- Apple 지도 열기

---

## 20. 개발 순서

### Phase 1: 기본 프로젝트

- SwiftUI 프로젝트 생성
- 폴더 구조 구성
- 위치 권한 문구 설정
- 기본 메인 화면 생성

### Phase 2: 수동 주차 기록

- `LocationService` 구현
- `ParkingRecord` 구현
- `ParkingRepository` 구현
- 현재 위치 수동 저장
- 메인 화면 지도 표시
- Apple 지도 열기

### Phase 3: CarPlay 이벤트

- CarPlay capability 검토
- CarPlay Scene 설정
- `CarPlaySceneDelegate` 구현
- 연결 및 해제 로그 확인
- 연결 해제 시 `ParkingService` 호출

### Phase 4: 안정화

- 권한 상태 처리
- 위치 정확도 검증
- 오류 메시지 처리
- Unit Test 작성
- 실제 차량 또는 CarPlay 환경 테스트

---

## 21. Codex 작업 지시

Codex는 아래 순서대로 작업한다.

### 작업 원칙

- 한 번에 전체 기능을 구현하지 않는다.
- 각 단계가 빌드되는 상태를 유지한다.
- 외부 라이브러리를 추가하지 않는다.
- Swift Concurrency를 사용한다.
- UI와 시스템 서비스 코드를 분리한다.
- 모든 시스템 API는 protocol로 추상화해 테스트 가능하게 만든다.
- force unwrap을 사용하지 않는다.
- 사용자 좌표를 콘솔에 그대로 출력하지 않는다.

### 첫 번째 구현 요청

```text
Neryeo iOS MVP를 SwiftUI로 구현한다.

조건:
- iOS 17 이상
- SwiftUI
- 외부 라이브러리 사용 금지
- 마지막 주차 기록 1개만 UserDefaults에 Codable로 저장
- Core Location requestLocation()으로 현재 위치 1회 조회
- 위치 정확도 100m 이하이고 최근 60초 이내인 위치만 저장
- 메인 화면에 마지막 주차 위치, 주차 시각, 경과 시간 표시
- SwiftUI Map에 Marker 표시
- 현재 위치에 주차 기록 버튼 제공
- Apple 지도에서 열기 버튼 제공
- 기록 삭제 버튼 제공
- 위치 권한 거부와 조회 실패 상태 처리
- MVVM 구조 사용
- LocationService와 ParkingRepository는 protocol로 추상화
- Unit Test 가능한 구조로 작성
- 먼저 CarPlay 기능을 제외한 수동 기록 기능만 구현
```

### 두 번째 구현 요청

```text
기존 Neryeo 프로젝트에 CarPlay 연결 상태 감지 기능을 추가한다.

조건:
- CPTemplateApplicationSceneDelegate 사용
- didConnect와 didDisconnect 이벤트 처리
- CarPlaySceneDelegate는 연결 상태 전달만 담당
- CarPlay 연결 상태는 CarPlayConnectionService에서 관리
- didDisconnect 발생 시 ParkingService가 현재 위치를 요청
- 저장 source는 carPlayDisconnect로 설정
- 위치 조회 실패 시 기존 기록을 유지
- 기존 수동 저장 기능은 변경하지 않음
- 변경 파일 목록과 설정해야 할 capability 및 Info.plist 항목을 정리
```

### 세 번째 구현 요청

```text
Neryeo 프로젝트에 테스트를 추가한다.

테스트 대상:
- ParkingRepository
- ParkingService
- HomeViewModel

검증 항목:
- 유효한 위치 저장
- 정확도 부족 위치 거부
- 오래된 위치 거부
- 수동 저장 source 확인
- CarPlay 저장 source 확인
- 저장 및 삭제
- 위치 조회 실패 시 기존 기록 유지

테스트에서는 실제 CLLocationManager와 UserDefaults.standard를 사용하지 않는다.
Mock과 별도 UserDefaults suite를 사용한다.
```

---

## 22. 완료 조건

다음 조건을 만족하면 MVP 1차 개발을 완료한 것으로 판단한다.

- [ ] 앱이 정상 빌드된다.
- [ ] 위치 권한을 요청할 수 있다.
- [ ] 수동으로 현재 위치를 저장할 수 있다.
- [ ] 앱 재실행 후에도 마지막 기록이 표시된다.
- [ ] 지도에 마지막 주차 위치가 표시된다.
- [ ] 주차 시간과 경과 시간이 표시된다.
- [ ] Apple 지도에서 위치를 열 수 있다.
- [ ] 기록을 삭제할 수 있다.
- [ ] CarPlay 연결 콜백을 확인할 수 있다.
- [ ] CarPlay 연결 해제 시 자동 위치 저장을 시도한다.
- [ ] 위치 실패 시 기존 기록이 유지된다.
- [ ] 핵심 서비스 Unit Test가 통과한다.

---

## 23. 향후 확장 아이디어

MVP 검증 후 우선순위에 따라 추가한다.

1. 최근 주차 기록 목록
2. 주차 위치 메모
3. 주차 위치 사진
4. 차량별 기록
5. Bluetooth 연결 해제 보조 감지
6. Core Motion 기반 자동차 이동 및 보행 전환 감지
7. 주차 후 경과 시간 알림
8. 잠금 화면 위젯
9. Apple Watch 연동
10. CloudKit 동기화

---

## 24. 최종 구현 방향 요약

Neryeo MVP는 다음 하나의 흐름에 집중한다.

```text
CarPlay 연결 해제 또는 수동 버튼
→ 현재 위치 1회 요청
→ 위치 검증
→ 시간과 좌표 저장
→ 지도와 경과 시간 표시
```

초기 버전에서는 자동 감지 정확도를 과도하게 높이려 하지 않는다.

먼저 수동 위치 저장 기능으로 앱의 기본 구조를 완성한 뒤, CarPlay 연결 해제를 자동 저장 트리거로 추가한다. CarPlay entitlement 또는 실행 환경에 제약이 있어도 수동 기능으로 앱 전체 흐름을 계속 개발하고 테스트할 수 있어야 한다.
