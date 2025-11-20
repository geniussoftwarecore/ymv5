"""
============================================================================
Error Handler Middleware - Phase 19
معالج الأخطاء الموحد لجميع الخدمات FastAPI
============================================================================
"""

from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from sqlalchemy.exc import SQLAlchemyError, IntegrityError
import logging
import time
from typing import Dict, Any
from datetime import datetime
import traceback

logger = logging.getLogger(__name__)

# ============================================================================
# CUSTOM EXCEPTIONS
# ============================================================================

class AppException(Exception):
    """Base application exception"""
    def __init__(
        self,
        message_ar: str,
        message_en: str,
        status_code: int = status.HTTP_400_BAD_REQUEST,
        error_code: str = "APP_ERROR",
        hint_ar: str = None,
        hint_en: str = None,
        user_action_ar: str = None,
        user_action_en: str = None,
    ):
        self.message_ar = message_ar
        self.message_en = message_en
        self.status_code = status_code
        self.error_code = error_code
        self.hint_ar = hint_ar
        self.hint_en = hint_en
        self.user_action_ar = user_action_ar
        self.user_action_en = user_action_en


class ValidationException(AppException):
    """Validation error"""
    def __init__(self, message_ar: str, message_en: str, **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="VALIDATION_ERROR",
            **kwargs,
        )


class AuthException(AppException):
    """Authentication error"""
    def __init__(self, message_ar: str, message_en: str, **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_401_UNAUTHORIZED,
            error_code="AUTH_ERROR",
            **kwargs,
        )


class PermissionException(AppException):
    """Permission error"""
    def __init__(self, message_ar: str, message_en: str, **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_403_FORBIDDEN,
            error_code="PERMISSION_ERROR",
            **kwargs,
        )


class NotFound(AppException):
    """Resource not found"""
    def __init__(self, resource_ar: str, resource_en: str, **kwargs):
        super().__init__(
            message_ar=f"{resource_ar} غير موجود",
            message_en=f"{resource_en} not found",
            status_code=status.HTTP_404_NOT_FOUND,
            error_code="NOT_FOUND",
            **kwargs,
        )


class ConflictException(AppException):
    """Resource conflict"""
    def __init__(self, message_ar: str, message_en: str, **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_409_CONFLICT,
            error_code="CONFLICT_ERROR",
            **kwargs,
        )


class RateLimitException(AppException):
    """Rate limit exceeded"""
    def __init__(self, message_ar: str = "تم تجاوز حد الطلبات", 
                 message_en: str = "Rate limit exceeded", **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            error_code="RATE_LIMIT",
            **kwargs,
        )


class ServerException(AppException):
    """Internal server error"""
    def __init__(self, message_ar: str = "خطأ في الخادم",
                 message_en: str = "Internal server error", **kwargs):
        super().__init__(
            message_ar=message_ar,
            message_en=message_en,
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            error_code="SERVER_ERROR",
            **kwargs,
        )


# ============================================================================
# ERROR RESPONSE MODELS
# ============================================================================

def create_error_response(
    exception: AppException,
    request_id: str = None,
    timestamp: datetime = None,
) -> Dict[str, Any]:
    """Create standardized error response"""
    return {
        "success": False,
        "error": {
            "type": exception.error_code,
            "message": exception.message_en,
            "message_ar": exception.message_ar,
            "hint": exception.hint_en,
            "hint_ar": exception.hint_ar,
            "user_action": exception.user_action_en,
            "user_action_ar": exception.user_action_ar,
        },
        "request_id": request_id,
        "timestamp": (timestamp or datetime.utcnow()).isoformat(),
    }


def create_validation_error_response(
    errors: list,
    request_id: str = None,
) -> Dict[str, Any]:
    """Create validation error response"""
    return {
        "success": False,
        "error": {
            "type": "VALIDATION_ERROR",
            "message": "Validation failed",
            "message_ar": "فشل التحقق من البيانات",
            "details": errors,
        },
        "request_id": request_id,
        "timestamp": datetime.utcnow().isoformat(),
    }


# ============================================================================
# MIDDLEWARE
# ============================================================================

