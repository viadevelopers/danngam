# M09: ADMIN 관리자 대시보드 (W4)

> V1 = 웹 기반 기본 관리 도구. React 또는 Express 템플릿.

## ADMIN (4 태스크)

### ADM-01: 회원 목록/검색/상세
- **API**: `GET /api/admin/users?search=&role=&status=&page=`
- **검색**: 이름, 전화번호, 역할 필터
- **상세**: `GET /api/admin/users/:id` → 프로필, 농지, 장비, 거래이력, 리뷰
- **권한**: ADMIN 역할만 접근 (JWT role 체크)

### ADM-02: 회원 정지/해제
- **API**: `PATCH /api/admin/users/:id/suspend` / `unsuspend`
- **DB**: users.status = ACTIVE / SUSPENDED
- **효과**: 정지된 사용자 → 로그인 차단, 진행중 의뢰 일시중지
- **로그**: `admin_logs` 테이블 (admin_id, action, target_id, reason, created_at)

### ADM-03: 거래 모니터링
- **API**: `GET /api/admin/transactions?status=&type=&date_from=&date_to=`
- **대시보드 지표**:
  - 일/주/월별 거래 건수
  - 총 거래액 (GMV)
  - 매칭 성공률
  - 평균 매칭 소요시간
- **상세**: 개별 거래 → 의뢰정보, 매칭정보, 결제정보, 리뷰

### ADM-04: CS 인입 현황
- **V1**: 기본 문의 접수/관리
- **API**: `GET /api/admin/inquiries`, `PATCH /api/admin/inquiries/:id`
- **DB**: `inquiries` 테이블 (id, user_id, type, subject, content, status, admin_note, created_at)
- **상태**: OPEN → IN_PROGRESS → RESOLVED / CLOSED

---

## 완료 기준

- [ ] 관리자 인증 (ADMIN 역할 JWT)
- [ ] 회원 검색/상세 조회
- [ ] 회원 정지/해제 + 로그 기록
- [ ] 거래 모니터링 (건수, GMV, 매칭률)
- [ ] CS 문의 접수/처리
