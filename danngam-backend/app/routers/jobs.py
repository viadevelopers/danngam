from typing import Optional
from uuid import UUID
from fastapi import APIRouter, Depends, status, Query
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.dependencies import get_current_active_user
from app.core.response import success_response
from app.models.user import User
from app.models.job import JobCategory, JobStatus
from app.schemas.job import JobCreate, JobUpdate, JobApplyCreate
from app.services.job_service import JobService

router = APIRouter(prefix="/jobs", tags=["jobs"])


# ── Job CRUD ──────────────────────────────────────────────────


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_job(
    request: JobCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰 등록 (FARMER만)"""
    service = JobService(db=db)
    job = service.create_job(current_user.id, request)
    return success_response(job.model_dump())


@router.get("/nearby", status_code=status.HTTP_200_OK)
async def search_nearby_jobs(
    lat: float = Query(..., ge=-90, le=90, description="위도"),
    lng: float = Query(..., ge=-180, le=180, description="경도"),
    radius_km: float = Query(default=30.0, gt=0, le=500, description="반경 (km)"),
    category: Optional[JobCategory] = Query(None, description="작업 카테고리 필터"),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """지도 기반 주변 작업 의뢰 검색"""
    service = JobService(db=db)
    jobs = service.search_nearby_jobs(lat, lng, radius_km, category)
    return success_response([j.model_dump() for j in jobs])


@router.get("", status_code=status.HTTP_200_OK)
async def list_jobs(
    status_filter: Optional[JobStatus] = Query(None, alias="status", description="상태 필터"),
    category: Optional[JobCategory] = Query(None, description="카테고리 필터"),
    mine: bool = Query(False, description="내 의뢰만 조회"),
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰 목록 (필터: status, category, mine)"""
    service = JobService(db=db)
    if mine:
        result = service.get_my_jobs(current_user.id, skip=skip, limit=limit)
    else:
        result = service.get_open_jobs(skip=skip, limit=limit)
    return success_response(
        [j.model_dump() for j in result.items],
        meta={
            "total": result.total,
            "skip": result.skip,
            "limit": result.limit,
            "has_more": result.has_more,
        },
    )


@router.get("/{job_id}", status_code=status.HTTP_200_OK)
async def get_job(
    job_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰 상세 조회"""
    service = JobService(db=db)
    job = service.get_job(job_id)
    return success_response(job.model_dump())


@router.patch("/{job_id}", status_code=status.HTTP_200_OK)
async def update_job(
    job_id: UUID,
    request: JobUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰 수정 (본인만)"""
    service = JobService(db=db)
    job = service.update_job(job_id, current_user.id, request)
    return success_response(job.model_dump())


@router.delete("/{job_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_job(
    job_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰 삭제 (본인만)"""
    service = JobService(db=db)
    service.delete_job(job_id, current_user.id)
    return None


# ── Job Apply ─────────────────────────────────────────────────


@router.post("/{job_id}/apply", status_code=status.HTTP_201_CREATED)
async def apply_to_job(
    job_id: UUID,
    request: JobApplyCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰에 지원 (파트너)"""
    service = JobService(db=db)
    apply = service.apply_to_job(job_id, current_user.id, request)
    return success_response(apply.model_dump())


@router.get("/{job_id}/applies", status_code=status.HTTP_200_OK)
async def get_job_applies(
    job_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """작업 의뢰의 지원 목록 조회 (의뢰 작성자만)"""
    service = JobService(db=db)
    applies = service.get_job_applies(job_id, current_user.id)
    return success_response([a.model_dump() for a in applies])


@router.post("/applies/{apply_id}/accept", status_code=status.HTTP_200_OK)
async def accept_apply(
    apply_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """지원 수락 (의뢰 작성자)"""
    service = JobService(db=db)
    apply = service.accept_apply(apply_id, current_user.id)
    return success_response(apply.model_dump())


@router.post("/applies/{apply_id}/reject", status_code=status.HTTP_200_OK)
async def reject_apply(
    apply_id: UUID,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """지원 거절 (의뢰 작성자)"""
    service = JobService(db=db)
    apply = service.reject_apply(apply_id, current_user.id)
    return success_response(apply.model_dump())
