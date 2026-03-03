from typing import List, Optional
from uuid import UUID
from sqlalchemy import cast
from sqlalchemy.orm import Session
from geoalchemy2 import Geography
from geoalchemy2.functions import ST_MakePoint, ST_SetSRID
from sqlalchemy import func
from app.models.job import Job, JobStatus
from app.models.job_apply import JobApply
from app.repositories.base import BaseRepository


class JobRepository(BaseRepository[Job]):
    def __init__(self, db: Session):
        super().__init__(Job, db)

    def get_by_user(self, user_id: UUID, skip: int = 0, limit: int = 20) -> List[Job]:
        return (
            self.db.query(Job)
            .filter(Job.user_id == user_id)
            .order_by(Job.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def count_by_user(self, user_id: UUID) -> int:
        return self.db.query(Job).filter(Job.user_id == user_id).count()

    def get_open_jobs(self, skip: int = 0, limit: int = 20) -> List[Job]:
        return (
            self.db.query(Job)
            .filter(Job.status == JobStatus.OPEN)
            .order_by(Job.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def count_open_jobs(self) -> int:
        return self.db.query(Job).filter(Job.status == JobStatus.OPEN).count()

    def search_nearby(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str] = None,
    ) -> List[Job]:
        """ST_DWithin with geography cast: radius in meters."""
        point = ST_SetSRID(ST_MakePoint(lng, lat), 4326)
        q = self.db.query(Job).filter(
            Job.status == JobStatus.OPEN,
            func.ST_DWithin(
                cast(Job.location, Geography),
                cast(point, Geography),
                radius_km * 1000,
            )
        )
        if category:
            q = q.filter(Job.category == category)
        return q.order_by(Job.created_at.desc()).all()


class JobApplyRepository(BaseRepository[JobApply]):
    def __init__(self, db: Session):
        super().__init__(JobApply, db)

    def get_by_job(self, job_id: UUID) -> List[JobApply]:
        return (
            self.db.query(JobApply)
            .filter(JobApply.job_id == job_id)
            .order_by(JobApply.created_at.desc())
            .all()
        )

    def get_by_partner(self, partner_id: UUID, skip: int = 0, limit: int = 20) -> List[JobApply]:
        return (
            self.db.query(JobApply)
            .filter(JobApply.partner_id == partner_id)
            .order_by(JobApply.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def find_existing(self, job_id: UUID, partner_id: UUID) -> Optional[JobApply]:
        return (
            self.db.query(JobApply)
            .filter(JobApply.job_id == job_id, JobApply.partner_id == partner_id)
            .first()
        )
