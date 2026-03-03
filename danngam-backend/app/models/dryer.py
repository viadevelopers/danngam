"""
건조시설(Dryer) 모델

Dryer 필드:
- id: UUID (기본 키)
- owner_id: 건조시설 소유자 UUID (Foreign Key, PARTNER)
- name: 건조시설 이름
- description: 설명
- location: GIS 위치 정보 (위도/경도)
- address: 주소
- capacity_kg: 처리 가능 용량 (kg)
- price_per_kg: kg당 가격 (원)
- dryer_type: 건조 방식 (HOT_AIR, NATURAL, LOW_TEMP)
- status: 운영 상태 (AVAILABLE, FULLY_BOOKED, MAINTENANCE)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, String, Integer, Enum, Text, ForeignKey, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from geoalchemy2 import Geometry
from enum import Enum as PyEnum
from app.models.base import BaseModel


class DryerType(str, PyEnum):
    """건조 방식"""
    HOT_AIR = "HOT_AIR"        # 열풍 건조
    NATURAL = "NATURAL"        # 자연 건조
    LOW_TEMP = "LOW_TEMP"      # 저온 건조


class DryerStatus(str, PyEnum):
    """건조시설 상태"""
    AVAILABLE = "AVAILABLE"          # 이용 가능
    FULLY_BOOKED = "FULLY_BOOKED"    # 예약 마감
    MAINTENANCE = "MAINTENANCE"      # 정비 중


class Dryer(BaseModel):
    """
    건조시설 테이블
    """
    __tablename__ = "dryers"

    # 소유자 정보 (Foreign Key)
    owner_id = Column(UUID(as_uuid=True), ForeignKey('users.id'), nullable=False, index=True)

    # 기본 정보
    name = Column(String(200), nullable=False, index=True)
    description = Column(Text, nullable=True)

    # 위치 정보 (GIS)
    location = Column(
        Geometry(geometry_type='POINT', srid=4326, spatial_index=False),
        nullable=True,
    )
    address = Column(String(500), nullable=True)

    # 용량 및 가격
    capacity_kg = Column(Integer, nullable=False)      # 처리 가능 용량 (kg)
    price_per_kg = Column(Integer, nullable=False)      # kg당 가격 (원)

    # 건조 방식
    dryer_type = Column(Enum(DryerType), nullable=False, index=True)

    # 상태
    status = Column(Enum(DryerStatus), nullable=False, default=DryerStatus.AVAILABLE)

    # 관계 정의
    owner = relationship("User", foreign_keys=[owner_id])
    bookings = relationship("DryerBooking", back_populates="dryer", cascade="all, delete-orphan")

    # 인덱스 정의
    __table_args__ = (
        Index('idx_dryer_owner_id', 'owner_id'),
        Index('idx_dryer_name', 'name'),
        Index('idx_dryer_type', 'dryer_type'),
        Index('idx_dryer_status', 'status'),
        Index('idx_dryer_location', 'location', postgresql_using='gist'),
    )

    def __repr__(self) -> str:
        return f"<Dryer(id={self.id}, name={self.name}, type={self.dryer_type}, status={self.status})>"
