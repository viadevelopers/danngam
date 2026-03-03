"""
작업 의뢰(Job) 모델

필드:
- id: UUID (기본 키)
- user_id: 의뢰한 농가 UUID (Foreign Key)
- category: 작업 카테고리 (TILLAGE, HARVESTING, SPRAYING, DRYING, TRANSPORTATION, CROP_MANAGEMENT)
- subcategory: 세부 항목
- title: 작업 제목
- description: 작업 설명
- location: GIS 위치 정보 (위도/경도)
- address: 주소
- budget: 예산 (원)
- status: 작업 상태 (OPEN, MATCHED, IN_PROGRESS, DONE, CANCELLED)
- scheduled_date: 예정일
- scheduled_time: 예정 시간 (선택)
- matched_partner_id: 매칭된 파트너 UUID (선택)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, String, Integer, Enum, Text, Date, ForeignKey, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from geoalchemy2 import Geometry
from enum import Enum as PyEnum
from app.models.base import BaseModel


class JobCategory(str, PyEnum):
    """작업 카테고리"""
    TILLAGE = "TILLAGE"                    # 경운/정지
    HARVESTING = "HARVESTING"              # 수확
    SPRAYING = "SPRAYING"                  # 방제
    DRYING = "DRYING"                      # 건조
    TRANSPORTATION = "TRANSPORTATION"      # 운송
    CROP_MANAGEMENT = "CROP_MANAGEMENT"    # 작물 관리


class JobStatus(str, PyEnum):
    """작업 상태"""
    OPEN = "OPEN"                # 공개 (지원 가능)
    MATCHED = "MATCHED"          # 매칭 완료
    IN_PROGRESS = "IN_PROGRESS"  # 진행 중
    DONE = "DONE"                # 완료
    CANCELLED = "CANCELLED"      # 취소


class Job(BaseModel):
    """
    작업 의뢰 테이블
    """
    __tablename__ = "jobs"

    # 의뢰자 정보 (Foreign Key)
    user_id = Column(UUID(as_uuid=True), ForeignKey('users.id'), nullable=False, index=True)

    # 작업 정보
    category = Column(Enum(JobCategory), nullable=False, index=True)
    subcategory = Column(String(200), nullable=True)
    title = Column(String(300), nullable=False, index=True)
    description = Column(Text, nullable=True)

    # 위치 정보 (GIS - PostGIS)
    location = Column(
        Geometry(geometry_type='POINT', srid=4326, spatial_index=False),
        nullable=True,
    )
    address = Column(String(500), nullable=True)

    # 예산
    budget = Column(Integer, nullable=True)

    # 상태
    status = Column(Enum(JobStatus), nullable=False, default=JobStatus.OPEN)

    # 일정
    scheduled_date = Column(Date, nullable=True)
    scheduled_time = Column(String(50), nullable=True)

    # 매칭된 파트너 (Foreign Key, nullable)
    matched_partner_id = Column(UUID(as_uuid=True), ForeignKey('users.id'), nullable=True)

    # 관계 정의
    user = relationship("User", foreign_keys=[user_id])
    matched_partner = relationship("User", foreign_keys=[matched_partner_id])
    applies = relationship("JobApply", back_populates="job", cascade="all, delete-orphan")

    # 인덱스 정의
    __table_args__ = (
        Index('idx_job_user_id', 'user_id'),
        Index('idx_job_category', 'category'),
        Index('idx_job_status', 'status'),
        Index('idx_job_scheduled_date', 'scheduled_date'),
        Index('idx_job_location', 'location', postgresql_using='gist'),
    )

    def __repr__(self) -> str:
        return f"<Job(id={self.id}, title={self.title}, category={self.category}, status={self.status})>"
