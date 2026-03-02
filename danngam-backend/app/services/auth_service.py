import random
from sqlalchemy.orm import Session
from app.models.user import User, UserRole
from app.schemas.auth import RegisterRequest, LoginRequest, TokenPair
from app.schemas.user import UserRead
from app.core.security import (
    hash_password,
    verify_password,
    create_access_token,
    create_refresh_token,
    decode_token,
)
from app.core.redis_client import RedisClient
from app.core.config import settings
from app.core.exceptions import (
    ConflictError,
    UnauthorizedError,
    NotFoundError,
    RateLimitError,
    ValidationError,
)
from app.repositories.user_repository import UserRepository


class AuthService:
    def __init__(self, db: Session, redis: RedisClient):
        self._user_repo = UserRepository(db)
        self._redis = redis
        self._db = db

    def send_otp(self, phone: str) -> dict:
        """Generate and store OTP. Returns message, otp_id (dev only), and expires_in."""
        if self._redis.is_rate_limited(phone, limit=settings.MAX_OTP_ATTEMPTS_PER_HOUR):
            raise RateLimitError("1시간에 5회 이상 요청할 수 없습니다")

        otp_code = "".join([str(random.randint(0, 9)) for _ in range(settings.OTP_LENGTH)])
        self._redis.save_otp(phone, otp_code, ttl=settings.OTP_EXPIRE_SECONDS)
        self._redis.increment_rate_limit(phone)

        # In production, integrate SMS gateway here.
        # For development, otp_id is returned directly.
        ttl = self._redis.get_otp_ttl(phone)
        return {"message": "OTP가 발송되었습니다", "otp_id": otp_code, "expires_in": ttl}

    def verify_otp(self, phone: str, code: str) -> bool:
        """Verify OTP code. Raises ValidationError on failure."""
        if not self._redis.verify_otp(phone, code):
            raise ValidationError("OTP 코드가 올바르지 않거나 만료되었습니다")
        return True

    def register(self, request: RegisterRequest) -> dict:
        """Register new user and return TokenPair + UserRead."""
        existing = self._user_repo.get_by_phone(request.phone)
        if existing:
            raise ConflictError("이미 가입된 전화번호입니다")

        user = User(
            phone=request.phone,
            name=request.name,
            role=request.role,
            password_hash=hash_password(request.password) if request.password else None,
            is_active=True,
        )
        self._user_repo.create(user)

        tokens = self._issue_tokens(user)
        return {
            "user": UserRead.model_validate(user),
            "tokens": tokens,
        }

    def login(self, request: LoginRequest) -> dict:
        """Authenticate with phone+password and return TokenPair + UserRead."""
        user = self._user_repo.get_by_phone(request.phone)
        if not user:
            raise UnauthorizedError("전화번호 또는 비밀번호가 올바르지 않습니다")
        if not user.password_hash:
            raise UnauthorizedError("비밀번호 로그인이 설정되지 않은 계정입니다")
        if not verify_password(request.password, user.password_hash):
            raise UnauthorizedError("전화번호 또는 비밀번호가 올바르지 않습니다")
        if not user.is_active:
            raise UnauthorizedError("비활성화된 계정입니다")

        tokens = self._issue_tokens(user)
        return {
            "user": UserRead.model_validate(user),
            "tokens": tokens,
        }

    def refresh_token(self, refresh_token: str) -> TokenPair:
        """Verify refresh token and issue a new token pair."""
        try:
            payload = decode_token(refresh_token, settings.REFRESH_SECRET_KEY)
            if payload.get("type") != "refresh":
                raise UnauthorizedError("유효하지 않은 리프레시 토큰입니다")
            user_id = payload.get("sub")
            user = self._user_repo.get(user_id)
            if not user or not user.is_active:
                raise UnauthorizedError("사용자를 찾을 수 없습니다")
        except UnauthorizedError:
            raise
        except Exception:
            raise UnauthorizedError("리프레시 토큰이 만료되었거나 유효하지 않습니다")

        return self._issue_tokens(user)

    def change_role(self, user_id, new_role: UserRole) -> UserRead:
        """Change the role of an existing user."""
        user = self._user_repo.get(user_id)
        if not user:
            raise NotFoundError("사용자를 찾을 수 없습니다")
        user.role = new_role
        self._user_repo.update(user)
        return UserRead.model_validate(user)

    # ------------------------------------------------------------------
    # Internal helpers
    # ------------------------------------------------------------------

    def _issue_tokens(self, user: User) -> TokenPair:
        data = {"sub": str(user.id), "phone": user.phone}
        access_token = create_access_token(data)
        refresh_token = create_refresh_token(data)
        return TokenPair(
            access_token=access_token,
            refresh_token=refresh_token,
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        )
