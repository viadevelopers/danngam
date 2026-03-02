# W1: 인프라 + AUTH + USER (03-02 ~ 03-08)

## 인프라 셋업

### INFRA-01: 프로젝트 초기화
- [ ] Flutter 프로젝트 생성 (Riverpod 2.0 + go_router + dio + retrofit)
- [ ] Node.js + Express 프로젝트 생성 (모노레포 or 멀티레포 결정)
- [ ] PostgreSQL + PostGIS 스키마 초기화
- [ ] MongoDB 채팅 컬렉션 설계
- [ ] Redis 연결 설정
- [ ] Docker Compose (로컬 개발환경)

### INFRA-02: 공통 모듈
- [ ] JWT 미들웨어 (Express)
- [ ] 에러 핸들링 미들웨어
- [ ] 요청 검증 (joi / express-validator)
- [ ] 로깅 (winston)
- [ ] API 응답 포맷 통일 `{ success, data, error, meta }`
- [ ] Flutter: dio 인터셉터 (토큰 자동 갱신)
- [ ] Flutter: Riverpod 공통 Provider 구조

---

## M01: AUTH (5 태스크)

### AUTH-01: SMS 인증 API
- **백엔드**: `POST /api/auth/send-code` → CoolSMS/Twilio 연동
- **백엔드**: `POST /api/auth/verify-code` → 인증번호 검증 (Redis TTL 3분)
- **DB**: `verification_codes` 테이블 (phone, code, expires_at, verified)

### AUTH-02: JWT 토큰 발급/갱신
- **백엔드**: Access Token (15분) + Refresh Token (7일)
- **백엔드**: `POST /api/auth/refresh` → 토큰 갱신
- **DB**: `refresh_tokens` 테이블 (user_id, token, expires_at)

### AUTH-03: 회원가입
- **백엔드**: `POST /api/auth/register`
- **입력**: 전화번호(인증완료), 이름, 비밀번호
- **DB**: `users` 테이블 (id, phone, name, password_hash, role, created_at)
- **역할**: FARMER / PARTNER / BOTH (기본 FARMER)

### AUTH-04: 로그인/로그아웃
- **백엔드**: `POST /api/auth/login` (전화번호 + 비밀번호)
- **백엔드**: `POST /api/auth/logout` (Refresh Token 삭제)
- **Flutter**: 토큰 → hive 로컬 저장

### AUTH-05: 역할 선택/전환
- **백엔드**: `PATCH /api/auth/role` → 역할 전환 (FARMER ↔ PARTNER)
- **Flutter**: 역할에 따라 홈 화면 분기
- **비즈니스룰**: BOTH 역할은 양쪽 모두 접근 가능

---

## M02: USER (4 태스크)

### USER-01: 프로필 조회/수정
- **백엔드**: `GET /api/users/me`, `PATCH /api/users/me`
- **필드**: 이름, 전화번호, 프로필사진(S3), 소개글, 주소
- **S3**: 프로필 이미지 업로드 → CloudFront URL 반환

### USER-02: 농지 등록 (위치/면적/작물)
- **백엔드**: `POST /api/farmlands`, `GET /api/farmlands`, `PATCH /api/farmlands/:id`, `DELETE /api/farmlands/:id`
- **DB**: `farmlands` 테이블 (id, user_id, name, address, location(PostGIS POINT), area_pyeong, crop_type, memo)
- **PostGIS**: `ST_SetSRID(ST_MakePoint(lng, lat), 4326)`
- **작물유형**: 벼, 밀, 콩, 옥수수, 채소류, 과수류, 기타

### USER-03: 장비 등록 (모델/사진/가격/가동범위)
- **백엔드**: `POST /api/equipment`, `GET /api/equipment`, `PATCH /api/equipment/:id`, `DELETE /api/equipment/:id`
- **DB**: `equipment` 테이블 (id, user_id, category, model_name, photos(JSON), price_per_hour, operating_radius_km, description)
- **카테고리** (6종):
  - CAT-EQ01: 트랙터/경운 장비
  - CAT-EQ02: 파종/이식 장비
  - CAT-EQ03: 방제/시비 장비
  - CAT-EQ04: 재배관리 장비
  - CAT-EQ05: 수확/운반 장비
  - CAT-EQ06: 건조/저장 장비
- **S3**: 장비 사진 복수 업로드 (최대 5장)

### USER-04: PostGIS 좌표 저장/조회
- **DB**: 농지·장비 모두 PostGIS 좌표 인덱스
- **백엔드**: 반경 검색 API `GET /api/geo/nearby?lat=&lng=&radius_km=`
- **인덱스**: `CREATE INDEX idx_farmlands_location ON farmlands USING GIST(location)`

---

## W1 완료 기준

- [ ] SMS 인증 → 회원가입 → 로그인 플로우 동작
- [ ] JWT 토큰 발급/갱신/로그아웃 정상
- [ ] 역할 전환 (농가 ↔ 파트너)
- [ ] 프로필 CRUD + 이미지 업로드
- [ ] 농지 CRUD + 지도 좌표 저장
- [ ] 장비 CRUD + 사진 업로드
- [ ] PostGIS 반경 검색 동작 확인
