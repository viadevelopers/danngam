"""
공통 Pydantic 스키마

스키마:
- PaginationMeta: 페이지네이션 메타데이터
- PagedResponse: 페이지네이션된 응답 (Generic)
"""

from pydantic import BaseModel
from typing import TypeVar, Generic, List

T = TypeVar("T")


class PaginationMeta(BaseModel):
    """
    페이지네이션 메타데이터 스키마

    필드:
    - total: 전체 아이템 수
    - skip: 건너뛴 아이템 수
    - limit: 페이지당 아이템 수
    - has_more: 다음 페이지 존재 여부
    """
    total: int
    skip: int
    limit: int
    has_more: bool


class PagedResponse(BaseModel, Generic[T]):
    """
    페이지네이션된 목록 응답 스키마 (Generic)

    필드:
    - items: 아이템 목록
    - meta: 페이지네이션 메타데이터
    """
    items: List[T]
    meta: PaginationMeta
