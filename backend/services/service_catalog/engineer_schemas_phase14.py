# ============================================================================
# PHASE 14: Engineer Management Pydantic Schemas
# Request and Response Models for API Validation
# ============================================================================

from pydantic import BaseModel, Field, EmailStr, validator
from typing import Optional, List, Dict, Any
from datetime import datetime, date, time
from enum import Enum


# ============================================================================
# ENUMS
# ============================================================================

class ExpertiseLevelSchema(str, Enum):
    """Expertise level options"""
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class ProficiencyLevelSchema(str, Enum):
    """Service proficiency level options"""
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class TaskStatusSchema(str, Enum):
    """Task status options"""
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class NotificationTypeSchema(str, Enum):
    """Notification type options"""
    NEW_ASSIGNMENT = "new_assignment"
    RATING_RECEIVED = "rating_received"
    PERFORMANCE_ALERT = "performance_alert"
    SYSTEM_MESSAGE = "system_message"
    TASK_UPDATE = "task_update"


class SeveritySchema(str, Enum):
    """Severity level options"""
    INFO = "info"
    WARNING = "warning"
    CRITICAL = "critical"


# ============================================================================
# BASE SCHEMAS
# ============================================================================

class EngineerProfileBase(BaseModel):
    """Base schema for engineer profile"""
    specialization: str = Field(..., min_length=1, max_length=255)
    expertise_level: ExpertiseLevelSchema = ExpertiseLevelSchema.INTERMEDIATE
    certification_number: Optional[str] = None
    certification_expiry: Optional[datetime] = None
    experience_years: int = Field(default=0, ge=0)
    profile_picture_url: Optional[str] = None
    profile_picture_base64: Optional[str] = None
    bio_ar: Optional[str] = None
    bio_en: Optional[str] = None
    is_available: bool = True
    availability_hours: Dict[str, str] = Field(default_factory=lambda: {"from": "08:00", "to": "18:00"})
    languages: List[str] = Field(default_factory=lambda: ["ar", "en"])

    class Config:
        schema_extra = {
            "example": {
                "specialization": "ميكانيكا",
                "expertise_level": "intermediate",
                "experience_years": 5,
                "bio_ar": "فني ميكانيكا محترف",
                "bio_en": "Professional Mechanic"
            }
        }


class EngineerProfileCreate(EngineerProfileBase):
    """Schema for creating engineer profile"""
    user_id: int = Field(..., gt=0)


class EngineerProfileUpdate(BaseModel):
    """Schema for updating engineer profile"""
    specialization: Optional[str] = None
    expertise_level: Optional[ExpertiseLevelSchema] = None
    certification_number: Optional[str] = None
    certification_expiry: Optional[datetime] = None
    experience_years: Optional[int] = None
    profile_picture_url: Optional[str] = None
    bio_ar: Optional[str] = None
    bio_en: Optional[str] = None
    is_available: Optional[bool] = None


class EngineerProfileResponse(EngineerProfileBase):
    """Response schema for engineer profile"""
    id: int
    user_id: int
    rating: float
    total_ratings: int
    total_tasks_completed: int
    performance_score: float
    is_active: bool
    is_certified: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER SERVICES SCHEMAS
# ============================================================================

class EngineerServiceBase(BaseModel):
    """Base schema for engineer service assignment"""
    proficiency_level: ProficiencyLevelSchema = ProficiencyLevelSchema.INTERMEDIATE
    years_of_experience: int = Field(default=0, ge=0)
    total_completed: int = Field(default=0, ge=0)
    success_rate: float = Field(default=100.0, ge=0, le=100)


class EngineerServiceAssign(BaseModel):
    """Schema for assigning service to engineer"""
    engineer_id: int = Field(..., gt=0)
    service_id: int = Field(..., gt=0)
    proficiency_level: ProficiencyLevelSchema = ProficiencyLevelSchema.INTERMEDIATE
    years_of_experience: int = Field(default=0, ge=0)


class EngineerServiceResponse(EngineerServiceBase):
    """Response schema for engineer service"""
    id: int
    engineer_id: int
    service_id: int
    is_active: bool
    assigned_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER RATING SCHEMAS
# ============================================================================

