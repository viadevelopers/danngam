"""
사용자(User) Pydantic 스키마

스키마:
- UserBase: 공통 사용자 필드
- UserRead: 사용자 상세 응답
- UserUpdate: 사용자 정보 수정 요청
- UserProfile: 프로필 페이지용 응답 (통계 포함)
"""

from pydantic import BaseModel, Field
from typing import Optional
from uuid import UUID
from datetime import datetime
from app.models.user import UserRole


class UserBase(BaseModel):
    """
    사용자 공통 필드 스키마

    필드:
    - name: 사용자 이름
    - bio: 자기소개
    - address: 주소
    - profile_image_url: 프로필 이미지 URL
    """
    name: str
    bio: Optional[str] = None
    address: Optional[str] = None
    profile_image_url: Optional[str] = None


class UserRead(UserBase):
    """
    사용자 상세 응답 스키마

    필드:
    - id: UUID
    - phone: 전화번호
    - rating: 평균 평점
    - review_count: 리뷰 개수
    - role: 사용자 역할
    - is_active: 계정 활성화 여부
    - created_at: 가입 시간
    """
    id: UUID
    phone: str
    rating: float
    review_count: int
    role: UserRole
    is_active: bool
    created_at: datetime

    model_config = {"from_attributes": True}


class UserUpdate(BaseModel):
    """
    사용자 정보 수정 요청 스키마 (PATCH)
    모든 필드 선택 사항 — 전달된 필드만 업데이트

    필드:
    - name: 사용자 이름
    - bio: 자기소개
    - address: 주소
    """
    name: Optional[str] = Field(None, min_length=1, max_length=100, description="사용자 이름")
    bio: Optional[str] = Field(None, description="자기소개")
    address: Optional[str] = Field(None, description="주소")

    class Config:
        examples = [
            {
                "name": "홍길동",
                "bio": "전라남도에서 벼농사를 짓고 있습니다.",
                "address": "전라남도 나주시"
            }
        ]


class UserProfile(UserRead):
    """
    사용자 프로필 응답 스키마 (통계 포함)

    필드: UserRead 전체 + 아래 추가
    - farmland_count: 등록 농지 수
    - equipment_count: 등록 장비 수
    """
    farmland_count: int = 0
    equipment_count: int = 0
