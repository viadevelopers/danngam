from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.redis_client import RedisClient, get_redis
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.schemas.auth import (
    SendOTPRequest, SendOTPResponse,
    VerifyOTPRequest,
    RegisterRequest, LoginRequest, TokenPair,
    RefreshRequest, RoleUpdateRequest,
)
from app.services.auth_service import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/send-otp", status_code=status.HTTP_200_OK)
async def send_otp(
    request: SendOTPRequest,
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    result = service.send_otp(request.phone.strip())
    return success_response(result)


@router.post("/verify-otp", status_code=status.HTTP_200_OK)
async def verify_otp(
    request: VerifyOTPRequest,
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    service.verify_otp(request.phone.strip(), request.otp_code.strip())
    return success_response({"message": "OTP 검증 성공"})


@router.post("/register", status_code=status.HTTP_201_CREATED)
async def register(
    request: RegisterRequest,
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    result = service.register(request)
    return success_response(result)


@router.post("/login", status_code=status.HTTP_200_OK)
async def login(
    request: LoginRequest,
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    result = service.login(request)
    return success_response(result)


@router.post("/refresh", status_code=status.HTTP_200_OK)
async def refresh_token(
    request: RefreshRequest,
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    token_pair = service.refresh_token(request.refresh_token)
    return success_response(token_pair)


@router.post("/logout", status_code=status.HTTP_200_OK)
async def logout(
    current_user: User = Depends(get_current_active_user),
):
    return success_response({"message": "로그아웃되었습니다"})


@router.patch("/role", status_code=status.HTTP_200_OK)
async def change_role(
    request: RoleUpdateRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
    redis: RedisClient = Depends(get_redis),
):
    service = AuthService(db=db, redis=redis)
    user_read = service.change_role(current_user.id, request.role)
    return success_response(user_read.model_dump())
