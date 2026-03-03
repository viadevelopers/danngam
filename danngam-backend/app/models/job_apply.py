"""
작업 지원(JobApply) 모델

필드:
- id: UUID (기본 키)
- job_id: 작업 의뢰 UUID (Foreign Key)
- partner_id: 지원 파트너 UUID (Foreign Key)
- message: 지원 메시지
- proposed_price: 제안 가격 (원)
- status: 지원 상태 (PENDING, ACCEPTED, REJECTED)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, Integer, Enum, Text, ForeignKey, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from enum import Enum as PyEnum
from app.models.base import BaseModel


class JobApplyStatus(str, PyEnum):
    """지원 상태"""
    PENDING = "PENDING"      # 대기 중
    ACCEPTED = "ACCEPTED"    # 수락
    REJECTED = "REJECTED"    # 거절


class JobApply(BaseModel):
    """
    작업 지원 테이블
    """
    __tablename__ = "job_applies"

    # 외래 키
    job_id = Column(UUID(as_uuid=True), ForeignKey('jobs.id'), nullable=False, index=True)
    partner_id = Column(UUID(as_uuid=True), ForeignKey('users.id'), nullable=False, index=True)

    # 지원 정보
    message = Column(Text, nullable=True)
    proposed_price = Column(Integer, nullable=True)

    # 상태
    status = Column(Enum(JobApplyStatus), nullable=False, default=JobApplyStatus.PENDING)

    # 관계 정의
    job = relationship("Job", back_populates="applies")
    partner = relationship("User", foreign_keys=[partner_id])

    # 인덱스 정의
    __table_args__ = (
        Index('idx_job_apply_job_id', 'job_id'),
        Index('idx_job_apply_partner_id', 'partner_id'),
        Index('idx_job_apply_status', 'status'),
    )

    def __repr__(self) -> str:
        return f"<JobApply(id={self.id}, job_id={self.job_id}, partner_id={self.partner_id}, status={self.status})>"
