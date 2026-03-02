from typing import List, Optional
from uuid import UUID
from sqlalchemy.orm import Session
from geoalchemy2.shape import from_shape, to_shape
from shapely.geometry import Point
from app.models.equipment import Equipment, EquipmentImage, EquipmentStatus, EquipmentType
from app.schemas.equipment import EquipmentCreate, EquipmentUpdate, EquipmentRead, EquipmentImageRead
from app.core.exceptions import NotFoundError, ForbiddenError
from app.repositories.equipment_repository import EquipmentRepository


def _extract_lat_lng(equipment: Equipment):
    """Extract (lat, lng) tuple from the GIS location field."""
    if equipment.location is None:
        return None, None
    try:
        point = to_shape(equipment.location)
        return point.y, point.x  # lat = y, lng = x
    except Exception:
        return None, None


def _equipment_to_read(equipment: Equipment) -> EquipmentRead:
    lat, lng = _extract_lat_lng(equipment)
    images = [
        EquipmentImageRead(
            id=img.id,
            image_url=img.image_url,
            display_order=img.display_order,
        )
        for img in (equipment.images or [])
    ]
    return EquipmentRead(
        id=equipment.id,
        supplier_id=equipment.supplier_id,
        name=equipment.name,
        category=equipment.category,
        description=equipment.description,
        price_per_hour=equipment.price_per_hour,
        lat=lat,
        lng=lng,
        # operating_radius_km is not stored in the DB model; use attribute if set,
        # otherwise fall back to the schema default of 30.0
        operating_radius_km=getattr(equipment, "_operating_radius_km", 30.0),
        status=equipment.status,
        average_rating=equipment.average_rating,
        review_count=equipment.review_count,
        images=images,
        created_at=equipment.created_at,
    )


class EquipmentService:
    def __init__(self, db: Session):
        self._repo = EquipmentRepository(db)

    def create(self, supplier_id: UUID, request: EquipmentCreate) -> EquipmentRead:
        """Register a new equipment item for the given supplier."""
        location = from_shape(Point(request.lng, request.lat), srid=4326)
        equipment = Equipment(
            supplier_id=supplier_id,
            name=request.name,
            category=request.category,
            # The DB model requires the `type` column.
            # Default to MOBILE when the caller does not specify it.
            type=EquipmentType.MOBILE,
            description=request.description,
            price_per_hour=request.price_per_hour,
            location=location,
            status=EquipmentStatus.AVAILABLE,
            average_rating=0.0,
            review_count=0,
        )
        self._repo.create(equipment)
        # Carry operating_radius_km as a transient attribute (not persisted).
        equipment._operating_radius_km = request.operating_radius_km
        return _equipment_to_read(equipment)

    def get_list(self, supplier_id: UUID) -> List[EquipmentRead]:
        """Return all equipment registered by the given supplier."""
        equipments = self._repo.get_by_supplier(supplier_id)
        return [_equipment_to_read(e) for e in equipments]

    def get(self, equipment_id: UUID, user_id: UUID) -> EquipmentRead:
        """Return full detail for a single equipment item."""
        equipment = self._repo.get(equipment_id)
        if not equipment:
            raise NotFoundError("장비를 찾을 수 없습니다")
        return _equipment_to_read(equipment)

    def update(self, equipment_id: UUID, user_id: UUID, request: EquipmentUpdate) -> EquipmentRead:
        """Apply partial updates to an equipment item, enforcing ownership."""
        equipment = self._repo.get(equipment_id)
        if not equipment:
            raise NotFoundError("장비를 찾을 수 없습니다")
        if equipment.supplier_id != user_id:
            raise ForbiddenError("해당 장비에 접근 권한이 없습니다")

        update_data = request.model_dump(exclude_unset=True)
        lat = update_data.pop("lat", None)
        lng = update_data.pop("lng", None)
        # operating_radius_km is not a DB column — skip it for ORM update.
        update_data.pop("operating_radius_km", None)

        for field, value in update_data.items():
            if hasattr(equipment, field):
                setattr(equipment, field, value)

        if lat is not None and lng is not None:
            equipment.location = from_shape(Point(lng, lat), srid=4326)

        self._repo.update(equipment)
        return _equipment_to_read(equipment)

    def delete(self, equipment_id: UUID, user_id: UUID) -> None:
        """Delete an equipment item, enforcing ownership."""
        equipment = self._repo.get(equipment_id)
        if not equipment:
            raise NotFoundError("장비를 찾을 수 없습니다")
        if equipment.supplier_id != user_id:
            raise ForbiddenError("해당 장비에 접근 권한이 없습니다")
        self._repo.delete(equipment)

    def add_images(self, equipment_id: UUID, user_id: UUID, urls: List[str]) -> EquipmentRead:
        """Append image URLs to an equipment item, enforcing ownership."""
        equipment = self._repo.get(equipment_id)
        if not equipment:
            raise NotFoundError("장비를 찾을 수 없습니다")
        if equipment.supplier_id != user_id:
            raise ForbiddenError("해당 장비에 접근 권한이 없습니다")

        current_count = len(equipment.images or [])
        for i, url in enumerate(urls):
            self._repo.add_image(equipment_id, url, order=current_count + i)

        # Re-fetch to get the updated images relationship.
        equipment = self._repo.get(equipment_id)
        return _equipment_to_read(equipment)

    def search_nearby(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str] = None,
    ) -> List[EquipmentRead]:
        """Return all equipment within radius_km of the given coordinates."""
        equipments = self._repo.search_nearby(lat, lng, radius_km, category)
        return [_equipment_to_read(e) for e in equipments]
