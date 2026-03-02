"""
농지(Farmland) 모델

필드:
- id: UUID (기본 키)
- user_id: 소유자 ID (Foreign Key → users.id)
- name: 농지 이름/별칭
- address: 농지 주소
- location: GIS 위치 정보 (위도/경도)
- area_pyeong: 면적 (평 단위)
- crop_type: 작물 유형
- memo: 메모 (선택사항)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, String, Float, Text, Enum, ForeignKey, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from geoalchemy2 import Geometry
from enum import Enum as PyEnum
from app.models.base import BaseModel


class CropType(str, PyEnum):
    """작물 유형 정의"""
    RICE = "RICE"            # 벼
    WHEAT = "WHEAT"          # 밀
    SOYBEAN = "SOYBEAN"      # 콩
    CORN = "CORN"            # 옥수수
    VEGETABLE = "VEGETABLE"  # 채소
    FRUIT = "FRUIT"          # 과일
    OTHER = "OTHER"          # 기타


class Farmland(BaseModel):
    """
    농지 테이블
    """
    __tablename__ = "farmlands"

    # 소유자 정보 (Foreign Key)
    user_id = Column(UUID(as_uuid=True), ForeignKey('users.id', ondelete='CASCADE'), nullable=False, index=True)

    # 기본 정보
    name = Column(String(200), nullable=False)
    address = Column(String(500), nullable=False)

    # 위치 정보 (GIS)
    location = Column(
        Geometry(geometry_type='POINT', srid=4326, spatial_index=False),
        nullable=True,
    )

    # 농지 정보
    area_pyeong = Column(Float, nullable=False)  # 평 단위
    crop_type = Column(Enum(CropType), nullable=False, default=CropType.OTHER)
    memo = Column(Text, nullable=True)

    # 관계 정의
    user = relationship("User", back_populates="farmlands")

    # 인덱스 정의
    __table_args__ = (
        Index('idx_farmland_user_id', 'user_id'),
        Index('idx_farmland_location', 'location', postgresql_using='gist'),
    )

    def __repr__(self) -> str:
        return f"<Farmland(id={self.id}, name={self.name}, user_id={self.user_id})>"
