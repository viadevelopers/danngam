from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.schemas.user import UserUpdate
from app.services.user_service import UserService

router = APIRouter(prefix="/users", tags=["users"])


@router.get("/me", status_code=status.HTTP_200_OK)
async def get_my_profile(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = UserService(db=db)
    profile = service.get_profile(current_user.id)
    return success_response(profile.model_dump())


@router.patch("/me", status_code=status.HTTP_200_OK)
async def update_my_profile(
    request: UserUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = UserService(db=db)
    user_read = service.update_profile(current_user.id, request)
    return success_response(user_read.model_dump())


@router.post("/me/profile-image", status_code=status.HTTP_200_OK)
async def update_profile_image(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    # V1: placeholder - returns current profile
    service = UserService(db=db)
    profile = service.get_profile(current_user.id)
    return success_response({"message": "프로필 이미지 업로드 기능은 준비 중입니다", "profile": profile.model_dump()})
