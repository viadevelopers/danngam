import redis
from typing import Optional

from app.core.config import settings


class RedisClient:
    def __init__(self, url: str):
        self._client = redis.from_url(url, decode_responses=True)

    # OTP methods
    def save_otp(self, phone: str, code: str, ttl: int = 180) -> None:
        key = f"otp:{phone}"
        self._client.setex(key, ttl, code)

    def verify_otp(self, phone: str, code: str) -> bool:
        key = f"otp:{phone}"
        stored = self._client.get(key)
        if stored == code:
            self._client.delete(key)
            return True
        return False

    def delete_otp(self, phone: str) -> None:
        self._client.delete(f"otp:{phone}")

    def get_otp(self, phone: str) -> Optional[str]:
        return self._client.get(f"otp:{phone}")

    def get_otp_ttl(self, phone: str) -> int:
        ttl = self._client.ttl(f"otp:{phone}")
        return max(0, ttl)

    # Rate limiting methods
    def is_rate_limited(self, phone: str, limit: int = 5) -> bool:
        key = f"rate_limit:{phone}"
        count = self._client.get(key)
        if count is None:
            return False
        return int(count) >= limit

    def increment_rate_limit(self, phone: str, window_seconds: int = 3600) -> None:
        key = f"rate_limit:{phone}"
        pipe = self._client.pipeline()
        pipe.incr(key)
        pipe.expire(key, window_seconds)
        pipe.execute()

    def ping(self) -> bool:
        try:
            return self._client.ping()
        except Exception:
            return False


# Singleton instance
_redis_client: Optional[RedisClient] = None


def get_redis_client() -> RedisClient:
    global _redis_client
    if _redis_client is None:
        _redis_client = RedisClient(settings.REDIS_URL)
    return _redis_client


def get_redis() -> RedisClient:
    """FastAPI dependency"""
    return get_redis_client()
