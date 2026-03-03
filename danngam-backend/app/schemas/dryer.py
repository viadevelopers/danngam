"""
건조시설(Dryer) 및 건조시설 예약(DryerBooking) Pydantic 스키마

스키마:
- DryerCreate: 건조시설 등록 요청
- DryerUpdate: 건조시설 수정 요청
- DryerResponse: 건조시설 상세 응답
- DryerListResponse: 건조시설 목록 응답
- DryerBookingCreate: 건조시설 예약 요청
- DryerBookingUpdate: 건조시설 예약 상태 변경 요청
- DryerBookingResponse: 건조시설 예약 응답
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from uuid import UUID
from datetime import datetime, date
from app.models.dryer import DryerType, DryerStatus
from app.models.dryer_booking import DryerBookingStatus


class DryerCreate(BaseModel):
    """
    건조시설 등록 요청 스키마

    필드:
    - name: 건조시설 이름
    - description: 설명
    - lat: 위도
    - lng: 경도
    - address: 주소
    - capacity_kg: 처리 가능 용량 (kg)
    - price_per_kg: kg당 가격 (원)
    - dryer_type: 건조 방식
    """
    name: str = Field(..., min_length=1, max_length=200, description="건조시설 이름")
    description: Optional[str] = Field(None, description="설명")
    lat: float = Field(..., ge=-90, le=90, description="위도")
    lng: float = Field(..., ge=-180, le=180, description="경도")
    address: Optional[str] = Field(None, max_length=500, description="주소")
    capacity_kg: int = Field(..., gt=0, description="처리 가능 용량 (kg)")
    price_per_kg: int = Field(..., gt=0, description="kg당 가격 (원)")
    dryer_type: DryerType = Field(..., description="건조 방식")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "name": "나주 열풍건조장",
                    "description": "대용량 열풍 건조 시설, 일일 처리 가능",
                    "lat": 35.0175,
                    "lng": 126.7109,
                    "address": "전남 나주시 금천면",
                    "capacity_kg": 5000,
                    "price_per_kg": 50,
                    "dryer_type": "HOT_AIR"
                }
            ]
        }


class DryerUpdate(BaseModel):
    """
    건조시설 수정 요청 스키마 (PATCH)
    모든 필드 선택 사항 - 전달된 필드만 업데이트
    """
    name: Optional[str] = Field(None, min_length=1, max_length=200, description="건조시설 이름")
    description: Optional[str] = Field(None, description="설명")
    lat: Optional[float] = Field(None, ge=-90, le=90, description="위도")
    lng: Optional[float] = Field(None, ge=-180, le=180, description="경도")
    address: Optional[str] = Field(None, max_length=500, description="주소")
    capacity_kg: Optional[int] = Field(None, gt=0, description="처리 가능 용량 (kg)")
    price_per_kg: Optional[int] = Field(None, gt=0, description="kg당 가격 (원)")
    dryer_type: Optional[DryerType] = Field(None, description="건조 방식")
    status: Optional[DryerStatus] = Field(None, description="운영 상태")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "price_per_kg": 55,
                    "status": "MAINTENANCE"
                }
            ]
        }


class DryerResponse(BaseModel):
    """
    건조시설 상세 응답 스키마
    """
    id: UUID
    owner_id: UUID
    name: str
    description: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    address: Optional[str] = None
    capacity_kg: int
    price_per_kg: int
    dryer_type: DryerType
    status: DryerStatus
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}


class DryerListResponse(BaseModel):
    """
    건조시설 목록 응답 스키마
    """
    items: List[DryerResponse]
    total: int
    skip: int
    limit: int
    has_more: bool


class DryerBookingCreate(BaseModel):
    """
    건조시설 예약 요청 스키마
    """
    quantity_kg: int = Field(..., gt=0, description="예약 수량 (kg)")
    scheduled_date: date = Field(..., description="예약 날짜")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "quantity_kg": 1000,
                    "scheduled_date": "2026-10-15"
                }
            ]
        }


class DryerBookingUpdate(BaseModel):
    """
    건조시설 예약 상태 변경 요청 스키마 (PATCH)
    """
    status: Optional[DryerBookingStatus] = Field(None, description="예약 상태")
    input_kg: Optional[int] = Field(None, gt=0, description="투입량 (kg)")
    output_kg: Optional[int] = Field(None, gt=0, description="산출량 (kg)")
    moisture_before: Optional[float] = Field(None, ge=0, le=100, description="건조 전 수분 (%)")
    moisture_after: Optional[float] = Field(None, ge=0, le=100, description="건조 후 수분 (%)")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "status": "COMPLETED",
                    "input_kg": 1000,
                    "output_kg": 850,
                    "moisture_before": 25.0,
                    "moisture_after": 14.0
                }
            ]
        }


class DryerBookingResponse(BaseModel):
    """
    건조시설 예약 응답 스키마
    """
    id: UUID
    dryer_id: UUID
    farmer_id: UUID
    quantity_kg: int
    scheduled_date: date
    status: DryerBookingStatus
    input_kg: Optional[int] = None
    output_kg: Optional[int] = None
    moisture_before: Optional[float] = None
    moisture_after: Optional[float] = None
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}
