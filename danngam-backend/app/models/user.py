"""
사용자(User) 모델

필드:
- id: UUID (기본 키)
- phone: 전화번호 (유니크)
- name: 사용자 이름
- email: 이메일 (선택사항)
- profile_image_url: 프로필 이미지 URL
- location: GIS 위치 정보 (위도/경도)
- rating: 평균 평점 (1-5)
- review_count: 리뷰 개수
- role: 사용자 역할 (FARMER/PARTNER/BOTH)
- password_hash: 비밀번호 해시 (선택사항, 소셜 로그인 시 null)
- is_active: 계정 활성화 여부
- bio: 자기소개 (선택사항)
- address: 주소 (선택사항)
- created_at: 생성 시간
- updated_at: 수정 시간
"""

from sqlalchemy import Column, String, Float, Integer, Enum, Boolean, Text, Index
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from geoalchemy2 import Geometry
from enum import Enum as PyEnum
from app.models.base import BaseModel


class UserRole(str, PyEnum):
    """사용자 역할 정의"""
    FARMER = "FARMER"    # 농업인 (농지 소유자 / 장비 필요자)
    PARTNER = "PARTNER"  # 파트너 (장비 공급자)
    BOTH = "BOTH"        # 농업인 + 파트너 겸업


class User(BaseModel):
    """
    사용자 테이블
    """
    __tablename__ = "users"

    # 기본 정보
    phone = Column(String(20), unique=True, nullable=False, index=True)
    name = Column(String(100), nullable=False)
    email = Column(String(255), nullable=True, index=True)
    profile_image_url = Column(String(500), nullable=True)

    # 인증 정보
    password_hash = Column(String(255), nullable=True)  # 소셜 로그인 시 null
    is_active = Column(Boolean, default=True, nullable=False)

    # 프로필 정보
    bio = Column(Text, nullable=True)
    address = Column(String(500), nullable=True)

    # 위치 정보 (GIS - PostGIS 필요)
    # Point 형식: 'POINT(경도 위도)'
    location = Column(
        Geometry(geometry_type='POINT', srid=4326),
        nullable=True,
        index=True  # GiST 인덱스 자동 생성
    )

    # 평가 정보
    rating = Column(Float, default=0.0, nullable=False)  # 0.0 ~ 5.0
    review_count = Column(Integer, default=0, nullable=False)

    # 사용자 역할
    role = Column(Enum(UserRole), nullable=False, default=UserRole.FARMER)

    # 관계 정의
    farmlands = relationship("Farmland", back_populates="user", cascade="all, delete-orphan")

    # 인덱스 정의
    __table_args__ = (
        Index('idx_user_phone', 'phone'),
        Index('idx_user_email', 'email'),
        Index('idx_user_role', 'role'),
        Index('idx_user_is_active', 'is_active'),
        Index('idx_user_location', 'location', postgresql_using='gist'),
    )

    def __repr__(self) -> str:
        return f"<User(id={self.id}, phone={self.phone}, name={self.name}, role={self.role})>"
