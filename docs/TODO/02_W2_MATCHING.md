# W2: MATCHING 모듈 (03-09 ~ 03-15)

## M03: MATCHING (5 태스크)

### MATCH-01: 작업의뢰 생성
- **백엔드**: `POST /api/work-orders`
- **DB**: `work_orders` 테이블
  ```
  id, farmer_id, farmland_id,
  category (CAT-01~06), sub_type,
  crop_type, area_pyeong,
  desired_date, desired_time_slot,
  budget_min, budget_max,
  description, photos(JSON),
  location(PostGIS POINT),
  status, created_at, updated_at
  ```
- **상태 머신**: DRAFT → OPEN → MATCHED → IN_PROGRESS → COMPLETED → CANCELLED

### 6개 작업 카테고리 & 세부 유형

| 코드 | 카테고리 | 세부 유형 |
|------|---------|----------|
| CAT-01 | 경운/정지 | 논갈이, 밭갈이, 로터리, 쟁기질, 써레질, 두둑성형, 배수로작업, 석회살포 |
| CAT-02 | 수확 | 벼수확(콤바인), 밭작물수확, 과수수확, 특수작물수확 |
| CAT-03 | 방제 | 드론방제, 붐스프레이어, 동력분무기 |
| CAT-04 | 건조/저장 | → **별도 DRYING 모듈로 분기** (W3) |
| CAT-05 | 운반 | 농산물운반, 자재운반 |
| CAT-06 | 재배관리 | 비닐피복/제거, 관수작업, 제초작업 |

- **비즈니스룰**: CAT-04 선택 시 → 건조예약 플로우로 자동 리다이렉트

### MATCH-02: 지도 기반 검색 (5~20km)
- **백엔드**: `GET /api/work-orders/search?lat=&lng=&radius=&category=`
- **PostGIS**: `ST_DWithin(location, ST_MakePoint(lng, lat)::geography, radius_m)`
- **필터**: 카테고리, 작물유형, 예산 범위, 날짜
- **정렬**: 거리순 / 최신순 / 예산순
- **기본 반경**: 10km, 조절 가능 (5~20km)

### MATCH-03: 파트너 지원 → 농가 수락
- **파트너 지원**: `POST /api/work-orders/:id/apply`
  - DB: `applications` 테이블 (id, work_order_id, partner_id, proposed_price, message, status, created_at)
  - 한 의뢰에 복수 지원 가능
- **농가 수락**: `PATCH /api/work-orders/:id/accept`
  - body: `{ application_id }`
  - 수락 시: 해당 지원 ACCEPTED, 나머지 REJECTED, 의뢰 MATCHED
  - **자동 채팅방 생성** (M05 연동)
- **농가 거절**: `PATCH /api/applications/:id/reject`

### MATCH-04: 매칭 알고리즘 (V1 = Rule-based)
- **스코어링 기준**:
  - 거리 점수 (가까울수록 높음, 가중치 40%)
  - 장비 보유 점수 (해당 카테고리 장비 보유 시, 가중치 30%)
  - 평점 점수 (리뷰 평균, 가중치 20%)
  - 완료 건수 (경험, 가중치 10%)
- **백엔드**: `GET /api/work-orders/:id/recommended-partners`
- **V1**: 추천 목록 표시만 (자동매칭 X, 수동 선택)

### MATCH-05: 상태 관리
- **상태 전이 API**: `PATCH /api/work-orders/:id/status`
- **전이 규칙**:
  ```
  OPEN → MATCHED (농가가 파트너 수락)
  MATCHED → IN_PROGRESS (파트너가 작업 시작)
  IN_PROGRESS → COMPLETED (파트너가 작업 완료 보고)
  any → CANCELLED (농가가 취소, 조건부)
  ```
- **취소 규칙**: MATCHED 이후 취소 시 페널티 로직 (V1은 경고만)
- **알림 연동**: 상태 변경 시 양쪽에 알림 발송 (M06)

---

## W2 완료 기준

- [ ] 작업의뢰 CRUD 전체 동작
- [ ] 6개 카테고리 + 세부유형 선택 가능
- [ ] CAT-04 선택 시 건조예약으로 분기
- [ ] PostGIS 반경 검색 (5~20km)
- [ ] 파트너 지원 → 농가 수락/거절 플로우
- [ ] 매칭 추천 리스트 (거리+장비+평점+경험)
- [ ] 상태 머신 전이 정상 동작
