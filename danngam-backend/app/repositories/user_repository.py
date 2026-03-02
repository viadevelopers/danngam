from typing import Optional
from sqlalchemy.orm import Session
from app.models.user import User
from app.repositories.base import BaseRepository


class UserRepository(BaseRepository[User]):
    def __init__(self, db: Session):
        super().__init__(User, db)

    def get_by_phone(self, phone: str) -> Optional[User]:
        return self.db.query(User).filter(User.phone == phone).first()

    def update_profile_image(self, user_id, url: str) -> Optional[User]:
        user = self.get(user_id)
        if user:
            user.profile_image_url = url
            self.db.commit()
            self.db.refresh(user)
        return user
