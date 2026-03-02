from typing import TypeVar, Generic, Type, Optional, List, Any
from sqlalchemy.orm import Session
from app.models.base import BaseModel

ModelT = TypeVar("ModelT", bound=BaseModel)


class BaseRepository(Generic[ModelT]):
    def __init__(self, model: Type[ModelT], db: Session):
        self.model = model
        self.db = db

    def get(self, id: Any) -> Optional[ModelT]:
        return self.db.query(self.model).filter(self.model.id == id).first()

    def get_by(self, field: str, value: Any) -> Optional[ModelT]:
        return self.db.query(self.model).filter(
            getattr(self.model, field) == value
        ).first()

    def get_all(self, skip: int = 0, limit: int = 20) -> List[ModelT]:
        return self.db.query(self.model).offset(skip).limit(limit).all()

    def create(self, obj: ModelT) -> ModelT:
        self.db.add(obj)
        self.db.commit()
        self.db.refresh(obj)
        return obj

    def update(self, obj: ModelT) -> ModelT:
        self.db.commit()
        self.db.refresh(obj)
        return obj

    def delete(self, obj: ModelT) -> None:
        self.db.delete(obj)
        self.db.commit()

    def exists(self, id: Any) -> bool:
        return self.db.query(self.model).filter(self.model.id == id).count() > 0
