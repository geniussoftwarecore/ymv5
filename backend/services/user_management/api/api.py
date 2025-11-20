from fastapi import APIRouter

from api.v1.auth import router as auth_router
from api.v1.dashboard import router as dashboard_router

api_router = APIRouter()
api_router.include_router(auth_router, prefix="/auth", tags=["authentication"])
api_router.include_router(dashboard_router, prefix="/dashboard", tags=["dashboard"])
# api_router.include_router(users_router, prefix="/users", tags=["users"])  # TODO: Create users router
