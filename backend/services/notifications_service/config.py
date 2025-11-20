# Configuration settings for Notifications Service
from typing import Optional, List
from pydantic_settings import BaseSettings
from pydantic import ConfigDict
import os

class Settings(BaseSettings):
    """Global settings for Notifications Service"""
    
    # Project settings
    PROJECT_NAME: str = "Notifications Service"
    API_V1_STR: str = "/api/v1"
    
    # Database settings
    DATABASE_URL: Optional[str] = None
    
    # Security settings
    SECRET_KEY: str = "your-secret-key-here"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    
    # CORS settings
    BACKEND_CORS_ORIGINS: List[str] = []
    
    # Environment
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    
    # Email settings (SMTP)
    SMTP_HOST: Optional[str] = None
    SMTP_PORT: Optional[int] = None
    SMTP_USER: Optional[str] = None
    SMTP_PASSWORD: Optional[str] = None
    SMTP_FROM_EMAIL: Optional[str] = None
    SMTP_FROM_NAME: str = "Yaman Workshop System"
    
    # Twilio settings (for SMS and WhatsApp)
    TWILIO_ACCOUNT_SID: Optional[str] = None
    TWILIO_AUTH_TOKEN: Optional[str] = None
    TWILIO_PHONE_NUMBER: Optional[str] = None  # From number for SMS
    TWILIO_WHATSAPP_NUMBER: Optional[str] = None  # From number for WhatsApp
    
    # File upload settings
    MAX_FILE_SIZE: int = 10485760  # 10MB
    UPLOAD_DIR: str = "./uploads"
    
    # Redis settings (optional for caching/queuing)
    REDIS_URL: Optional[str] = None
    
    # Notification settings
    MAX_MESSAGE_LENGTH: int = 160  # SMS length
    EMAIL_MAX_LENGTH: int = 5000
    BATCH_SIZE: int = 100  # Process recipients in batches
    ENABLE_EMAIL: bool = True
    ENABLE_SMS: bool = True
    ENABLE_WHATSAPP: bool = True
    
    model_config = ConfigDict(
        env_file=".env",
        case_sensitive=True,
        extra="ignore"
    )

settings = Settings()