async def error_handler_middleware(app: FastAPI):
    """
    إضافة معالج الأخطاء الشامل للتطبيق
    
    استخدام:
    ```python
    app = FastAPI()
    await error_handler_middleware(app)
    ```
    """

    @app.exception_handler(AppException)
    async def app_exception_handler(request: Request, exc: AppException):
        logger.error(
            f"App Exception: {exc.error_code} - {exc.message_en}",
            extra={
                "request_id": request.headers.get("X-Request-ID"),
                "method": request.method,
                "path": request.url.path,
            },
        )

        return JSONResponse(
            status_code=exc.status_code,
            content=create_error_response(
                exc,
                request_id=request.headers.get("X-Request-ID"),
            ),
        )

    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(request: Request, exc: RequestValidationError):
        errors = []
        for error in exc.errors():
            errors.append({
                "field": ".".join(str(x) for x in error["loc"][1:]),
                "message": error["msg"],
                "type": error["type"],
            })

        logger.warning(
            f"Validation Error: {len(errors)} field(s)",
            extra={
                "request_id": request.headers.get("X-Request-ID"),
                "method": request.method,
                "path": request.url.path,
                "errors": errors,
            },
        )

        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content=create_validation_error_response(
                errors,
                request_id=request.headers.get("X-Request-ID"),
            ),
        )

    @app.exception_handler(SQLAlchemyError)
    async def sqlalchemy_exception_handler(request: Request, exc: SQLAlchemyError):
        if isinstance(exc, IntegrityError):
            # Foreign key or unique constraint violation
            error_code = "INTEGRITY_ERROR"
            message_ar = "خطأ في سلامة البيانات"
            message_en = "Data integrity error"
            status_code = status.HTTP_409_CONFLICT
        else:
            error_code = "DATABASE_ERROR"
            message_ar = "خطأ في قاعدة البيانات"
            message_en = "Database error"
            status_code = status.HTTP_500_INTERNAL_SERVER_ERROR

        logger.error(
            f"Database Error: {error_code}",
            extra={
                "request_id": request.headers.get("X-Request-ID"),
                "method": request.method,
                "path": request.url.path,
                "error": str(exc),
            },
            exc_info=True,
        )

        return JSONResponse(
            status_code=status_code,
            content={
                "success": False,
                "error": {
                    "type": error_code,
                    "message": message_en,
                    "message_ar": message_ar,
                    "hint": "Please try again later",
                    "hint_ar": "يرجى المحاولة لاحقاً",
                },
                "request_id": request.headers.get("X-Request-ID"),
                "timestamp": datetime.utcnow().isoformat(),
            },
        )

    @app.exception_handler(Exception)
    async def general_exception_handler(request: Request, exc: Exception):
        logger.error(
            f"Unhandled Exception: {type(exc).__name__}",
            extra={
                "request_id": request.headers.get("X-Request-ID"),
                "method": request.method,
                "path": request.url.path,
                "error": str(exc),
                "traceback": traceback.format_exc(),
            },
            exc_info=True,
        )

        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={
                "success": False,
                "error": {
                    "type": "SERVER_ERROR",
                    "message": "An unexpected error occurred",
                    "message_ar": "حدث خطأ غير متوقع",
                    "hint": "Please try again later",
                    "hint_ar": "يرجى المحاولة لاحقاً",
                },
                "request_id": request.headers.get("X-Request-ID"),
                "timestamp": datetime.utcnow().isoformat(),
            },
        )

    # Request ID middleware
    @app.middleware("http")
    async def add_request_id_middleware(request: Request, call_next):
        request_id = request.headers.get("X-Request-ID", f"{int(time.time() * 1000)}")
        request.state.request_id = request_id

        response = await call_next(request)
        response.headers["X-Request-ID"] = request_id

        return response


# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def raise_validation_error(message_ar: str, message_en: str, **kwargs):
    """Raise validation exception"""
    raise ValidationException(message_ar, message_en, **kwargs)


def raise_auth_error(message_ar: str = "غير مصرح", 
                     message_en: str = "Unauthorized", **kwargs):
    """Raise auth exception"""
    raise AuthException(message_ar, message_en, **kwargs)


def raise_permission_error(message_ar: str = "ليس لديك الصلاحية",
                          message_en: str = "Permission denied", **kwargs):
    """Raise permission exception"""
    raise PermissionException(message_ar, message_en, **kwargs)


def raise_not_found(resource_ar: str, resource_en: str, **kwargs):
    """Raise not found exception"""
    raise NotFound(resource_ar, resource_en, **kwargs)