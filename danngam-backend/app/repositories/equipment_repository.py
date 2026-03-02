from typing import List, Optional
from uuid import UUID
from sqlalchemy import cast
from sqlalchemy.orm import Session
from geoalchemy2 import Geography
from geoalchemy2.functions import ST_MakePoint, ST_SetSRID
from sqlalchemy import func
from app.models.equipment import Equipment, EquipmentImage
from app.repositories.base import BaseRepository


class EquipmentRepository(BaseRepository[Equipment]):
    def __init__(self, db: Session):
        super().__init__(Equipment, db)

    def get_by_supplier(self, supplier_id: UUID) -> List[Equipment]:
        return (
            self.db.query(Equipment)
            .filter(Equipment.supplier_id == supplier_id)
            .all()
        )

    def count_by_supplier(self, supplier_id: UUID) -> int:
        return self.db.query(Equipment).filter(Equipment.supplier_id == supplier_id).count()

    def search_nearby(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str] = None,
    ) -> List[Equipment]:
        """ST_DWithin with geography cast: radius in meters."""
        point = ST_SetSRID(ST_MakePoint(lng, lat), 4326)
        q = self.db.query(Equipment).filter(
            func.ST_DWithin(
                cast(Equipment.location, Geography),
                cast(point, Geography),
                radius_km * 1000,
            )
        )
        if category:
            q = q.filter(Equipment.category == category)
        return q.all()

    def add_image(self, equipment_id: UUID, url: str, order: int = 0) -> EquipmentImage:
        image = EquipmentImage(
            equipment_id=equipment_id,
            image_url=url,
            display_order=order,
        )
        self.db.add(image)
        self.db.commit()
        self.db.refresh(image)
        return image
