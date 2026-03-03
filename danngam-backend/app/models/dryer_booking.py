"""
건조시설 예약(DryerBooking) 모델

DryerBooking 필드:
- id: UUID (기본 키)
- dryer_id: 건조시설 ID (Foreign Key)
- farmer_id: 예약 농가 UUID (Foreign Key)
- quantity_kg: 예약 수량 (kg)
- scheduled_date: 예약 날짜
- status: 예약 상태 (PENDING, CONFIRMED, DRYING, COMPLETED, CANCELLED)
- input_kg: 투입량 (kg, 완료 시 기록)
- output_kg: 산출량 (kg, 완료 시 기록)
- moisture_before: 건조 전 수분 (%, 완료 시 기록)
- moisture_after: 건조 후 수분 (%, 완료 시 기록)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, Integer, Float, Date, Enum, ForeignKey, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from enum import Enum as PyEnum
from app.models.base import BaseModel


class DryerBookingStatus(str, PyEnum):
    """건조시설 예약 상태"""
    PENDING = "PENDING"          # 대기 중
    CONFIRMED = "CONFIRMED"      # 확인됨
    DRYING = "DRYING"            # 건조 진행 중
    COMPLETED = "COMPLETED"      # 완료
    CANCELLED = "CANCELLED"      # 취소


class DryerBooking(BaseModel):
    """
    건조시설 예약 테이블
    """
    __tablename__ = "dryer_bookings"

    # 외래 키
    dryer_id = Column(UUID(as_uuid=True), ForeignKey('dryers.id'), nullable=False, index=True)
    farmer_id = Column(UUID(as_uuid=True), ForeignKey('users.id'), nullable=False, index=True)

    # 예약 정보
    quantity_kg = Column(Integer, nullable=False)
    scheduled_date = Column(Date, nullable=False, index=True)

    # 상태
    status = Column(Enum(DryerBookingStatus), nullable=False, default=DryerBookingStatus.PENDING)

    # 건조 결과 (완료 시 기록, nullable)
    input_kg = Column(Integer, nullable=True)
    output_kg = Column(Integer, nullable=True)
    moisture_before = Column(Float, nullable=True)    # 건조 전 수분 (%)
    moisture_after = Column(Float, nullable=True)     # 건조 후 수분 (%)

    # 관계 정의
    dryer = relationship("Dryer", back_populates="bookings")
    farmer = relationship("User", foreign_keys=[farmer_id])

    # 인덱스 정의
    __table_args__ = (
        Index('idx_dryer_booking_dryer_id', 'dryer_id'),
        Index('idx_dryer_booking_farmer_id', 'farmer_id'),
        Index('idx_dryer_booking_status', 'status'),
        Index('idx_dryer_booking_scheduled_date', 'scheduled_date'),
    )

    def __repr__(self) -> str:
        return f"<DryerBooking(id={self.id}, dryer_id={self.dryer_id}, farmer_id={self.farmer_id}, status={self.status})>"
