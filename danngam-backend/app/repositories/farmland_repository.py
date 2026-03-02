from typing import List
from uuid import UUID
from sqlalchemy import cast
from sqlalchemy.orm import Session
from geoalchemy2 import Geography
from geoalchemy2.functions import ST_MakePoint, ST_SetSRID
from sqlalchemy import func
from app.models.farmland import Farmland
from app.repositories.base import BaseRepository


class FarmlandRepository(BaseRepository[Farmland]):
    def __init__(self, db: Session):
        super().__init__(Farmland, db)

    def get_by_user(self, user_id: UUID, skip: int = 0, limit: int = 20) -> List[Farmland]:
        return (
            self.db.query(Farmland)
            .filter(Farmland.user_id == user_id)
            .offset(skip)
            .limit(limit)
            .all()
        )

    def count_by_user(self, user_id: UUID) -> int:
        return self.db.query(Farmland).filter(Farmland.user_id == user_id).count()

    def search_nearby(self, lat: float, lng: float, radius_km: float) -> List[Farmland]:
        """ST_DWithin with geography cast: radius in meters."""
        point = ST_SetSRID(ST_MakePoint(lng, lat), 4326)
        return (
            self.db.query(Farmland)
            .filter(
                func.ST_DWithin(
                    cast(Farmland.location, Geography),
                    cast(point, Geography),
                    radius_km * 1000,
                )
            )
            .all()
        )
