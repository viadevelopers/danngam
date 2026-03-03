from typing import List, Optional
from uuid import UUID
from sqlalchemy import cast
from sqlalchemy.orm import Session
from geoalchemy2 import Geography
from geoalchemy2.functions import ST_MakePoint, ST_SetSRID
from sqlalchemy import func
from app.models.dryer import Dryer, DryerStatus
from app.models.dryer_booking import DryerBooking
from app.repositories.base import BaseRepository


class DryerRepository(BaseRepository[Dryer]):
    def __init__(self, db: Session):
        super().__init__(Dryer, db)

    def get_by_owner(self, owner_id: UUID, skip: int = 0, limit: int = 20) -> List[Dryer]:
        return (
            self.db.query(Dryer)
            .filter(Dryer.owner_id == owner_id)
            .order_by(Dryer.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def count_by_owner(self, owner_id: UUID) -> int:
        return self.db.query(Dryer).filter(Dryer.owner_id == owner_id).count()

    def get_available(self, skip: int = 0, limit: int = 20) -> List[Dryer]:
        return (
            self.db.query(Dryer)
            .filter(Dryer.status == DryerStatus.AVAILABLE)
            .order_by(Dryer.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def count_available(self) -> int:
        return self.db.query(Dryer).filter(Dryer.status == DryerStatus.AVAILABLE).count()

    def search_nearby(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        dryer_type: Optional[str] = None,
    ) -> List[Dryer]:
        """ST_DWithin with geography cast: radius in meters."""
        point = ST_SetSRID(ST_MakePoint(lng, lat), 4326)
        q = self.db.query(Dryer).filter(
            Dryer.status == DryerStatus.AVAILABLE,
            func.ST_DWithin(
                cast(Dryer.location, Geography),
                cast(point, Geography),
                radius_km * 1000,
            )
        )
        if dryer_type:
            q = q.filter(Dryer.dryer_type == dryer_type)
        return q.order_by(Dryer.created_at.desc()).all()


class DryerBookingRepository(BaseRepository[DryerBooking]):
    def __init__(self, db: Session):
        super().__init__(DryerBooking, db)

    def get_by_dryer(self, dryer_id: UUID, skip: int = 0, limit: int = 20) -> List[DryerBooking]:
        return (
            self.db.query(DryerBooking)
            .filter(DryerBooking.dryer_id == dryer_id)
            .order_by(DryerBooking.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def get_by_farmer(self, farmer_id: UUID, skip: int = 0, limit: int = 20) -> List[DryerBooking]:
        return (
            self.db.query(DryerBooking)
            .filter(DryerBooking.farmer_id == farmer_id)
            .order_by(DryerBooking.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def get_by_owner(self, owner_id: UUID, skip: int = 0, limit: int = 20) -> List[DryerBooking]:
        """건조시설 소유자의 모든 예약 조회 (dryer.owner_id 기준)"""
        return (
            self.db.query(DryerBooking)
            .join(Dryer, DryerBooking.dryer_id == Dryer.id)
            .filter(Dryer.owner_id == owner_id)
            .order_by(DryerBooking.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )
