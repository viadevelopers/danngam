from typing import Literal
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.services.farmland_service import FarmlandService
from app.services.equipment_service import EquipmentService

router = APIRouter(prefix="/geo", tags=["geo"])


@router.get("/nearby")
async def get_nearby(
    lat: float = Query(..., ge=-90, le=90, description="위도"),
    lng: float = Query(..., ge=-180, le=180, description="경도"),
    radius_km: float = Query(default=30.0, gt=0, le=500, description="반경 (km)"),
    type: Literal["farmland", "equipment"] = Query(default="equipment", description="검색 유형"),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    if type == "farmland":
        service = FarmlandService(db=db)
        results = service.search_nearby(lat, lng, radius_km)
    else:
        service = EquipmentService(db=db)
        results = service.search_nearby(lat, lng, radius_km)

    return success_response([r.model_dump() for r in results])
