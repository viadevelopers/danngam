# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## Project Overview

**DANGAM (단감)** — 농작업·농기계 매칭 플랫폼 (agricultural work & machinery matching platform)

Two separate codebases in this repo:
- `danngam-backend/` — FastAPI (Python) backend
- `danngam_app/` — Flutter (Dart) mobile app

---

## Backend (danngam-backend/)

**Tech stack**: FastAPI, SQLAlchemy 2.0, PostgreSQL + PostGIS, Pydantic v2, python-jose (JWT), pytest

### Commands

```bash
# Setup (virtualenv recommended)
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt

# Local dev (Docker preferred)
docker-compose up -d                                          # starts postgres + pgadmin + fastapi
python -m uvicorn app.main:app --reload --port 8000          # or run directly

# API docs available at http://localhost:8000/docs

# Tests
pytest tests/
pytest tests/test_auth_basic.py                              # single test file
```

### Backend Structure

```
danngam-backend/
├── app/
│   ├── main.py          # FastAPI app + router registration
│   ├── config.py        # Settings via pydantic-settings
│   ├── database.py      # SQLAlchemy engine + session
│   ├── models/          # SQLAlchemy ORM models (user, equipment, booking, chat, review…)
│   ├── schemas/         # Pydantic request/response schemas
│   ├── routers/         # API route handlers (currently: auth.py)
│   └── utils/           # Shared utilities
├── tests/               # pytest tests
├── docker-compose.yml   # PostgreSQL/PostGIS + PgAdmin + FastAPI
├── Dockerfile
└── requirements.txt
```

**Data flow**: `router → schema validation (Pydantic) → service/business logic → SQLAlchemy model → DB`

**Key rules**:
- Always use parameterized SQLAlchemy queries — never raw string interpolation
- Raise `HTTPException` with appropriate status codes from routers
- Use `pydantic-settings` for all configuration (never hardcode secrets)
- Router prefix: `/api/v1` (set in `config.py` as `API_V1_STR`)

---

## Mobile (danngam_app/)

**Tech stack**: Flutter/Dart, Provider 6.0 (state management), go_router 12.0 (navigation), `http` package (API calls), shared_preferences (local storage), Freezed + json_serializable (models)

### Commands

```bash
# Install dependencies
flutter pub get

# Code generation (after modifying Freezed models)
dart run build_runner build --delete-conflicting-outputs

# Run app
flutter run
flutter run -d <device_id>

# Lint & analyze
flutter analyze

# Tests
flutter test
flutter test test/path/to/test.dart    # single test file

# Build
flutter build apk
flutter build ios
```

### Flutter Structure

```
danngam_app/lib/
├── main.dart
├── config/              # App configuration (API base URLs, etc.)
├── modules/             # Feature modules
│   └── auth/
│       ├── screens/     # SplashScreen, OnboardingScreen, SocialLoginScreen, PhoneOtpScreen
│       ├── services/    # AuthService (API calls)
│       ├── providers/   # AuthProvider (Provider state management)
│       └── models/      # Data models (Freezed)
├── routes/              # go_router route configuration
└── shared/
    ├── widgets/         # Shared UI components
    ├── utils/           # Shared utilities
    └── constants/       # App-wide constants
```

**Key rules**:
- State management: use **Provider** (`ChangeNotifier` + `Consumer`/`context.watch`) — never `setState` for business logic
- Navigation: use **go_router** — never `Navigator.push` directly
- HTTP: use the `http` package — all API calls go through `AuthService` or equivalent service classes
- Token storage: `shared_preferences`
- Async: always `async/await` — never `.then()` chains
- File naming: `snake_case` for all Dart files (e.g., `auth_service.dart`, `login_screen.dart`)
- API base URL config: `lib/config/` (use `flutter_dotenv` for env-specific values)

**Local API base URLs**:
```dart
// Android emulator
const String apiBase = 'http://10.0.2.2:8000/api/v1';
// iOS simulator
const String apiBase = 'http://localhost:8000/api/v1';
```

---

## Documentation

Current docs live in `docs/`:
- `docs/DEVELOPMENT_CONVENTION.md` — code style, naming conventions, import ordering
- `docs/TODO/` — development roadmap by sprint week:
  - `00_구현_개요.md` — overall implementation overview
  - `01_W1_AUTH_USER.md` — auth & user features
  - `02_W2_MATCHING.md` — matching features
  - `03_W3_DRYING_CHAT.md` — drying & chat features
  - `04_W4_PAYMENT_REVIEW_NOTI.md` — payment, review, notifications
  - `05_APP_SCREENS.md` — app screen specifications
  - `06_ADMIN.md` — admin features
  - `07_통합테스트.md` — integration testing plan

Also see: `FLUTTER_SPRINT_PLAN.md` (Sprint F-1 detail), `REPOSITORY_SETUP.md` (repo structure reference)

---

## Commit Convention

Conventional Commits format:

```
feat(auth): add phone OTP verification endpoint
fix(equipment): correct pagination offset calculation
docs: update API base URL in setup guide
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`

---

## Do Not Auto-Decide

Always ask before:
- Changing DB schema (SQLAlchemy models in `app/models/`)
- Changing API endpoints or response shapes
- Deleting files
- Modifying deployment config (`docker-compose.yml`, `Dockerfile`)
