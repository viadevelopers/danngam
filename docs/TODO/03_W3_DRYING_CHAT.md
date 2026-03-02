# W3: DRYING + CHAT (03-16 ~ 03-22)

## M04: DRYING (5 태스크)

### DRY-01: 건조시설 등록
- **백엔드**: `POST /api/drying-facilities`, CRUD 전체
- **DB**: `drying_facilities` 테이블
  ```
  id, owner_id, name, address,
  location(PostGIS POINT),
  capacity_kg, price_per_kg,
  dryer_type (열풍/저온/자연),
  operating_hours, photos(JSON),
  is_active, created_at
  ```
- **권한**: 파트너(시설보유자)만 등록 가능

### DRY-02: 시간대별 슬롯 관리
- **DB**: `drying_slots` 테이블 (facility_id, date, slot_start, slot_end, capacity_remaining_kg, status)
- **백엔드**: `GET /api/drying-facilities/:id/slots?date=`
- **자동생성**: 시설 등록 시 운영시간 기반 슬롯 자동 생성 (7일치)
- **슬롯 상태**: AVAILABLE / PARTIALLY_BOOKED / FULL

### DRY-03: 예약 워크플로
- **백엔드**: `POST /api/drying-reservations`
- **DB**: `drying_reservations` 테이블
  ```
  id, facility_id, farmer_id,
  slot_id, crop_type, quantity_kg,
  desired_date, status,
  created_at, confirmed_at
  ```
- **플로우**: 농가 예약신청 → 시설주 확인/수락 → 확정
- **상태**: PENDING → CONFIRMED → DRYING → COMPLETED / CANCELLED
- **동시성**: 슬롯 잔여용량 체크 (optimistic locking)

### DRY-04: 상태 관리
- **상태 전이**:
  ```
  PENDING → CONFIRMED (시설주 수락)
  CONFIRMED → DRYING (건조 시작)
  DRYING → COMPLETED (건조 완료)
  any → CANCELLED (취소)
  ```
- **API**: `PATCH /api/drying-reservations/:id/status`
- **알림**: 상태 변경 시 양쪽 알림

### DRY-05: 수율/품질 기록
- **백엔드**: `POST /api/drying-reservations/:id/result`
- **DB 필드**: input_kg, output_kg, moisture_before, moisture_after, grade, memo
- **수율 계산**: output_kg / input_kg × 100

---

## M05: CHAT (4 태스크)

### CHAT-01: WebSocket 1:1 채팅
- **서버**: socket.io (Node.js) → 별도 chat-service
- **이벤트**:
  - `join_room` → 채팅방 입장
  - `send_message` → 메시지 전송
  - `receive_message` → 메시지 수신
  - `typing` → 타이핑 표시
- **Flutter**: socket_io_client 패키지

### CHAT-02: 매칭 시 자동 채팅방 생성
- **트리거**: 작업의뢰 MATCHED 또는 건조예약 CONFIRMED
- **DB (MongoDB)**: `chat_rooms` 컬렉션
  ```json
  {
    "room_id", "type": "WORK_ORDER" | "DRYING",
    "reference_id" (work_order_id or reservation_id),
    "participants": [farmer_id, partner_id],
    "created_at"
  }
  ```
- **백엔드**: `GET /api/chat/rooms` (내 채팅방 목록)

### CHAT-03: 메시지 저장/이력
- **DB (MongoDB)**: `messages` 컬렉션
  ```json
  {
    "room_id", "sender_id",
    "content", "type": "text",
    "read_by": [], "created_at"
  }
  ```
- **백엔드**: `GET /api/chat/rooms/:id/messages?page=&limit=`
- **페이지네이션**: 최신순, 20개 단위

### CHAT-04: 안읽음 카운트
- **Redis**: `unread:{user_id}:{room_id}` → 안읽음 수 캐시
- **읽음 처리**: 채팅방 입장 시 해당 방 안읽음 초기화
- **백엔드**: `GET /api/chat/unread-count` → 전체 안읽음 수
- **실시간**: 새 메시지 수신 시 카운트 증가 (socket 이벤트)

---

## W3 완료 기준

- [ ] 건조시설 CRUD + 슬롯 자동생성
- [ ] 예약 신청 → 수락 → 건조 → 완료 플로우
- [ ] 수율/품질 기록 저장
- [ ] WebSocket 1:1 채팅 실시간 동작
- [ ] 매칭/예약 확정 시 자동 채팅방 생성
- [ ] 메시지 이력 조회 + 페이지네이션
- [ ] 안읽음 카운트 실시간 갱신
