from uuid import UUID
from fastapi import APIRouter, Depends, status, Query
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.schemas.dryer import (
    DryerCreate, DryerUpdate,
    DryerBookingCreate, DryerBookingUpdate,
)
from app.services.dryer_service import DryerService

router = APIRouter(prefix="/dryers", tags=["dryers"])


# -- Dryer CRUD --

@router.post("", status_code=status.HTTP_201_CREATED)
async def create_dryer(
    request: DryerCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 등록 (PARTNER)"""
    service = DryerService(db=db)
    dryer = service.create_dryer(current_user.id, request)
    return success_response(dryer.model_dump())


@router.get("", status_code=status.HTTP_200_OK)
async def list_dryers(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 목록 조회"""
    service = DryerService(db=db)
    result = service.get_list(skip=skip, limit=limit)
    return success_response(result.model_dump())


@router.get("/nearby", status_code=status.HTTP_200_OK)
async def search_nearby_dryers(
    lat: float = Query(..., ge=-90, le=90),
    lng: float = Query(..., ge=-180, le=180),
    radius_km: float = Query(30.0, gt=0),
    dryer_type: str = Query(None),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """근처 건조시설 검색"""
    service = DryerService(db=db)
    dryers = service.search_nearby(lat, lng, radius_km, dryer_type)
    return success_response([d.model_dump() for d in dryers])


@router.get("/{dryer_id}", status_code=status.HTTP_200_OK)
async def get_dryer(
    dryer_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 상세 조회"""
    service = DryerService(db=db)
    dryer = service.get_dryer(dryer_id)
    return success_response(dryer.model_dump())


@router.patch("/{dryer_id}", status_code=status.HTTP_200_OK)
async def update_dryer(
    dryer_id: UUID,
    request: DryerUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 수정 (소유자만)"""
    service = DryerService(db=db)
    dryer = service.update_dryer(dryer_id, current_user.id, request)
    return success_response(dryer.model_dump())


@router.delete("/{dryer_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_dryer(
    dryer_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 삭제 (소유자만)"""
    service = DryerService(db=db)
    service.delete_dryer(dryer_id, current_user.id)
    return None


@router.post("/{dryer_id}/book", status_code=status.HTTP_201_CREATED)
async def book_dryer(
    dryer_id: UUID,
    request: DryerBookingCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 예약 신청 (FARMER)"""
    service = DryerService(db=db)
    booking = service.create_booking(dryer_id, current_user.id, request)
    return success_response(booking.model_dump())


# -- DryerBooking endpoints (separate prefix handled by path) --

dryer_booking_router = APIRouter(prefix="/dryer-bookings", tags=["dryer-bookings"])


@dryer_booking_router.get("", status_code=status.HTTP_200_OK)
async def list_my_dryer_bookings(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """내 건조시설 예약 목록 조회"""
    service = DryerService(db=db)
    bookings = service.get_my_bookings(current_user.id, skip=skip, limit=limit)
    return success_response([b.model_dump() for b in bookings])


@dryer_booking_router.patch("/{booking_id}", status_code=status.HTTP_200_OK)
async def update_dryer_booking(
    booking_id: UUID,
    request: DryerBookingUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """건조시설 예약 상태 변경"""
    service = DryerService(db=db)
    booking = service.update_booking(booking_id, current_user.id, request)
    return success_response(booking.model_dump())