class EngineerRatingBase(BaseModel):
    """Base schema for engineer rating"""
    rating: float = Field(..., ge=1, le=5)
    review_ar: Optional[str] = None
    review_en: Optional[str] = None
    review_categories: Dict[str, float] = Field(
        default_factory=lambda: {"professionalism": 5, "punctuality": 5, "quality": 5}
    )


class EngineerRatingCreate(EngineerRatingBase):
    """Schema for creating rating"""
    engineer_id: int = Field(..., gt=0)
    customer_id: int = Field(..., gt=0)
    task_id: Optional[int] = None


class EngineerRatingResponse(EngineerRatingBase):
    """Response schema for engineer rating"""
    id: int
    engineer_id: int
    customer_id: int
    task_id: Optional[int]
    is_verified: bool
    created_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER PERFORMANCE SCHEMAS
# ============================================================================

class EngineerPerformanceResponse(BaseModel):
    """Response schema for engineer performance"""
    id: int
    engineer_id: int
    total_tasks: int
    completed_tasks: int
    failed_tasks: int
    average_rating: float
    completion_time_avg: int
    customer_satisfaction: float
    on_time_completion_rate: float
    quality_score: float
    efficiency_score: float
    total_performance_score: float
    monthly_target_achievement: float
    badges: List[str]
    achievements: List[str]
    performance_status: str
    last_updated: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER AVAILABILITY SCHEMAS
# ============================================================================

class AvailabilitySchedule(BaseModel):
    """Schema for availability on a day"""
    day_of_week: str = Field(..., pattern="^(SAT|SUN|MON|TUE|WED|THU|FRI)$")
    start_time: time
    end_time: time
    is_available: bool = True
    notes: Optional[str] = None


class EngineerAvailabilityResponse(AvailabilitySchedule):
    """Response schema for availability"""
    id: int
    engineer_id: int
    created_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER TASK ASSIGNMENT SCHEMAS
# ============================================================================

class EngineerTaskAssignmentCreate(BaseModel):
    """Schema for assigning task to engineer"""
    engineer_id: int = Field(..., gt=0)
    work_order_id: int = Field(..., gt=0)
    notes: Optional[str] = None


class TaskStatusUpdate(BaseModel):
    """Schema for updating task status"""
    status: TaskStatusSchema
    notes: Optional[str] = None
    quality_feedback: Optional[str] = None
    time_spent_minutes: Optional[int] = None


class EngineerTaskAssignmentResponse(BaseModel):
    """Response schema for task assignment"""
    id: int
    engineer_id: int
    work_order_id: int
    assigned_at: datetime
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    status: TaskStatusSchema
    notes: Optional[str]
    time_spent_minutes: Optional[int]
    quality_feedback: Optional[str]

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER NOTIFICATION SCHEMAS
# ============================================================================

class EngineerNotificationCreate(BaseModel):
    """Schema for creating notification"""
    engineer_id: int = Field(..., gt=0)
    notification_type: NotificationTypeSchema
    title_ar: str = Field(..., min_length=1)
    title_en: str = Field(..., min_length=1)
    message_ar: str = Field(..., min_length=1)
    message_en: str = Field(..., min_length=1)
    severity: SeveritySchema = SeveritySchema.INFO
    related_task_id: Optional[int] = None


class EngineerNotificationResponse(BaseModel):
    """Response schema for notification"""
    id: int
    engineer_id: int
    notification_type: NotificationTypeSchema
    title_ar: str
    title_en: str
    message_ar: str
    message_en: str
    severity: SeveritySchema
    related_task_id: Optional[int]
    is_read: bool
    read_at: Optional[datetime]
    created_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER CERTIFICATE SCHEMAS
# ============================================================================

class EngineerCertificateBase(BaseModel):
    """Base schema for engineer certificate"""
    certificate_name_ar: str = Field(..., min_length=1)
    certificate_name_en: str = Field(..., min_length=1)
    issuing_authority: Optional[str] = None
    issue_date: date
    expiry_date: Optional[date] = None
    certificate_number: Optional[str] = None
    certificate_url: Optional[str] = None


class EngineerCertificateCreate(EngineerCertificateBase):
    """Schema for creating certificate"""
    engineer_id: int = Field(..., gt=0)


class EngineerCertificateResponse(EngineerCertificateBase):
    """Response schema for certificate"""
    id: int
    engineer_id: int
    is_verified: bool
    is_valid: bool
    verified_by: Optional[int]
    verified_at: Optional[datetime]
    created_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER CHANGE LOG SCHEMAS
