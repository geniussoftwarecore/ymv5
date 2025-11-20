# Pydantic schemas for Notifications Service
from pydantic import BaseModel, Field, validator, EmailStr
from typing import List, Optional
from datetime import datetime
from enum import Enum

# ============================================================================
# ENUMS
# ============================================================================

class ChannelEnum(str, Enum):
    EMAIL = "Email"
    WHATSAPP = "WhatsApp"
    SMS = "SMS"

class AudienceTypeEnum(str, Enum):
    ALL = "all"
    ROLE_BASED = "role_based"
    SPECIFIC_USERS = "specific_users"

class DeliveryStatusEnum(str, Enum):
    PENDING = "pending"
    SENT = "sent"
    FAILED = "failed"

class NotificationStatusEnum(str, Enum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    FAILED = "failed"

# ============================================================================
# REQUEST SCHEMAS
# ============================================================================

class SendNotificationRequest(BaseModel):
    """Request to send a notification"""
    title: str = Field(..., min_length=1, max_length=255, description="Notification title (for email subject)")
    content: str = Field(..., min_length=1, max_length=5000, description="Notification message content")
    channels: List[ChannelEnum] = Field(..., min_items=1, description="Channels to use (Email, WhatsApp, SMS)")
    audience_type: AudienceTypeEnum = Field(default=AudienceTypeEnum.ALL, description="Target audience type")
    audience_ids: Optional[List[int]] = Field(default=None, description="List of user IDs (for specific_users audience type)")
    target_roles: Optional[List[str]] = Field(default=None, description="Target roles (for role_based audience type)")
    
    @validator('channels')
    def validate_channels(cls, v):
        if not v:
            raise ValueError("At least one channel must be selected")
        return v
    
    @validator('content')
    def validate_content(cls, v):
        if not v or not v.strip():
            raise ValueError("Content cannot be empty")
        return v
    
    class Config:
        schema_extra = {
            "example": {
                "title": "الإجازة المقررة",
                "content": "تذكير بالعطلة المقررة في الأسبوع القادم",
                "channels": ["Email", "SMS"],
                "audience_type": "all"
            }
        }

# ============================================================================
# RESPONSE SCHEMAS
# ============================================================================

class DeliveryStats(BaseModel):
    """Delivery statistics for a channel"""
    channel: ChannelEnum
    sent: int = 0
    failed: int = 0
    
    class Config:
        schema_extra = {
            "example": {
                "channel": "Email",
                "sent": 45,
                "failed": 5
            }
        }

class SendNotificationResponse(BaseModel):
    """Response after sending notification"""
    id: int
    message: str
    total_recipients: int
    statistics: List[DeliveryStats]
    status: NotificationStatusEnum
    sent_at: datetime
    
    class Config:
        schema_extra = {
            "example": {
                "id": 1,
                "message": "تم إرسال الإشعار بنجاح",
                "total_recipients": 50,
                "statistics": [
                    {"channel": "Email", "sent": 50, "failed": 0},
                    {"channel": "SMS", "sent": 48, "failed": 2}
                ],
                "status": "completed",
                "sent_at": "2025-01-14T10:30:00"
            }
        }

class NotificationRecipientResponse(BaseModel):
    """Response for individual recipient delivery status"""
    id: int
    notification_id: int
    recipient_id: int
    recipient_name: Optional[str]
    recipient_email: Optional[str]
    recipient_phone: Optional[str]
    
    email_status: DeliveryStatusEnum
    email_error: Optional[str]
    
    whatsapp_status: DeliveryStatusEnum
    whatsapp_error: Optional[str]
    
    sms_status: DeliveryStatusEnum
    sms_error: Optional[str]
    
    created_at: datetime
    email_sent_at: Optional[datetime]
    whatsapp_sent_at: Optional[datetime]
    sms_sent_at: Optional[datetime]
    
    class Config:
        from_attributes = True
        schema_extra = {
            "example": {
                "id": 1,
                "notification_id": 1,
                "recipient_id": 5,
                "recipient_name": "أحمد علي",
                "recipient_email": "ahmed@example.com",
                "recipient_phone": "+966501234567",
                "email_status": "sent",
                "email_error": None,
                "whatsapp_status": "failed",
                "whatsapp_error": "Invalid phone number",
                "sms_status": "sent",
                "sms_error": None,
                "created_at": "2025-01-14T10:30:00",
                "email_sent_at": "2025-01-14T10:30:05",
                "whatsapp_sent_at": None,
                "sms_sent_at": "2025-01-14T10:30:10"
            }
        }

class NotificationSummary(BaseModel):
    """Summary of a notification"""
    id: int
    title: str
    content: str
    channels: str
    audience_type: str
    total_recipients: int
    email_sent: int
    email_failed: int
    whatsapp_sent: int
    whatsapp_failed: int
    sms_sent: int
    sms_failed: int
    status: NotificationStatusEnum
    sent_at: datetime
    sent_by_id: Optional[int]
    sent_by_name: Optional[str]
    sent_by_email: Optional[str]
    
    class Config:
        from_attributes = True
        schema_extra = {
            "example": {
                "id": 1,
                "title": "الإجازة المقررة",
                "content": "تذكير بالعطلة المقررة في الأسبوع القادم",
                "channels": "Email,SMS",
                "audience_type": "all",
                "total_recipients": 50,
                "email_sent": 50,
                "email_failed": 0,
                "whatsapp_sent": 0,
                "whatsapp_failed": 0,
                "sms_sent": 48,
                "sms_failed": 2,
                "status": "completed",
                "sent_at": "2025-01-14T10:30:00",
                "sent_by_id": 1,
                "sent_by_name": "عمر الإدارة",
                "sent_by_email": "admin@yaman.com"
            }
        }

class NotificationListResponse(BaseModel):
    """List of notifications"""
    total: int
    page: int
    page_size: int
    items: List[NotificationSummary]
    
    class Config:
        schema_extra = {
            "example": {
                "total": 50,
                "page": 1,
                "page_size": 10,
                "items": []
            }
        }

# ============================================================================
# ERROR SCHEMAS
# ============================================================================

class ErrorResponse(BaseModel):
    """Error response"""
    error: bool = True
    message: str
    code: str
    details: Optional[dict] = None
    
    class Config:
        schema_extra = {
            "example": {
                "error": True,
                "message": "فشل إرسال الإشعار",
                "code": "NOTIFICATION_SEND_FAILED",
                "details": {
                    "reason": "Invalid Twilio credentials"
                }
            }
        }