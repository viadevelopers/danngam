# W4: PAYMENT + REVIEW + NOTIFICATION (03-23 ~ 03-29)

## M08: PAYMENT (4 태스크)

> V1 결제 = **계산서 + 계좌입금** (오프라인). 에스크로는 V2.

### PAY-01: 계산서 발행
- **백엔드**: `POST /api/payments/invoice`
- **DB**: `invoices` 테이블
  ```
  id, work_order_id OR drying_reservation_id,
  issuer_id (파트너), recipient_id (농가),
  amount, description,
  status, issued_at
  ```
- **트리거**: 작업 COMPLETED 시 파트너가 계산서 발행
- **상태**: ISSUED → PAID → CONFIRMED

### PAY-02: 계좌입금 확인
- **플로우**: 파트너가 계산서 발행 → 농가가 계좌이체 → 농가가 "입금완료" 버튼 → 파트너가 "입금확인" 버튼
- **API**:
  - `PATCH /api/invoices/:id/mark-paid` (농가)
  - `PATCH /api/invoices/:id/confirm` (파트너)
- **V1**: 수동 확인 방식 (자동 입금확인은 V2)

### PAY-03: 결제내역 조회
- **백엔드**: `GET /api/payments/history?role=&page=&limit=`
- **필터**: 기간, 상태, 유형(작업/건조)
- **집계**: 월별 합계

### PAY-04: 영수증 발급
- **백엔드**: `GET /api/invoices/:id/receipt`
- **내용**: 발행자, 수취인, 금액, 작업내용, 일시
- **V1**: 간이영수증 (텍스트 기반), PDF 영수증은 V2

---

## M07: REVIEW (4 태스크)

### REV-01: 별점 리뷰 작성 (1~5)
- **백엔드**: `POST /api/reviews`
- **DB**: `reviews` 테이블
  ```
  id, work_order_id OR drying_reservation_id,
  reviewer_id, reviewee_id,
  rating (1~5), comment,
  created_at
  ```
- **규칙**: 작업 COMPLETED + 결제 CONFIRMED 후에만 작성 가능
- **양방향**: 농가→파트너, 파트너→농가 각각 작성

### REV-02: 한줄평
- **필드**: comment (최대 200자)
- **금칙어 필터**: V1은 기본 욕설 필터만

### REV-03: 평균 평점 표시
- **백엔드**: `GET /api/users/:id/rating`
- **계산**: AVG(rating), 리뷰 수
- **캐시**: Redis에 평균평점 캐시 (리뷰 작성 시 갱신)
- **표시**: 프로필, 매칭 추천 목록에서 사용

### REV-04: 리뷰 목록 조회
- **백엔드**: `GET /api/users/:id/reviews?page=&limit=`
- **정렬**: 최신순
- **포함**: 리뷰어 이름, 별점, 한줄평, 작업유형, 날짜

---

## M06: NOTIFICATION (4 태스크)

### NOTI-01: 인앱 알림 센터
- **백엔드**: `GET /api/notifications?page=&limit=`
- **DB**: `notifications` 테이블 (id, user_id, type, title, body, data(JSON), is_read, created_at)
- **읽음 처리**: `PATCH /api/notifications/:id/read`
- **전체 읽음**: `PATCH /api/notifications/read-all`

### NOTI-02: FCM 푸시
- **서버**: Firebase Admin SDK → FCM 발송
- **Flutter**: firebase_messaging 패키지
- **토큰 관리**: `device_tokens` 테이블 (user_id, fcm_token, platform, updated_at)
- **발송**: 백그라운드 + 포그라운드 처리

### NOTI-03: 유형별 템플릿
- **알림 유형**:
  | 유형 | 제목 | 트리거 |
  |------|------|--------|
  | NEW_APPLICATION | "새로운 지원이 도착했습니다" | 파트너가 의뢰에 지원 |
  | APPLICATION_ACCEPTED | "지원이 수락되었습니다" | 농가가 수락 |
  | WORK_STARTED | "작업이 시작되었습니다" | 파트너 작업 시작 |
  | WORK_COMPLETED | "작업이 완료되었습니다" | 파트너 작업 완료 |
  | INVOICE_ISSUED | "계산서가 발행되었습니다" | 파트너 계산서 발행 |
  | PAYMENT_CONFIRMED | "입금이 확인되었습니다" | 파트너 입금 확인 |
  | NEW_REVIEW | "새로운 리뷰가 등록되었습니다" | 리뷰 작성 |
  | NEW_MESSAGE | "새 메시지가 도착했습니다" | 채팅 메시지 |
  | DRYING_CONFIRMED | "건조예약이 확정되었습니다" | 시설주 수락 |

### NOTI-04: Redis 안읽음 캐시
- **키**: `notification:unread:{user_id}` → 안읽음 수
- **갱신**: 알림 생성 시 INCR, 읽음 시 DECR
- **API**: `GET /api/notifications/unread-count`

---

## W4 완료 기준

- [ ] 계산서 발행 → 입금완료 → 입금확인 플로우
- [ ] 결제내역 조회 + 월별 집계
- [ ] 양방향 리뷰 작성 (별점 + 한줄평)
- [ ] 평균평점 계산 + 캐시
- [ ] 인앱 알림 목록 + 읽음 처리
- [ ] FCM 푸시 발송 (백그라운드/포그라운드)
- [ ] 유형별 알림 템플릿 9종 동작
