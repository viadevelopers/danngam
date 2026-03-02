"""
농지(Farmland) Pydantic 스키마

스키마:
- FarmlandCreate: 농지 등록 요청
- FarmlandUpdate: 농지 수정 요청
- FarmlandRead: 농지 상세 응답
- FarmlandList: 농지 목록 응답 (경량)
"""

from pydantic import BaseModel, Field
from typing import Optional
from uuid import UUID
from datetime import datetime
from app.models.farmland import CropType


class FarmlandCreate(BaseModel):
    """
    농지 등록 요청 스키마

    필드:
    - name: 농지 이름/별칭
    - address: 농지 주소
    - lat: 위도
    - lng: 경도
    - area_pyeong: 면적 (평 단위)
    - crop_type: 작물 유형
    - memo: 메모 (선택사항)
    """
    name: str = Field(..., min_length=1, max_length=200, description="농지 이름/별칭")
    address: str = Field(..., min_length=1, max_length=500, description="농지 주소")
    lat: float = Field(..., ge=-90, le=90, description="위도")
    lng: float = Field(..., ge=-180, le=180, description="경도")
    area_pyeong: float = Field(..., gt=0, description="면적 (평 단위)")
    crop_type: CropType = Field(default=CropType.OTHER, description="작물 유형")
    memo: Optional[str] = Field(None, description="메모")

    class Config:
        examples = [
            {
                "name": "나주 본논",
                "address": "전라남도 나주시 금천면",
                "lat": 35.0175,
                "lng": 126.7109,
                "area_pyeong": 1500.0,
                "crop_type": "RICE",
                "memo": "관개 시설 완비"
            }
        ]


class FarmlandUpdate(BaseModel):
    """
    농지 수정 요청 스키마 (PATCH)
    모든 필드 선택 사항 — 전달된 필드만 업데이트

    필드:
    - name: 농지 이름/별칭
    - address: 농지 주소
    - lat: 위도
    - lng: 경도
    - area_pyeong: 면적 (평 단위)
    - crop_type: 작물 유형
    - memo: 메모
    """
    name: Optional[str] = Field(None, min_length=1, max_length=200, description="농지 이름/별칭")
    address: Optional[str] = Field(None, min_length=1, max_length=500, description="농지 주소")
    lat: Optional[float] = Field(None, ge=-90, le=90, description="위도")
    lng: Optional[float] = Field(None, ge=-180, le=180, description="경도")
    area_pyeong: Optional[float] = Field(None, gt=0, description="면적 (평 단위)")
    crop_type: Optional[CropType] = Field(None, description="작물 유형")
    memo: Optional[str] = Field(None, description="메모")

    class Config:
        examples = [
            {
                "area_pyeong": 1800.0,
                "crop_type": "WHEAT",
                "memo": "올해부터 밀 재배로 전환"
            }
        ]


class FarmlandRead(BaseModel):
    """
    농지 상세 응답 스키마

    필드:
    - id: UUID
    - user_id: 소유자 UUID
    - name: 농지 이름/별칭
    - address: 농지 주소
    - lat: 위도 (GIS에서 추출, 없으면 null)
    - lng: 경도 (GIS에서 추출, 없으면 null)
    - area_pyeong: 면적 (평 단위)
    - crop_type: 작물 유형
    - memo: 메모
    - created_at: 생성 시간
    """
    id: UUID
    user_id: UUID
    name: str
    address: str
    lat: Optional[float] = None
    lng: Optional[float] = None
    area_pyeong: float
    crop_type: CropType
    memo: Optional[str] = None
    created_at: datetime

    model_config = {"from_attributes": True}


class FarmlandList(BaseModel):
    """
    농지 목록 응답 스키마 (경량 — 목록 조회 전용)

    필드:
    - id: UUID
    - name: 농지 이름/별칭
    - address: 농지 주소
    - area_pyeong: 면적 (평 단위)
    - crop_type: 작물 유형
    - created_at: 생성 시간
    """
    id: UUID
    name: str
    address: str
    area_pyeong: float
    crop_type: CropType
    created_at: datetime

    model_config = {"from_attributes": True}
