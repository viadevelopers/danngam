from typing import List, Optional
from uuid import UUID
from sqlalchemy.orm import Session
from geoalchemy2.shape import from_shape, to_shape
from shapely.geometry import Point
from app.models.job import Job, JobCategory, JobStatus
from app.models.job_apply import JobApply, JobApplyStatus
from app.schemas.job import (
    JobCreate, JobUpdate, JobResponse, JobListResponse,
    JobApplyCreate, JobApplyResponse,
)
from app.core.exceptions import NotFoundError, ForbiddenError, ConflictError, ValidationError
from app.repositories.job_repository import JobRepository, JobApplyRepository


def _extract_lat_lng(job: Job):
    """Extract (lat, lng) tuple from the GIS location field."""
    if job.location is None:
        return None, None
    try:
        point = to_shape(job.location)
        return point.y, point.x  # lat = y, lng = x
    except Exception:
        return None, None


def _job_to_response(job: Job) -> JobResponse:
    lat, lng = _extract_lat_lng(job)
    return JobResponse(
        id=job.id,
        user_id=job.user_id,
        category=job.category,
        subcategory=job.subcategory,
        title=job.title,
        description=job.description,
        lat=lat,
        lng=lng,
        address=job.address,
        budget=job.budget,
        status=job.status,
        scheduled_date=job.scheduled_date,
        scheduled_time=job.scheduled_time,
        matched_partner_id=job.matched_partner_id,
        created_at=job.created_at,
        updated_at=job.updated_at,
    )


# 허용되는 상태 전이 맵
_VALID_STATUS_TRANSITIONS = {
    JobStatus.OPEN: {JobStatus.MATCHED, JobStatus.CANCELLED},
    JobStatus.MATCHED: {JobStatus.IN_PROGRESS, JobStatus.CANCELLED},
    JobStatus.IN_PROGRESS: {JobStatus.DONE, JobStatus.CANCELLED},
    JobStatus.DONE: set(),
    JobStatus.CANCELLED: set(),
}


