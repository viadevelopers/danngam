from typing import List
from uuid import UUID
from sqlalchemy.orm import Session
from geoalchemy2.shape import from_shape, to_shape
from shapely.geometry import Point
from app.models.farmland import Farmland
from app.schemas.farmland import FarmlandCreate, FarmlandUpdate, FarmlandRead, FarmlandList
from app.core.exceptions import NotFoundError, ForbiddenError
from app.repositories.farmland_repository import FarmlandRepository


def _extract_lat_lng(farmland: Farmland):
    """Extract (lat, lng) tuple from the GIS location field."""
    if farmland.location is None:
        return None, None
    try:
        point = to_shape(farmland.location)
        return point.y, point.x  # lat = y, lng = x
    except Exception:
        return None, None


def _farmland_to_read(farmland: Farmland) -> FarmlandRead:
    lat, lng = _extract_lat_lng(farmland)
    return FarmlandRead(
        id=farmland.id,
        user_id=farmland.user_id,
        name=farmland.name,
        address=farmland.address,
        lat=lat,
        lng=lng,
        area_pyeong=farmland.area_pyeong,
        crop_type=farmland.crop_type,
        memo=farmland.memo,
        created_at=farmland.created_at,
    )


class FarmlandService:
    def __init__(self, db: Session):
        self._repo = FarmlandRepository(db)

    def create(self, user_id: UUID, request: FarmlandCreate) -> FarmlandRead:
        """Create a new farmland record for the given user."""
        location = from_shape(Point(request.lng, request.lat), srid=4326)
        farmland = Farmland(
            user_id=user_id,
            name=request.name,
            address=request.address,
            location=location,
            area_pyeong=request.area_pyeong,
            crop_type=request.crop_type,
            memo=request.memo,
        )
        self._repo.create(farmland)
        return _farmland_to_read(farmland)

    def get_list(self, user_id: UUID, skip: int = 0, limit: int = 20) -> List[FarmlandList]:
        """Return a lightweight list of farmlands owned by the user."""
        farmlands = self._repo.get_by_user(user_id, skip, limit)
        return [
            FarmlandList(
                id=f.id,
                name=f.name,
                address=f.address,
                area_pyeong=f.area_pyeong,
                crop_type=f.crop_type,
                created_at=f.created_at,
            )
            for f in farmlands
        ]

    def get(self, farmland_id: UUID, user_id: UUID) -> FarmlandRead:
        """Return full detail for a single farmland, enforcing ownership."""
        farmland = self._repo.get(farmland_id)
        if not farmland:
            raise NotFoundError("농지를 찾을 수 없습니다")
        if farmland.user_id != user_id:
            raise ForbiddenError("해당 농지에 접근 권한이 없습니다")
        return _farmland_to_read(farmland)

    def update(self, farmland_id: UUID, user_id: UUID, request: FarmlandUpdate) -> FarmlandRead:
        """Apply partial updates to a farmland, enforcing ownership."""
        farmland = self._repo.get(farmland_id)
        if not farmland:
            raise NotFoundError("농지를 찾을 수 없습니다")
        if farmland.user_id != user_id:
            raise ForbiddenError("해당 농지에 접근 권한이 없습니다")

        update_data = request.model_dump(exclude_unset=True)
        lat = update_data.pop("lat", None)
        lng = update_data.pop("lng", None)

        for field, value in update_data.items():
            setattr(farmland, field, value)

        if lat is not None and lng is not None:
            farmland.location = from_shape(Point(lng, lat), srid=4326)

        self._repo.update(farmland)
        return _farmland_to_read(farmland)

    def delete(self, farmland_id: UUID, user_id: UUID) -> None:
        """Delete a farmland, enforcing ownership."""
        farmland = self._repo.get(farmland_id)
        if not farmland:
            raise NotFoundError("농지를 찾을 수 없습니다")
        if farmland.user_id != user_id:
            raise ForbiddenError("해당 농지에 접근 권한이 없습니다")
        self._repo.delete(farmland)

    def search_nearby(self, lat: float, lng: float, radius_km: float) -> List[FarmlandRead]:
        """Return all farmlands within radius_km of the given coordinates."""
        farmlands = self._repo.search_nearby(lat, lng, radius_km)
        return [_farmland_to_read(f) for f in farmlands]