# ============================================================================

class EngineerChangeLogResponse(BaseModel):
    """Response schema for change log"""
    id: int
    engineer_id: int
    changed_by: Optional[int]
    change_type: str
    field_name: Optional[str]
    old_value: Optional[str]
    new_value: Optional[str]
    change_reason: Optional[str]
    metadata: Dict[str, Any]
    created_at: datetime

    class Config:
        from_attributes = True


# ============================================================================
# FILTER & SEARCH SCHEMAS
# ============================================================================

class EngineerFilterParams(BaseModel):
    """Schema for filtering engineers"""
    specialization: Optional[str] = None
    expertise_level: Optional[ExpertiseLevelSchema] = None
    is_available: Optional[bool] = None
    min_rating: Optional[float] = Field(default=None, ge=0, le=5)
    skip: int = Field(default=0, ge=0)
    limit: int = Field(default=100, ge=1, le=500)

    class Config:
        schema_extra = {
            "example": {
                "specialization": "ميكانيكا",
                "expertise_level": "expert",
                "is_available": True,
                "min_rating": 4.0,
                "skip": 0,
                "limit": 20
            }
        }


class TaskFilterParams(BaseModel):
    """Schema for filtering tasks"""
    status: Optional[TaskStatusSchema] = None
    engineer_id: Optional[int] = None
    skip: int = Field(default=0, ge=0)
    limit: int = Field(default=100, ge=1, le=500)


# ============================================================================
# STATISTICS & ANALYTICS SCHEMAS
# ============================================================================

class EngineerStatistics(BaseModel):
    """Schema for engineer statistics"""
    total_engineers: int
    active_engineers: int
    available_engineers: int
    average_rating: float
    total_services_assigned: int
    total_tasks_completed: int
    average_performance_score: float

    class Config:
        schema_extra = {
            "example": {
                "total_engineers": 25,
                "active_engineers": 22,
                "available_engineers": 15,
                "average_rating": 4.5,
                "total_services_assigned": 150,
                "total_tasks_completed": 500,
                "average_performance_score": 85.3
            }
        }


class SpecializationStats(BaseModel):
    """Schema for specialization statistics"""
    specialization: str
    engineer_count: int
    average_rating: float
    total_tasks_completed: int
    average_performance_score: float


# ============================================================================
# BULK OPERATIONS SCHEMAS
# ============================================================================

class BulkAssignServices(BaseModel):
    """Schema for bulk assigning services to engineer"""
    engineer_id: int = Field(..., gt=0)
    service_ids: List[int] = Field(..., min_items=1)
    proficiency_level: ProficiencyLevelSchema = ProficiencyLevelSchema.INTERMEDIATE


class BulkStatusUpdate(BaseModel):
    """Schema for bulk updating task statuses"""
    task_ids: List[int] = Field(..., min_items=1)
    status: TaskStatusSchema


# ============================================================================
# RESPONSE WRAPPERS
# ============================================================================

class EngineerListResponse(BaseModel):
    """Wrapper for engineer list responses"""
    total: int
    skip: int
    limit: int
    data: List[EngineerProfileResponse]

    class Config:
        schema_extra = {
            "example": {
                "total": 50,
                "skip": 0,
                "limit": 20,
                "data": []
            }
        }


class NotificationListResponse(BaseModel):
    """Wrapper for notification list responses"""
    total: int
    unread: int
    data: List[EngineerNotificationResponse]


# ============================================================================
# ERROR RESPONSE SCHEMAS
# ============================================================================

class ErrorResponse(BaseModel):
    """Standard error response"""
    status: int
    message_ar: str
    message_en: str
    error_code: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)

    class Config:
        schema_extra = {
            "example": {
                "status": 400,
                "message_ar": "البيانات المدخلة غير صحيحة",
                "message_en": "Invalid input data",
                "error_code": "INVALID_INPUT",
                "timestamp": "2024-01-14T10:30:00"
            }
        }


class ValidationErrorResponse(BaseModel):
    """Validation error response"""
    status: int
    message_ar: str
    message_en: str
    errors: List[Dict[str, Any]]
    timestamp: datetime = Field(default_factory=datetime.utcnow)


# ============================================================================
# End of Phase 14: Engineer Management Schemas
# ============================================================================