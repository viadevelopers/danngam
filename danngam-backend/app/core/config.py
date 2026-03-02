from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # Database
    DATABASE_URL: str = "postgresql://danngam_user:danngam_password@localhost:5432/danngam"

    # Redis
    REDIS_URL: str = "redis://localhost:6379"

    # API
    API_V1_STR: str = "/api/v1"
    PROJECT_NAME: str = "Danngam API"

    # JWT
    SECRET_KEY: str = "your-secret-key-change-in-production"
    REFRESH_SECRET_KEY: str = "your-refresh-secret-key-change-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 15
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # OTP
    OTP_EXPIRE_SECONDS: int = 180
    OTP_LENGTH: int = 6
    MAX_OTP_ATTEMPTS_PER_HOUR: int = 5

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
