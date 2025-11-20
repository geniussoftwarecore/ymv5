# ============================================================================
# PHASE 18: Digital Guidance - SQLAlchemy ORM Models
# Complete guidance system models with audit trail and digital signatures
# ============================================================================

from sqlalchemy import (
    Column, Integer, String, Text, DateTime, Boolean, Numeric,
    ForeignKey, ARRAY, JSONB, LargeBinary, Enum as SQLEnum,
    UniqueConstraint, CheckConstraint, TIMESTAMP, BIGINT, Interval, INET
)
from sqlalchemy.orm import relationship
from datetime import datetime
from enum import Enum

# Assuming BaseModel is defined in the main models file
# from app.db.models import Base, User

# ============================================================================
# ENUMS
# ============================================================================

class GuidanceMediaType(str, Enum):
    TEXT = "text"
    IMAGE = "image"
    VIDEO_YOUTUBE = "video_youtube"
    VIDEO_LOCAL = "video_local"
    PDF = "pdf"
    LINK = "link"


class GuidanceInstructionType(str, Enum):
    MANUAL = "manual"
    AI_GENERATED = "ai_generated"
    TEMPLATE = "template"
    SYSTEM = "system"


class GuidanceStepStatus(str, Enum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SKIPPED = "skipped"
    FAILED = "failed"
    BLOCKED = "blocked"


class GuidanceSessionStatus(str, Enum):
    ACTIVE = "active"
    PAUSED = "paused"
    COMPLETED = "completed"
    ABANDONED = "abandoned"
    ARCHIVED = "archived"


class GuidancePriority(str, Enum):
    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"
    CRITICAL = "critical"


class GuidanceNotificationEvent(str, Enum):
    SESSION_STARTED = "session_started"
    STEP_ASSIGNED = "step_assigned"
    STEP_OVERDUE = "step_overdue"
    CRITICAL_STEP_SKIPPED = "critical_step_skipped"
    STEP_COMPLETED = "step_completed"
    SESSION_COMPLETED = "session_completed"
    AI_RECOMMENDATION = "ai_recommendation"
    MANUAL_ALERT = "manual_alert"


# ============================================================================
# GUIDANCE INSTRUCTION MODEL
# ============================================================================

class GuidanceInstruction:
    """
    Main guidance instruction model
    Represents complete guidance for a task (work order, inspection, etc.)
    """
    __tablename__ = "guidance_instructions"

    id = Column(Integer, primary_key=True, index=True)
    
    # Relationships to other phases
    work_order_id = Column(Integer, ForeignKey("work_orders.id", ondelete="CASCADE"), nullable=True)
    inspection_id = Column(Integer, ForeignKey("inspections.id", ondelete="CASCADE"), nullable=True)
    created_by_id = Column(Integer, ForeignKey("users.id", ondelete="RESTRICT"), nullable=False, index=True)
    
    # Basic information
    title = Column(String(255), nullable=False)
    description = Column(Text)
    instruction_type = Column(SQLEnum(GuidanceInstructionType), default=GuidanceInstructionType.MANUAL)
    priority = Column(SQLEnum(GuidancePriority), default=GuidancePriority.NORMAL, index=True)
    
    # AI Integration (Phase 7)
    ai_model = Column(String(50))
    ai_prompt_hash = Column(String(64))
    ai_confidence = Column(Numeric(3, 2))
    is_ai_editable = Column(Boolean, default=True)
    last_ai_generated_at = Column(DateTime)
    
    # Status and visibility
    is_active = Column(Boolean, default=True, index=True)
    is_required = Column(Boolean, default=False)
    target_roles = Column(ARRAY(String))
    
    # Tracking
    duration_minutes = Column(Integer)
    estimated_steps = Column(Integer, default=0)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    archived_at = Column(DateTime)
    
    # Relationships
    steps = relationship("GuidanceStep", cascade="all, delete-orphan", back_populates="guidance")
    media = relationship("GuidanceMedia", cascade="all, delete-orphan", back_populates="guidance")
    sessions = relationship("GuidanceSession", cascade="all, delete-orphan", back_populates="guidance")
    ai_recommendations = relationship("GuidanceAIRecommendation", cascade="all, delete-orphan")
    notifications = relationship("GuidanceNotification", cascade="all, delete-orphan")


# ============================================================================
# GUIDANCE STEP MODEL
# ============================================================================

class GuidanceStep:
    """Individual step within a guidance"""
    __tablename__ = "guidance_steps"
    
    id = Column(Integer, primary_key=True, index=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Step definition
    step_number = Column(Integer, nullable=False)
    title = Column(String(255), nullable=False)
    description = Column(Text)
    
    # Execution requirements
    is_critical = Column(Boolean, default=False, index=True)
    is_optional = Column(Boolean, default=False)
    requires_evidence = Column(Boolean, default=False)
    requires_comment = Column(Boolean, default=False)
    
    # Timing
    duration_minutes = Column(Integer)
    max_duration_minutes = Column(Integer)
    
    # Constraints
    depends_on_step_id = Column(Integer, ForeignKey("guidance_steps.id", ondelete="SET NULL"))
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    guidance = relationship("GuidanceInstruction", back_populates="steps")
    executions = relationship("GuidanceStepExecution", cascade="all, delete-orphan")
    media = relationship("GuidanceMedia", cascade="all, delete-orphan")


# ============================================================================
# GUIDANCE MEDIA MODEL
# ============================================================================

class GuidanceMedia:
    """Media files (images, videos, PDFs) attached to guidance"""
    __tablename__ = "guidance_media"
    
    id = Column(Integer, primary_key=True, index=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=True, index=True)
    step_id = Column(Integer, ForeignKey("guidance_steps.id", ondelete="CASCADE"), nullable=True, index=True)
    
    media_type = Column(SQLEnum(GuidanceMediaType), nullable=False, index=True)
    
    # Content storage
    title = Column(String(255))
    description = Column(Text)
    media_url = Column(String(2048))
    youtube_video_id = Column(String(20))
    local_file_path = Column(String(500))
    file_size_bytes = Column(BIGINT)
    mime_type = Column(String(100))
    
    # Display preferences
    display_order = Column(Integer, default=0)
    thumbnail_url = Column(String(2048))
    duration_seconds = Column(Integer)
    
    # Tracking
    uploaded_by_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"))
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    guidance = relationship("GuidanceInstruction", back_populates="media")


# ============================================================================
# GUIDANCE SESSION MODEL
# ============================================================================

class GuidanceSession:
    """User's execution session for a guidance"""
    __tablename__ = "guidance_sessions"
    
    id = Column(Integer, primary_key=True, index=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=False, index=True)
    assigned_to_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    assigned_by_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    
    # Session tracking
    session_status = Column(SQLEnum(GuidanceSessionStatus), default=GuidanceSessionStatus.ACTIVE, index=True)
    started_at = Column(DateTime, default=datetime.utcnow)
    completed_at = Column(DateTime)
    paused_at = Column(DateTime)
    
    # Progress tracking
    total_steps = Column(Integer, default=0)
    completed_steps = Column(Integer, default=0)
    skipped_steps = Column(Integer, default=0)
    failed_steps = Column(Integer, default=0)
    
    # Performance metrics
    actual_duration_minutes = Column(Integer)
    estimated_completion_at = Column(DateTime)
    
    # Session flags
    is_overdue = Column(Boolean, default=False, index=True)
    completion_percentage = Column(Integer, default=0)
    
    # Relationship to other phases
    work_order_id = Column(Integer, ForeignKey("work_orders.id", ondelete="CASCADE"), nullable=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections.id", ondelete="CASCADE"), nullable=True, index=True)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    guidance = relationship("GuidanceInstruction", back_populates="sessions")
    step_executions = relationship("GuidanceStepExecution", cascade="all, delete-orphan")
    digital_signatures = relationship("GuidanceDigitalSignature", cascade="all, delete-orphan")


# ============================================================================
# GUIDANCE STEP EXECUTION MODEL
# ============================================================================

class GuidanceStepExecution:
    """Tracking each step execution by user"""
    __tablename__ = "guidance_step_executions"
    
    id = Column(Integer, primary_key=True, index=True)
    session_id = Column(Integer, ForeignKey("guidance_sessions.id", ondelete="CASCADE"), nullable=False, index=True)
    step_id = Column(Integer, ForeignKey("guidance_steps.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Execution status
    execution_status = Column(SQLEnum(GuidanceStepStatus), default=GuidanceStepStatus.PENDING, index=True)
    
    # Timing
    started_at = Column(DateTime)
    completed_at = Column(DateTime)
    actual_duration_minutes = Column(Integer)
    
    # User execution details
    executed_by_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True, index=True)
    execution_attempt_count = Column(Integer, default=0)
    
    # Evidence and documentation
    user_comment = Column(Text)
    user_feedback = Column(Text)
    evidence_photo_url = Column(String(2048))
    evidence_video_url = Column(String(2048))
    
    # Validation
    validated_by_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    validation_notes = Column(Text)
    validation_timestamp = Column(DateTime)
    
    # Overdue tracking
    is_overdue = Column(Boolean, default=False, index=True)
    overdue_since = Column(DateTime)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    session = relationship("GuidanceSession", back_populates="step_executions")
    digital_signatures = relationship("GuidanceDigitalSignature")
    audit_logs = relationship("GuidanceAuditLog")


# ============================================================================
# DIGITAL SIGNATURE MODEL
# ============================================================================

class GuidanceDigitalSignature:
    """Digital signature for audit compliance"""
    __tablename__ = "guidance_digital_signatures"
    
    id = Column(Integer, primary_key=True, index=True)
    session_id = Column(Integer, ForeignKey("guidance_sessions.id", ondelete="CASCADE"), nullable=False, index=True)
    step_execution_id = Column(Integer, ForeignKey("guidance_step_executions.id", ondelete="CASCADE"), nullable=True)
    
    # Signer information
    signer_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    signer_name = Column(String(255), nullable=False)
    signer_role = Column(String(100))
    signer_email = Column(String(255))
    
    # Signature details
    signature_type = Column(String(50))
    signature_data = Column(LargeBinary)
    signature_timestamp = Column(DateTime, default=datetime.utcnow)
    
    # Verification
    signature_hash = Column(String(256), nullable=False)
    is_verified = Column(Boolean, default=True, index=True)
    verification_timestamp = Column(DateTime)
    
    # What was signed
    signed_content_hash = Column(String(256), nullable=False)
    
    # IP and device tracking
    ip_address = Column(INET)
    user_agent = Column(Text)
    
    created_at = Column(DateTime, default=datetime.utcnow)


# ============================================================================
# AUDIT LOG MODEL
# ============================================================================

class GuidanceAuditLog:
    """Complete audit trail for all guidance operations"""
    __tablename__ = "guidance_audit_logs"
    
    id = Column(BIGINT, primary_key=True, index=True)
    session_id = Column(Integer, ForeignKey("guidance_sessions.id", ondelete="CASCADE"), nullable=True, index=True)
    step_execution_id = Column(Integer, ForeignKey("guidance_step_executions.id", ondelete="CASCADE"), nullable=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=True)
    
    # User action
    user_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=False, index=True)
    user_name = Column(String(255))
    user_role = Column(String(100))
    
    # Event details
    event_type = Column(String(100), nullable=False, index=True)
    event_action = Column(String(50))
    
    # Changes tracking
    old_value = Column(JSONB)
    new_value = Column(JSONB)
    change_summary = Column(Text)
    
    # Context
    ip_address = Column(INET)
    user_agent = Column(Text)
    endpoint = Column(String(255))
    
    # Immutable record
    event_hash = Column(String(256))
    created_at = Column(DateTime, default=datetime.utcnow, index=True)


# ============================================================================
# NOTIFICATION MODEL
# ============================================================================

class GuidanceNotification:
    """Supervisor alerts and notifications"""
    __tablename__ = "guidance_notifications"
    
    id = Column(Integer, primary_key=True, index=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=True)
    session_id = Column(Integer, ForeignKey("guidance_sessions.id", ondelete="CASCADE"), nullable=True, index=True)
    step_execution_id = Column(Integer, ForeignKey("guidance_step_executions.id", ondelete="CASCADE"), nullable=True)
    
    # Recipient
    recipient_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    notifier_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    
    # Notification content
    event_type = Column(SQLEnum(GuidanceNotificationEvent), nullable=False)
    title = Column(String(255), nullable=False)
    message = Column(Text, nullable=False)
    
    # Bilingual support
    title_ar = Column(String(255))
    message_ar = Column(Text)
    
    # Status
    is_read = Column(Boolean, default=False, index=True)
    is_sent = Column(Boolean, default=True)
    read_at = Column(DateTime)
    
    # Delivery tracking
    delivery_method = Column(String(50))
    delivery_status = Column(String(50))
    delivery_timestamp = Column(DateTime)
    
    # Action link
    action_url = Column(String(500))
    
    created_at = Column(DateTime, default=datetime.utcnow)
    expires_at = Column(DateTime)


# ============================================================================
# AI RECOMMENDATIONS CACHE MODEL
# ============================================================================

class GuidanceAIRecommendation:
    """Cache of AI-generated recommendations (Phase 7 integration)"""
    __tablename__ = "guidance_ai_recommendations"
    
    id = Column(Integer, primary_key=True, index=True)
    guidance_id = Column(Integer, ForeignKey("guidance_instructions.id", ondelete="CASCADE"), nullable=False, index=True)
    work_order_id = Column(Integer, ForeignKey("work_orders.id", ondelete="CASCADE"), nullable=True)
    
    # AI response
    ai_model = Column(String(50), nullable=False)
    ai_response = Column(JSONB, nullable=False)
    
    # Recommendations array
    recommendation_1 = Column(Text)
    recommendation_2 = Column(Text)
    recommendation_3 = Column(Text)
    recommendation_4 = Column(Text)
    recommendation_5 = Column(Text)
    
    # Metadata
    prompt_used = Column(Text)
    generation_timestamp = Column(DateTime, default=datetime.utcnow)
    is_active = Column(Boolean, default=True, index=True)
    user_acceptance_status = Column(String(50))
    accepted_at = Column(DateTime)
    accepted_by_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"))
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


# ============================================================================
# END OF MODELS
# ============================================================================