# ============================================================================
# PHASE 18: Digital Guidance - Pydantic Validation Schemas
# Request/response validation with bilingual support
# ============================================================================

from pydantic import BaseModel, Field, validator
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum


# ============================================================================
# ENUMS FOR VALIDATION
# ============================================================================

class MediaTypeEnum(str, Enum):
    TEXT = "text"
    IMAGE = "image"
    VIDEO_YOUTUBE = "video_youtube"
    VIDEO_LOCAL = "video_local"
    PDF = "pdf"
    LINK = "link"


class InstructionTypeEnum(str, Enum):
    MANUAL = "manual"
    AI_GENERATED = "ai_generated"
    TEMPLATE = "template"
    SYSTEM = "system"


class StepStatusEnum(str, Enum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SKIPPED = "skipped"
    FAILED = "failed"
    BLOCKED = "blocked"


class SessionStatusEnum(str, Enum):
    ACTIVE = "active"
    PAUSED = "paused"
    COMPLETED = "completed"
    ABANDONED = "abandoned"
    ARCHIVED = "archived"


class PriorityEnum(str, Enum):
    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"
    CRITICAL = "critical"


# ============================================================================
# GUIDANCE INSTRUCTION SCHEMAS
# ============================================================================

class GuidanceMediaCreateRequest(BaseModel):
    """Create guidance media"""
    media_type: MediaTypeEnum
    title: Optional[str] = None
    description: Optional[str] = None
    media_url: Optional[str] = None
    youtube_video_id: Optional[str] = None
    local_file_path: Optional[str] = None
    file_size_bytes: Optional[int] = None
    mime_type: Optional[str] = None
    display_order: int = 0
    thumbnail_url: Optional[str] = None
    duration_seconds: Optional[int] = None


class GuidanceStepCreateRequest(BaseModel):
    """Create guidance step"""
    step_number: int = Field(..., ge=1)
    title: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    is_critical: bool = False
    is_optional: bool = False
    requires_evidence: bool = False
    requires_comment: bool = False
    duration_minutes: Optional[int] = Field(None, ge=1)
    max_duration_minutes: Optional[int] = None
    depends_on_step_id: Optional[int] = None
    media: List[GuidanceMediaCreateRequest] = []
    
    class Config:
        schema_extra = {
            "example": {
                "step_number": 1,
                "title": "إيقاف المحرك",
                "description": "تأكد من توقف المحرك بالكامل",
                "is_critical": True,
                "duration_minutes": 1
            }
        }


class GuidanceInstructionCreateRequest(BaseModel):
    """Create guidance instruction"""
    title: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    instruction_type: InstructionTypeEnum = InstructionTypeEnum.MANUAL
    priority: PriorityEnum = PriorityEnum.NORMAL
    work_order_id: Optional[int] = None
    inspection_id: Optional[int] = None
    target_roles: List[str] = []
    duration_minutes: Optional[int] = None
    is_required: bool = False
    steps: List[GuidanceStepCreateRequest] = []
    
    @validator('work_order_id', 'inspection_id', always=True)
    def check_relationship(cls, v, values):
        """At least one relationship must exist"""
        if v is None and values.get('inspection_id') is None and values.get('work_order_id') is None:
            raise ValueError("Either work_order_id or inspection_id must be provided")
        return v
    
    class Config:
        schema_extra = {
            "example": {
                "title": "تنظيف المحرك",
                "priority": "high",
                "work_order_id": 1,
                "target_roles": ["Engineer", "Supervisor"],
                "duration_minutes": 45
            }
        }


class GuidanceInstructionUpdateRequest(BaseModel):
    """Update guidance instruction"""
    title: Optional[str] = Field(None, max_length=255)
    description: Optional[str] = None
    priority: Optional[PriorityEnum] = None
    target_roles: Optional[List[str]] = None
    duration_minutes: Optional[int] = None
    is_required: Optional[bool] = None


# ============================================================================
# GUIDANCE SESSION SCHEMAS
# ============================================================================

class AssignGuidanceRequest(BaseModel):
    """Assign guidance to user"""
    guidance_id: int = Field(..., gt=0)
    assigned_to_id: int = Field(..., gt=0)
    work_order_id: Optional[int] = None
    inspection_id: Optional[int] = None
    
    class Config:
        schema_extra = {
            "example": {
                "guidance_id": 1,
                "assigned_to_id": 5,
                "work_order_id": 10
            }
        }


# ============================================================================
# STEP EXECUTION SCHEMAS
# ============================================================================

class StartStepExecutionRequest(BaseModel):
    """Start executing a step"""
    session_id: int = Field(..., gt=0)
    step_id: int = Field(..., gt=0)


class CompleteStepExecutionRequest(BaseModel):
    """Complete step execution"""
    execution_id: int = Field(..., gt=0)
    comment: Optional[str] = Field(None, max_length=1000)
    evidence_photo: Optional[str] = None
    evidence_video: Optional[str] = None
    
    class Config:
        schema_extra = {
            "example": {
                "execution_id": 42,
                "comment": "تم التنظيف بنجاح",
                "evidence_photo": "https://cdn.example.com/photo.jpg"
            }
        }


class FailStepExecutionRequest(BaseModel):
    """Mark step as failed"""
    execution_id: int = Field(..., gt=0)
    reason: str = Field(..., min_length=1, max_length=500)


class SkipStepExecutionRequest(BaseModel):
    """Skip step execution"""
    execution_id: int = Field(..., gt=0)
    reason: str = Field(..., min_length=1, max_length=500)


class ValidateStepExecutionRequest(BaseModel):
    """Supervisor validation of step"""
    execution_id: int = Field(..., gt=0)
    validation_notes: str = Field(..., min_length=1, max_length=1000)


# ============================================================================
# RESPONSE SCHEMAS
# ============================================================================

class GuidanceMediaResponse(BaseModel):
    """Guidance media response"""
    id: int
    media_type: str
    title: Optional[str]
    description: Optional[str]
    media_url: Optional[str]
    youtube_video_id: Optional[str]
    local_file_path: Optional[str]
    thumbnail_url: Optional[str]
    duration_seconds: Optional[int]
    display_order: int
    created_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceStepResponse(BaseModel):
    """Guidance step response"""
    id: int
    step_number: int
    title: str
    description: Optional[str]
    is_critical: bool
    is_optional: bool
    requires_evidence: bool
    requires_comment: bool
    duration_minutes: Optional[int]
    max_duration_minutes: Optional[int]
    media: List[GuidanceMediaResponse] = []
    created_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceInstructionResponse(BaseModel):
    """Full guidance instruction response"""
    id: int
    title: str
    description: Optional[str]
    instruction_type: str
    priority: str
    ai_model: Optional[str]
    ai_confidence: Optional[float]
    is_active: bool
    is_required: bool
    target_roles: List[str]
    duration_minutes: Optional[int]
    estimated_steps: int
    steps: List[GuidanceStepResponse] = []
    work_order_id: Optional[int]
    inspection_id: Optional[int]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceStepExecutionResponse(BaseModel):
    """Step execution response"""
    id: int
    step_id: int
    session_id: int
    execution_status: str
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    actual_duration_minutes: Optional[int]
    executed_by_id: Optional[int]
    user_comment: Optional[str]
    evidence_photo_url: Optional[str]
    evidence_video_url: Optional[str]
    validated_by_id: Optional[int]
    validation_notes: Optional[str]
    is_overdue: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceSessionResponse(BaseModel):
    """Guidance session response"""
    id: int
    guidance_id: int
    guidance: Optional[GuidanceInstructionResponse] = None
    assigned_to_id: int
    assigned_by_id: Optional[int]
    session_status: str
    started_at: datetime
    completed_at: Optional[datetime]
    total_steps: int
    completed_steps: int
    skipped_steps: int
    failed_steps: int
    completion_percentage: int
    is_overdue: bool
    actual_duration_minutes: Optional[int]
    step_executions: List[GuidanceStepExecutionResponse] = []
    work_order_id: Optional[int]
    inspection_id: Optional[int]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceNotificationResponse(BaseModel):
    """Notification response"""
    id: int
    title: str
    title_ar: Optional[str]
    message: str
    message_ar: Optional[str]
    event_type: str
    is_read: bool
    is_sent: bool
    read_at: Optional[datetime]
    delivery_method: str
    delivery_status: str
    action_url: Optional[str]
    created_at: datetime
    
    class Config:
        from_attributes = True


class GuidanceAuditLogResponse(BaseModel):
    """Audit log response"""
    id: int
    session_id: Optional[int]
    guidance_id: Optional[int]
    user_id: int
    user_name: str
    user_role: str
    event_type: str
    event_action: str
    change_summary: Optional[str]
    endpoint: Optional[str]
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# BATCH OPERATION SCHEMAS
# ============================================================================

class BatchCompleteStepsRequest(BaseModel):
    """Batch complete multiple steps"""
    session_id: int = Field(..., gt=0)
    step_ids: List[int] = Field(..., max_items=100)
    
    @validator('step_ids')
    def validate_step_ids(cls, v):
        if not v or len(v) == 0:
            raise ValueError("At least one step_id required")
        if len(v) > 100:
            raise ValueError("Maximum 100 steps allowed")
        return v


# ============================================================================
# SEARCH AND FILTER SCHEMAS
# ============================================================================

class GuidanceSearchRequest(BaseModel):
    """Search guidance"""
    query: str = Field(..., min_length=1, max_length=255)
    priority: Optional[str] = None
    instruction_type: Optional[str] = None
    skip: int = Field(0, ge=0)
    limit: int = Field(10, ge=1, le=100)


class PaginationResponse(BaseModel):
    """Generic pagination response"""
    total: int
    skip: int
    limit: int
    has_more: bool
    data: List[Any]


# ============================================================================
# STATISTICS SCHEMAS
# ============================================================================

class SessionStatisticsResponse(BaseModel):
    """Session statistics"""
    total_sessions: int
    completed_sessions: int
    active_sessions: int
    overdue_sessions: int
    average_completion_time_minutes: float
    average_completion_percentage: float
    total_steps_executed: int
    total_steps_failed: int
    total_steps_skipped: int


class UserGuidanceStatisticsResponse(BaseModel):
    """User guidance statistics"""
    user_id: int
    user_name: str
    assigned_sessions: int
    completed_sessions: int
    active_sessions: int
    overdue_sessions: int
    average_completion_percentage: float
    total_steps_completed: int
    total_steps_failed: int


# ============================================================================
# ERROR RESPONSE SCHEMAS
# ============================================================================

class ErrorResponse(BaseModel):
    """Error response with bilingual support"""
    detail: str
    detail_ar: str
    error_code: str
    status_code: int
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    
    class Config:
        schema_extra = {
            "example": {
                "detail": "Guidance not found",
                "detail_ar": "لم يتم العثور على التوجيه",
                "error_code": "GUIDANCE_NOT_FOUND",
                "status_code": 404
            }
        }


# ============================================================================
# END OF SCHEMAS
# ============================================================================