class JobService:
    def __init__(self, db: Session):
        self._job_repo = JobRepository(db)
        self._apply_repo = JobApplyRepository(db)

    # ── Job CRUD ──────────────────────────────────────────────

    def create_job(self, user_id: UUID, request: JobCreate) -> JobResponse:
        """새 작업 의뢰를 등록합니다."""
        location = from_shape(Point(request.lng, request.lat), srid=4326)
        job = Job(
            user_id=user_id,
            category=request.category,
            subcategory=request.subcategory,
            title=request.title,
            description=request.description,
            location=location,
            address=request.address,
            budget=request.budget,
            status=JobStatus.OPEN,
            scheduled_date=request.scheduled_date,
            scheduled_time=request.scheduled_time,
        )
        self._job_repo.create(job)
        return _job_to_response(job)

    def get_job(self, job_id: UUID) -> JobResponse:
        """작업 의뢰 상세 조회"""
        job = self._job_repo.get(job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        return _job_to_response(job)

    def get_my_jobs(self, user_id: UUID, skip: int = 0, limit: int = 20) -> JobListResponse:
        """내가 등록한 작업 의뢰 목록"""
        jobs = self._job_repo.get_by_user(user_id, skip=skip, limit=limit)
        total = self._job_repo.count_by_user(user_id)
        return JobListResponse(
            items=[_job_to_response(j) for j in jobs],
            total=total,
            skip=skip,
            limit=limit,
            has_more=(skip + limit) < total,
        )

    def get_open_jobs(self, skip: int = 0, limit: int = 20) -> JobListResponse:
        """공개 작업 의뢰 목록 (OPEN 상태만)"""
        jobs = self._job_repo.get_open_jobs(skip=skip, limit=limit)
        total = self._job_repo.count_open_jobs()
        return JobListResponse(
            items=[_job_to_response(j) for j in jobs],
            total=total,
            skip=skip,
            limit=limit,
            has_more=(skip + limit) < total,
        )

    def update_job(self, job_id: UUID, user_id: UUID, request: JobUpdate) -> JobResponse:
        """작업 의뢰 수정 (의뢰자만 가능)"""
        job = self._job_repo.get(job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.user_id != user_id:
            raise ForbiddenError("해당 작업 의뢰에 접근 권한이 없습니다")

        update_data = request.model_dump(exclude_unset=True)

        # 상태 전이 검증
        new_status = update_data.get("status")
        if new_status is not None:
            if new_status not in _VALID_STATUS_TRANSITIONS.get(job.status, set()):
                raise ValidationError(
                    f"'{job.status.value}' 상태에서 '{new_status.value}'(으)로 변경할 수 없습니다"
                )

        # lat/lng 처리
        lat = update_data.pop("lat", None)
        lng = update_data.pop("lng", None)

        for field, value in update_data.items():
            if hasattr(job, field):
                setattr(job, field, value)

        if lat is not None and lng is not None:
            job.location = from_shape(Point(lng, lat), srid=4326)

        self._job_repo.update(job)
        return _job_to_response(job)

    def delete_job(self, job_id: UUID, user_id: UUID) -> None:
        """작업 의뢰 삭제 (의뢰자만 가능)"""
        job = self._job_repo.get(job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.user_id != user_id:
            raise ForbiddenError("해당 작업 의뢰에 접근 권한이 없습니다")
        self._job_repo.delete(job)

    def search_nearby_jobs(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str] = None,
    ) -> List[JobResponse]:
        """반경 내 공개 작업 의뢰 검색"""
        jobs = self._job_repo.search_nearby(lat, lng, radius_km, category)
        return [_job_to_response(j) for j in jobs]

    # ── Job Apply ─────────────────────────────────────────────

    def apply_to_job(self, job_id: UUID, partner_id: UUID, request: JobApplyCreate) -> JobApplyResponse:
        """작업 의뢰에 지원합니다."""
        job = self._job_repo.get(job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.status != JobStatus.OPEN:
            raise ValidationError("지원 가능한 상태가 아닙니다")
        if job.user_id == partner_id:
            raise ValidationError("본인의 작업 의뢰에는 지원할 수 없습니다")

        existing = self._apply_repo.find_existing(job_id, partner_id)
        if existing:
            raise ConflictError("이미 지원한 작업입니다")

        apply = JobApply(
            job_id=job_id,
            partner_id=partner_id,
            message=request.message,
            proposed_price=request.proposed_price,
            status=JobApplyStatus.PENDING,
        )
        self._apply_repo.create(apply)
        return JobApplyResponse.model_validate(apply)

    def get_job_applies(self, job_id: UUID, user_id: UUID) -> List[JobApplyResponse]:
        """작업 의뢰의 지원 목록 조회 (의뢰자만 가능)"""
        job = self._job_repo.get(job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.user_id != user_id:
            raise ForbiddenError("해당 작업 의뢰에 접근 권한이 없습니다")

        applies = self._apply_repo.get_by_job(job_id)
        return [JobApplyResponse.model_validate(a) for a in applies]

    def accept_apply(self, apply_id: UUID, user_id: UUID) -> JobApplyResponse:
        """지원을 수락하고, 작업을 MATCHED 상태로 전환합니다."""
        apply = self._apply_repo.get(apply_id)
        if not apply:
            raise NotFoundError("지원 내역을 찾을 수 없습니다")

        job = self._job_repo.get(apply.job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.user_id != user_id:
            raise ForbiddenError("해당 작업 의뢰에 접근 권한이 없습니다")
        if job.status != JobStatus.OPEN:
            raise ValidationError("매칭 가능한 상태가 아닙니다")

        # 수락 처리
        apply.status = JobApplyStatus.ACCEPTED
        self._apply_repo.update(apply)

        # 작업 매칭 처리
        job.status = JobStatus.MATCHED
        job.matched_partner_id = apply.partner_id
        self._job_repo.update(job)

        # 나머지 지원은 거절 처리
        other_applies = self._apply_repo.get_by_job(apply.job_id)
        for other in other_applies:
            if other.id != apply_id and other.status == JobApplyStatus.PENDING:
                other.status = JobApplyStatus.REJECTED
                self._apply_repo.update(other)

        return JobApplyResponse.model_validate(apply)

    def reject_apply(self, apply_id: UUID, user_id: UUID) -> JobApplyResponse:
        """지원을 거절합니다."""
        apply = self._apply_repo.get(apply_id)
        if not apply:
            raise NotFoundError("지원 내역을 찾을 수 없습니다")

        job = self._job_repo.get(apply.job_id)
        if not job:
            raise NotFoundError("작업 의뢰를 찾을 수 없습니다")
        if job.user_id != user_id:
            raise ForbiddenError("해당 작업 의뢰에 접근 권한이 없습니다")
        if apply.status != JobApplyStatus.PENDING:
            raise ValidationError("대기 중인 지원만 거절할 수 있습니다")

        apply.status = JobApplyStatus.REJECTED
        self._apply_repo.update(apply)
        return JobApplyResponse.model_validate(apply)
