from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse


class AppException(HTTPException):
    pass


class NotFoundError(AppException):
    def __init__(self, detail: str = "리소스를 찾을 수 없습니다"):
        super().__init__(status_code=404, detail=detail)


class UnauthorizedError(AppException):
    def __init__(self, detail: str = "인증이 필요합니다"):
        super().__init__(status_code=401, detail=detail)


class ForbiddenError(AppException):
    def __init__(self, detail: str = "접근 권한이 없습니다"):
        super().__init__(status_code=403, detail=detail)


class ConflictError(AppException):
    def __init__(self, detail: str = "이미 존재하는 데이터입니다"):
        super().__init__(status_code=409, detail=detail)


class ValidationError(AppException):
    def __init__(self, detail: str = "유효하지 않은 입력값입니다"):
        super().__init__(status_code=422, detail=detail)


class RateLimitError(AppException):
    def __init__(self, detail: str = "요청 횟수를 초과했습니다"):
        super().__init__(status_code=429, detail=detail)


def add_exception_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppException)
    async def app_exception_handler(request: Request, exc: AppException):
        return JSONResponse(
            status_code=exc.status_code,
            content={"success": False, "data": None, "error": exc.detail, "meta": None},
        )

    @app.exception_handler(HTTPException)
    async def http_exception_handler(request: Request, exc: HTTPException):
        return JSONResponse(
            status_code=exc.status_code,
            content={"success": False, "data": None, "error": exc.detail, "meta": None},
        )
