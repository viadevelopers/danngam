from sqlalchemy.orm import Session
from app.schemas.user import UserRead, UserUpdate, UserProfile
from app.core.exceptions import NotFoundError
from app.repositories.user_repository import UserRepository
from app.repositories.farmland_repository import FarmlandRepository
from app.repositories.equipment_repository import EquipmentRepository


class UserService:
    def __init__(self, db: Session):
        self._user_repo = UserRepository(db)
        self._farmland_repo = FarmlandRepository(db)
        self._equipment_repo = EquipmentRepository(db)

    def get_profile(self, user_id) -> UserProfile:
        """Return full user profile including aggregate counts."""
        user = self._user_repo.get(user_id)
        if not user:
            raise NotFoundError("사용자를 찾을 수 없습니다")
        farmland_count = self._farmland_repo.count_by_user(user_id)
        equipment_count = self._equipment_repo.count_by_supplier(user_id)
        data = UserRead.model_validate(user).model_dump()
        data["farmland_count"] = farmland_count
        data["equipment_count"] = equipment_count
        return UserProfile(**data)

    def update_profile(self, user_id, request: UserUpdate) -> UserRead:
        """Apply partial updates to a user's profile fields."""
        user = self._user_repo.get(user_id)
        if not user:
            raise NotFoundError("사용자를 찾을 수 없습니다")
        update_data = request.model_dump(exclude_unset=True)
        for field, value in update_data.items():
            setattr(user, field, value)
        self._user_repo.update(user)
        return UserRead.model_validate(user)

    def update_profile_image(self, user_id, image_url: str) -> UserRead:
        """Update the user's profile image URL."""
        user = self._user_repo.update_profile_image(user_id, image_url)
        if not user:
            raise NotFoundError("사용자를 찾을 수 없습니다")
        return UserRead.model_validate(user)
