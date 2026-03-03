from typing import List, Optional
from uuid import UUID
from sqlalchemy.orm import Session
from geoalchemy2.shape import from_shape, to_shape
from shapely.geometry import Point
from app.models.dryer import Dryer, DryerType, DryerStatus
from app.models.dryer_booking import DryerBooking, DryerBookingStatus
from app.schemas.dryer import (
    DryerCreate, DryerUpdate, DryerResponse, DryerListResponse,
    DryerBookingCreate, DryerBookingUpdate, DryerBookingResponse,
)
from app.core.exceptions import NotFoundError, ForbiddenError, ValidationError
from app.repositories.dryer_repository import DryerRepository, DryerBookingRepository


def _extract_lat_lng(dryer: Dryer):
    """Extract (lat, lng) tuple from the GIS location field."""
    if dryer.location is None:
        return None, None
    try:
        point = to_shape(dryer.location)
        return point.y, point.x  # lat = y, lng = x
    except Exception:
        return None, None


def _dryer_to_response(dryer: Dryer) -> DryerResponse:
    lat, lng = _extract_lat_lng(dryer)
    return DryerResponse(
        id=dryer.id,
        owner_id=dryer.owner_id,
        name=dryer.name,
        description=dryer.description,
        lat=lat,
        lng=lng,
        address=dryer.address,
        capacity_kg=dryer.capacity_kg,
        price_per_kg=dryer.price_per_kg,
        dryer_type=dryer.dryer_type,
        status=dryer.status,
        created_at=dryer.created_at,
        updated_at=dryer.updated_at,
    )


# 허용되는 예약 상태 전이 맵
_VALID_BOOKING_TRANSITIONS = {
    DryerBookingStatus.PENDING: {DryerBookingStatus.CONFIRMED, DryerBookingStatus.CANCELLED},
    DryerBookingStatus.CONFIRMED: {DryerBookingStatus.DRYING, DryerBookingStatus.CANCELLED},
    DryerBookingStatus.DRYING: {DryerBookingStatus.COMPLETED, DryerBookingStatus.CANCELLED},
    DryerBookingStatus.COMPLETED: set(),
    DryerBookingStatus.CANCELLED: set(),
}


