from uuid import UUID
from fastapi import APIRouter, Depends, status, Query
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.schemas.farmland import FarmlandCreate, FarmlandUpdate
from app.services.farmland_service import FarmlandService

router = APIRouter(prefix="/farmlands", tags=["farmlands"])


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_farmland(
    request: FarmlandCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = FarmlandService(db=db)
    farmland = service.create(current_user.id, request)
    return success_response(farmland.model_dump())


@router.get("", status_code=status.HTTP_200_OK)
async def list_farmlands(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = FarmlandService(db=db)
    farmlands = service.get_list(current_user.id, skip=skip, limit=limit)
    return success_response([f.model_dump() for f in farmlands])


@router.get("/{farmland_id}", status_code=status.HTTP_200_OK)
async def get_farmland(
    farmland_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = FarmlandService(db=db)
    farmland = service.get(farmland_id, current_user.id)
    return success_response(farmland.model_dump())


@router.patch("/{farmland_id}", status_code=status.HTTP_200_OK)
async def update_farmland(
    farmland_id: UUID,
    request: FarmlandUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = FarmlandService(db=db)
    farmland = service.update(farmland_id, current_user.id, request)
    return success_response(farmland.model_dump())


@router.delete("/{farmland_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_farmland(
    farmland_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = FarmlandService(db=db)
    service.delete(farmland_id, current_user.id)
    return None
