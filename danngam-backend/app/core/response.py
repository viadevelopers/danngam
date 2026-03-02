from typing import Any, Optional


def success_response(data: Any = None, meta: Optional[dict] = None) -> dict:
    return {"success": True, "data": data, "error": None, "meta": meta}


def error_response(message: str, code: Optional[str] = None) -> dict:
    return {"success": False, "data": None, "error": message, "meta": {"code": code} if code else None}
