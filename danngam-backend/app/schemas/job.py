"""
작업 의뢰(Job) 및 지원(JobApply) Pydantic 스키마

스키마:
- JobCreate: 작업 의뢰 등록 요청
- JobUpdate: 작업 의뢰 수정 요청
- JobResponse: 작업 의뢰 상세 응답
- JobListResponse: 작업 의뢰 목록 응답
- JobApplyCreate: 작업 지원 요청
- JobApplyResponse: 작업 지원 응답
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from uuid import UUID
from datetime import datetime, date
from app.models.job import JobCategory, JobStatus
from app.models.job_apply import JobApplyStatus


class JobCreate(BaseModel):
    """
    작업 의뢰 등록 요청 스키마

    필드:
    - category: 작업 카테고리
    - subcategory: 세부 항목
    - title: 작업 제목
    - description: 작업 설명
    - lat: 위도
    - lng: 경도
    - address: 주소
    - budget: 예산 (원)
    - scheduled_date: 예정일
    - scheduled_time: 예정 시간
    """
    category: JobCategory = Field(..., description="작업 카테고리")
    subcategory: Optional[str] = Field(None, max_length=200, description="세부 항목")
    title: str = Field(..., min_length=1, max_length=300, description="작업 제목")
    description: Optional[str] = Field(None, description="작업 설명")
    lat: float = Field(..., ge=-90, le=90, description="위도")
    lng: float = Field(..., ge=-180, le=180, description="경도")
    address: Optional[str] = Field(None, max_length=500, description="주소")
    budget: Optional[int] = Field(None, gt=0, description="예산 (원)")
    scheduled_date: Optional[date] = Field(None, description="예정일")
    scheduled_time: Optional[str] = Field(None, max_length=50, description="예정 시간")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "category": "HARVESTING",
                    "subcategory": "벼 수확",
                    "title": "논 2000평 벼 수확 요청",
                    "description": "10월 중 벼 수확 작업이 필요합니다.",
                    "lat": 35.0175,
                    "lng": 126.7109,
                    "address": "전남 나주시 금천면",
                    "budget": 500000,
                    "scheduled_date": "2026-10-15",
                    "scheduled_time": "오전 9시"
                }
            ]
        }


class JobUpdate(BaseModel):
    """
    작업 의뢰 수정 요청 스키마 (PATCH)
    모든 필드 선택 사항 - 전달된 필드만 업데이트
    """
    category: Optional[JobCategory] = Field(None, description="작업 카테고리")
    subcategory: Optional[str] = Field(None, max_length=200, description="세부 항목")
    title: Optional[str] = Field(None, min_length=1, max_length=300, description="작업 제목")
    description: Optional[str] = Field(None, description="작업 설명")
    lat: Optional[float] = Field(None, ge=-90, le=90, description="위도")
    lng: Optional[float] = Field(None, ge=-180, le=180, description="경도")
    address: Optional[str] = Field(None, max_length=500, description="주소")
    budget: Optional[int] = Field(None, gt=0, description="예산 (원)")
    scheduled_date: Optional[date] = Field(None, description="예정일")
    scheduled_time: Optional[str] = Field(None, max_length=50, description="예정 시간")
    status: Optional[JobStatus] = Field(None, description="작업 상태")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "budget": 600000,
                    "scheduled_date": "2026-10-20"
                }
            ]
        }


class JobResponse(BaseModel):
    """
    작업 의뢰 상세 응답 스키마
    """
    id: UUID
    user_id: UUID
    category: JobCategory
    subcategory: Optional[str] = None
    title: str
    description: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    address: Optional[str] = None
    budget: Optional[int] = None
    status: JobStatus
    scheduled_date: Optional[date] = None
    scheduled_time: Optional[str] = None
    matched_partner_id: Optional[UUID] = None
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}


class JobListResponse(BaseModel):
    """
    작업 의뢰 목록 응답 스키마
    """
    items: List[JobResponse]
    total: int
    skip: int
    limit: int
    has_more: bool


class JobApplyCreate(BaseModel):
    """
    작업 지원 요청 스키마
    """
    message: Optional[str] = Field(None, description="지원 메시지")
    proposed_price: Optional[int] = Field(None, gt=0, description="제안 가격 (원)")

    class Config:
        json_schema_extra = {
            "examples": [
                {
                    "message": "수확 전문입니다. 콤바인 보유하고 있습니다.",
                    "proposed_price": 450000
                }
            ]
        }


class JobApplyResponse(BaseModel):
    """
    작업 지원 응답 스키마
    """
    id: UUID
    job_id: UUID
    partner_id: UUID
    message: Optional[str] = None
    proposed_price: Optional[int] = None
    status: JobApplyStatus
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}
