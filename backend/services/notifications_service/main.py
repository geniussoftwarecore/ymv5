# Main FastAPI application for Notifications Service
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging
import os
from contextlib import asynccontextmanager

from config import settings
from api_routes import router as notifications_router

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# ============================================================================
# LIFESPAN EVENTS
# ============================================================================

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Manage application startup and shutdown"""
    # Startup
    logger.info("Starting Notifications Service...")
    logger.info(f"Environment: {settings.ENVIRONMENT}")
    logger.info(f"Debug: {settings.DEBUG}")
    
    if settings.TWILIO_ACCOUNT_SID:
        logger.info("Twilio SMS/WhatsApp enabled")
    else:
        logger.warning("Twilio not configured - SMS/WhatsApp disabled")
    
    if settings.SMTP_HOST:
        logger.info("Email (SMTP) enabled")
    else:
        logger.warning("SMTP not configured - Email disabled")
    
    yield
    
    # Shutdown
    logger.info("Shutting down Notifications Service...")

# ============================================================================
# CREATE APP
# ============================================================================

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Notification sending service with multi-channel support (Email, SMS, WhatsApp)",
    version="1.0.0",
    lifespan=lifespan
)

# ============================================================================
# CORS MIDDLEWARE
# ============================================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS or ["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============================================================================
# ROUTES
# ============================================================================

@app.get("/health", tags=["Health"])
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": settings.PROJECT_NAME,
        "environment": settings.ENVIRONMENT
    }

@app.get("/", tags=["Root"])
async def root():
    """Root endpoint"""
    return {
        "message": f"Welcome to {settings.PROJECT_NAME}",
        "docs_url": "/docs",
        "openapi_url": "/openapi.json",
        "api_version": "1.0.0"
    }

# Include notification routes
app.include_router(notifications_router)

# ============================================================================
# EXCEPTION HANDLERS
# ============================================================================

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    """Handle all exceptions"""
    logger.error(f"Unhandled exception: {str(exc)}", exc_info=True)
    return JSONResponse(
        status_code=500,
        content={
            "error": True,
            "message": "حدث خطأ غير متوقع (Internal server error)",
            "code": "INTERNAL_ERROR"
        }
    )

# ============================================================================
# MAIN
# ============================================================================

if __name__ == "__main__":
    import uvicorn
    
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8007,  # Notifications service port
        reload=settings.DEBUG,
        log_level="info"
    )