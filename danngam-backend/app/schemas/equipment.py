"""
장비(Equipment) Pydantic 스키마

스키마:
- EquipmentCreate: 장비 등록 요청
- EquipmentUpdate: 장비 수정 요청
- EquipmentImageRead: 장비 이미지 응답
- EquipmentRead: 장비 상세 응답 (이미지 포함)
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from uuid import UUID
from datetime import datetime
from app.models.equipment import EquipmentStatus


class EquipmentCreate(BaseModel):
    """
    장비 등록 요청 스키마

    필드:
    - name: 장비 이름
    - category: 장비 카테고리 (예: "트랙터", "이앙기")
    - description: 장비 설명
    - price_per_hour: 시간당 가격
    - lat: 위도
    - lng: 경도
    - operating_radius_km: 운행 가능 반경 (km, 기본 30km)
    """
    name: str = Field(..., min_length=1, max_length=200, description="장비 이름")
    category: str = Field(..., min_length=1, max_length=100, description="장비 카테고리")
    description: Optional[str] = Field(None, description="장비 설명")
    price_per_hour: float = Field(..., gt=0, description="시간당 가격 (원)")
    lat: float = Field(..., ge=-90, le=90, description="위도")
    lng: float = Field(..., ge=-180, le=180, description="경도")
    operating_radius_km: float = Field(default=30.0, gt=0, description="운행 가능 반경 (km)")

    class Config:
        examples = [
            {
                "name": "대동 트랙터 55마력",
                "category": "트랙터",
                "description": "55마력 4WD 트랙터, 로타리/쟁기 작업 가능",
                "price_per_hour": 50000.0,
                "lat": 35.0175,
                "lng": 126.7109,
                "operating_radius_km": 30.0
            }
        ]


class EquipmentUpdate(BaseModel):
    """
    장비 수정 요청 스키마 (PATCH)
    모든 필드 선택 사항 — 전달된 필드만 업데이트

    필드:
    - name: 장비 이름
    - category: 장비 카테고리
    - description: 장비 설명
    - price_per_hour: 시간당 가격
    - lat: 위도
    - lng: 경도
    - operating_radius_km: 운행 가능 반경 (km)
    - status: 장비 상태
    """
    name: Optional[str] = Field(None, min_length=1, max_length=200, description="장비 이름")
    category: Optional[str] = Field(None, min_length=1, max_length=100, description="장비 카테고리")
    description: Optional[str] = Field(None, description="장비 설명")
    price_per_hour: Optional[float] = Field(None, gt=0, description="시간당 가격 (원)")
    lat: Optional[float] = Field(None, ge=-90, le=90, description="위도")
    lng: Optional[float] = Field(None, ge=-180, le=180, description="경도")
    operating_radius_km: Optional[float] = Field(None, gt=0, description="운행 가능 반경 (km)")
    status: Optional[EquipmentStatus] = Field(None, description="장비 상태")

    class Config:
        examples = [
            {
                "price_per_hour": 55000.0,
                "status": "MAINTENANCE"
            }
        ]


class EquipmentImageRead(BaseModel):
    """
    장비 이미지 응답 스키마

    필드:
    - id: UUID
    - image_url: 이미지 URL
    - display_order: 표시 순서
    """
    id: UUID
    image_url: str
    display_order: int

    model_config = {"from_attributes": True}


class EquipmentRead(BaseModel):
    """
    장비 상세 응답 스키마 (이미지 목록 포함)

    필드:
    - id: UUID
    - supplier_id: 공급자 UUID
    - name: 장비 이름
    - category: 장비 카테고리
    - description: 장비 설명
    - price_per_hour: 시간당 가격
    - lat: 위도 (GIS에서 추출, 없으면 null)
    - lng: 경도 (GIS에서 추출, 없으면 null)
    - operating_radius_km: 운행 가능 반경 (km)
    - status: 장비 상태
    - average_rating: 평균 평점
    - review_count: 리뷰 개수
    - images: 이미지 목록
    - created_at: 생성 시간
    """
    id: UUID
    supplier_id: UUID
    name: str
    category: str
    description: Optional[str] = None
    price_per_hour: float
    lat: Optional[float] = None
    lng: Optional[float] = None
    operating_radius_km: float = 30.0
    status: EquipmentStatus
    average_rating: float
    review_count: int
    images: List[EquipmentImageRead] = []
    created_at: datetime

    model_config = {"from_attributes": True}
