# M10: Flutter 앱 화면 (W1~W4 병행)

> **V1 전체를 와이어프레임 모드로 구현한다. 디자인은 V2에서 입힌다.**

## 와이어프레임 개발 규칙 (필수 준수)

### 색상
- 배경: `Colors.white` / `Colors.grey[100]`
- 텍스트: `Colors.black87` / `Colors.grey[600]`
- 구분선: `Colors.grey[300]`
- 버튼: `Colors.black` (primary), `Colors.grey` (secondary)
- **금지**: 브랜드 컬러, 그라데이션, 커스텀 컬러 일절 사용 금지

### 위젯
- 기본 Material 위젯만 사용: `Scaffold`, `AppBar`, `TextField`, `ElevatedButton`, `Card`, `ListTile`, `BottomNavigationBar`
- **금지**: 커스텀 페인팅, 애니메이션, 그림자 효과, 둥근 모서리 과도 적용
- 이미지 자리: `Container(color: Colors.grey[300], child: Icon(Icons.image))`로 플레이스홀더
- 아이콘: Material Icons 기본만 (`Icons.home`, `Icons.person` 등)

### 레이아웃
- 간격: 8/16/24 단위 `SizedBox` 또는 `Padding`
- 리스트: `ListView.builder` + 기본 `Card`/`ListTile`
- 폼: `Column` + `TextField` + `ElevatedButton` — 꾸미지 않는다
- 맵: `kakao_map_plugin` 기본 표시 (마커만, 커스텀 오버레이 X)

### 폰트/타이포
- `Theme.of(context).textTheme` 기본값 그대로 사용
- **금지**: 커스텀 폰트, 글자 크기 하드코딩

### 네비게이션
- `BottomNavigationBar` 기본형 (아이콘 + 라벨)
- 탭: 홈 / 의뢰 / 채팅 / 알림 / 프로필 (5탭)

### 원칙
- **기능 동작이 최우선**. UI는 "못생겨도 동작하면 OK"
- 모든 화면은 나중에 디자인 시스템 적용 시 위젯만 교체하면 되도록 구조화
- 공통 위젯은 `shared/widgets/`에 모아두되, 스타일 하드코딩 금지 → ThemeData로 일괄 변경 가능하게

---

## 라우팅 구조 (go_router)

```
/splash → 자동로그인 체크
/login → 로그인
/register → 회원가입 (SMS 인증 포함)
/role-select → 역할 선택 (농가/파트너/겸용)

/home → 홈 (역할별 분기)
  /farmer → 농가 홈 대시보드
  /partner → 파트너 홈 대시보드

/work-orders
  /create → 작업의뢰 생성 (카테고리 → 상세입력 → 확인)
  /list → 의뢰 목록 (내 의뢰 / 검색)
  /:id → 의뢰 상세 (상태, 지원자 목록, 액션버튼)

/drying
  /search → 건조시설 검색 (지도 + 목록)
  /facilities/:id → 시설 상세 + 슬롯 선택
  /reservations → 내 건조예약 목록
  /:id → 예약 상세

/chat
  /rooms → 채팅방 목록
  /:roomId → 채팅 화면

/notifications → 알림 센터

/profile
  /edit → 프로필 수정
  /farmlands → 농지 관리 (목록/등록/수정)
  /equipment → 장비 관리 (목록/등록/수정)
  /reviews → 내 리뷰
  /payments → 결제내역
```

---

## 화면 목록 (5 태스크)

### APP-01: 인증 화면 (W1)
- **로그인**: 전화번호 + 비밀번호 입력, 로그인 버튼
- **회원가입**: 전화번호 입력 → SMS 인증 → 이름/비밀번호 → 완료
- **역할선택**: 농가 / 파트너 / 둘 다 — 3버튼 선택

### APP-02: 홈 대시보드 (W2)
- **농가 홈**: 진행중 의뢰 카드, 새 의뢰 버튼, 건조예약 바로가기
- **파트너 홈**: 주변 의뢰 목록, 내 지원현황, 진행중 작업
- **공통**: 안읽음 알림 뱃지, 채팅 뱃지

### APP-03: 작업의뢰 (W2)
- **생성**: 카테고리 선택(6종) → CAT-04시 건조로 분기 → 상세입력(작물, 면적, 희망일, 예산, 위치) → 확인/등록
- **목록**: 탭(내 의뢰 / 주변 의뢰), 필터(카테고리, 거리), 카카오맵 표시
- **상세**: 의뢰정보, 지원자 리스트(파트너), 수락/거절 버튼, 상태 표시
- **파트너 지원**: 제안 가격 + 메시지 입력 → 지원

### APP-04: 건조예약 (W3)
- **시설검색**: 카카오맵 + 목록 뷰, 필터(거리, 가격, 건조방식)
- **시설상세**: 정보, 슬롯 캘린더, 예약버튼
- **예약신청**: 작물, 수량(kg), 희망일 입력 → 신청
- **예약목록**: 상태별 탭 (대기/확정/건조중/완료)

### APP-05: 프로필/농지/장비 관리 (W1~W2)
- **프로필**: 사진, 이름, 소개, 주소 수정
- **농지목록**: 카드형, 추가/수정/삭제
- **농지등록**: 이름, 주소(카카오맵 선택), 면적, 작물유형
- **장비목록**: 카드형, 추가/수정/삭제
- **장비등록**: 카테고리, 모델명, 사진(최대5), 시간당가격, 가동범위

---

## Flutter 프로젝트 구조

```
lib/
  app.dart                    # MaterialApp + GoRouter
  main.dart
  core/
    constants/
    network/                  # dio client, interceptors
    storage/                  # hive helpers
  features/
    auth/
      data/                   # repository, datasource
      domain/                 # models
      presentation/           # pages, widgets, providers
    user/
    matching/
    drying/
    chat/
    notification/
    review/
    payment/
  shared/
    widgets/                  # 공통 위젯 (와이어프레임용)
    providers/                # 공통 Riverpod providers
```

---

## 완료 기준

- [ ] 전체 라우팅 동작 (go_router)
- [ ] 인증 플로우 화면 (로그인→가입→역할선택)
- [ ] 농가/파트너 홈 분기
- [ ] 의뢰 CRUD 화면 전체 동작
- [ ] 건조 검색/예약 화면 동작
- [ ] 프로필/농지/장비 관리 화면 동작
- [ ] 채팅방 목록 + 실시간 채팅 화면
- [ ] 알림 센터 화면
- [ ] 결제내역/리뷰 화면
