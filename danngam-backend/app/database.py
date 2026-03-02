# Backward compatibility shim
from app.core.database import get_db, engine, SessionLocal, Base  # noqa: F401