class DryerService:
    def __init__(self, db: Session):
        self._dryer_repo = DryerRepository(db)
        self._booking_repo = DryerBookingRepository(db)

    # -- Dryer CRUD --

    def create_dryer(self, owner_id: UUID, request: DryerCreate) -> DryerResponse:
        """건조시설을 등록합니다."""
        location = from_shape(Point(request.lng, request.lat), srid=4326)
        dryer = Dryer(
            owner_id=owner_id,
            name=request.name,
            description=request.description,
            location=location,
            address=request.address,
            capacity_kg=request.capacity_kg,
            price_per_kg=request.price_per_kg,
            dryer_type=request.dryer_type,
            status=DryerStatus.AVAILABLE,
        )
        self._dryer_repo.create(dryer)
        return _dryer_to_response(dryer)

    def get_dryer(self, dryer_id: UUID) -> DryerResponse:
        """건조시설 상세 조회"""
        dryer = self._dryer_repo.get(dryer_id)
        if not dryer:
            raise NotFoundError("건조시설을 찾을 수 없습니다")
        return _dryer_to_response(dryer)

    def get_list(self, skip: int = 0, limit: int = 20) -> DryerListResponse:
        """건조시설 목록 조회 (AVAILABLE 상태만)"""
        dryers = self._dryer_repo.get_available(skip=skip, limit=limit)
        total = self._dryer_repo.count_available()
        return DryerListResponse(
            items=[_dryer_to_response(d) for d in dryers],
            total=total,
            skip=skip,
            limit=limit,
            has_more=(skip + limit) < total,
        )

    def update_dryer(self, dryer_id: UUID, user_id: UUID, request: DryerUpdate) -> DryerResponse:
        """건조시설 수정 (소유자만 가능)"""
        dryer = self._dryer_repo.get(dryer_id)
        if not dryer:
            raise NotFoundError("건조시설을 찾을 수 없습니다")
        if dryer.owner_id != user_id:
            raise ForbiddenError("해당 건조시설에 접근 권한이 없습니다")

        update_data = request.model_dump(exclude_unset=True)

        # lat/lng 처리
        lat = update_data.pop("lat", None)
        lng = update_data.pop("lng", None)

        for field, value in update_data.items():
            if hasattr(dryer, field):
                setattr(dryer, field, value)

        if lat is not None and lng is not None:
            dryer.location = from_shape(Point(lng, lat), srid=4326)

        self._dryer_repo.update(dryer)
        return _dryer_to_response(dryer)

    def delete_dryer(self, dryer_id: UUID, user_id: UUID) -> None:
        """건조시설 삭제 (소유자만 가능)"""
        dryer = self._dryer_repo.get(dryer_id)
        if not dryer:
            raise NotFoundError("건조시설을 찾을 수 없습니다")
        if dryer.owner_id != user_id:
            raise ForbiddenError("해당 건조시설에 접근 권한이 없습니다")
        self._dryer_repo.delete(dryer)

    def search_nearby(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        dryer_type: Optional[str] = None,
    ) -> List[DryerResponse]:
        """반경 내 건조시설 검색"""
        dryers = self._dryer_repo.search_nearby(lat, lng, radius_km, dryer_type)
        return [_dryer_to_response(d) for d in dryers]

    # -- DryerBooking --

    def create_booking(self, dryer_id: UUID, farmer_id: UUID, request: DryerBookingCreate) -> DryerBookingResponse:
        """건조시설 예약 신청"""
        dryer = self._dryer_repo.get(dryer_id)
        if not dryer:
            raise NotFoundError("건조시설을 찾을 수 없습니다")
        if dryer.status != DryerStatus.AVAILABLE:
            raise ValidationError("예약 가능한 상태가 아닙니다")
        if dryer.owner_id == farmer_id:
            raise ValidationError("본인의 건조시설에는 예약할 수 없습니다")
        if request.quantity_kg > dryer.capacity_kg:
            raise ValidationError(
                f"요청 수량({request.quantity_kg}kg)이 시설 용량({dryer.capacity_kg}kg)을 초과합니다"
            )

        booking = DryerBooking(
            dryer_id=dryer_id,
            farmer_id=farmer_id,
            quantity_kg=request.quantity_kg,
            scheduled_date=request.scheduled_date,
            status=DryerBookingStatus.PENDING,
        )
        self._booking_repo.create(booking)
        return DryerBookingResponse.model_validate(booking)

    def get_my_bookings(self, user_id: UUID, skip: int = 0, limit: int = 20) -> List[DryerBookingResponse]:
        """내 예약 목록 조회 (농가 기준 + 시설 소유자 기준 합산)"""
        farmer_bookings = self._booking_repo.get_by_farmer(user_id, skip=skip, limit=limit)
        owner_bookings = self._booking_repo.get_by_owner(user_id, skip=skip, limit=limit)

        # 중복 제거 후 합산
        seen = set()
        combined = []
        for b in farmer_bookings + owner_bookings:
            if b.id not in seen:
                seen.add(b.id)
                combined.append(b)

        # 최신 순 정렬 후 limit 적용
        combined.sort(key=lambda b: b.created_at, reverse=True)
        return [DryerBookingResponse.model_validate(b) for b in combined[:limit]]

    def update_booking(self, booking_id: UUID, user_id: UUID, request: DryerBookingUpdate) -> DryerBookingResponse:
        """건조시설 예약 상태 변경 (시설 소유자 또는 예약자)"""
        booking = self._booking_repo.get(booking_id)
        if not booking:
            raise NotFoundError("예약을 찾을 수 없습니다")

        # 권한 확인: 시설 소유자 또는 예약 농가
        dryer = self._dryer_repo.get(booking.dryer_id)
        if dryer.owner_id != user_id and booking.farmer_id != user_id:
            raise ForbiddenError("해당 예약에 접근 권한이 없습니다")

        update_data = request.model_dump(exclude_unset=True)

        # 상태 전이 검증
        new_status = update_data.get("status")
        if new_status is not None:
            if new_status not in _VALID_BOOKING_TRANSITIONS.get(booking.status, set()):
                raise ValidationError(
                    f"'{booking.status.value}' 상태에서 '{new_status.value}'(으)로 변경할 수 없습니다"
                )

        for field, value in update_data.items():
            if hasattr(booking, field):
                setattr(booking, field, value)

        self._booking_repo.update(booking)
        return DryerBookingResponse.model_validate(booking)
