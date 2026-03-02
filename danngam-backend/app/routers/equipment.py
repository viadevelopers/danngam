from typing import List
from uuid import UUID
from fastapi import APIRouter, Depends, status, Query
from pydantic import BaseModel
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.schemas.equipment import EquipmentCreate, EquipmentUpdate
from app.services.equipment_service import EquipmentService

router = APIRouter(prefix="/equipment", tags=["equipment"])


class AddImagesRequest(BaseModel):
    image_urls: List[str]


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_equipment(
    request: EquipmentCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    equipment = service.create(current_user.id, request)
    return success_response(equipment.model_dump())


@router.get("", status_code=status.HTTP_200_OK)
async def list_equipment(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    equipments = service.get_list(current_user.id)
    return success_response([e.model_dump() for e in equipments])


@router.get("/{equipment_id}", status_code=status.HTTP_200_OK)
async def get_equipment(
    equipment_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    equipment = service.get(equipment_id, current_user.id)
    return success_response(equipment.model_dump())


@router.patch("/{equipment_id}", status_code=status.HTTP_200_OK)
async def update_equipment(
    equipment_id: UUID,
    request: EquipmentUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    equipment = service.update(equipment_id, current_user.id, request)
    return success_response(equipment.model_dump())


@router.delete("/{equipment_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_equipment(
    equipment_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    service.delete(equipment_id, current_user.id)
    return None


@router.post("/{equipment_id}/images", status_code=status.HTTP_200_OK)
async def add_equipment_images(
    equipment_id: UUID,
    request: AddImagesRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    service = EquipmentService(db=db)
    equipment = service.add_images(equipment_id, current_user.id, request.image_urls)
    return success_response(equipment.model_dump())
