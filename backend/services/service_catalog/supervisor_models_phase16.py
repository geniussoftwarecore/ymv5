# ============================================================================
# PHASE 16: SUPERVISOR MANAGEMENT MODELS
# SQLAlchemy ORM Models for Supervisor Management System
# ============================================================================

from sqlalchemy import Column, Integer, String, Float, DateTime, Boolean, JSON, ForeignKey, Enum, Text, Numeric, Date, INET
from sqlalchemy.orm import relationship
from sqlalchemy.ext.declarative import declarative_base
from datetime import datetime
import enum

Base = declarative_base()

# ============================================================================
# ENUMS
# ============================================================================

class SupervisorStatus(str, enum.Enum):
    """Supervisor status types"""
    active = "active"
    inactive = "inactive"
    suspended = "suspended"
    on_leave = "on_leave"


class AssignmentType(str, enum.Enum):
    """Types of supervisor assignments"""
    team_lead = "team_lead"
    quality_checker = "quality_checker"
    work_order_approver = "work_order_approver"
    sales_supervisor = "sales_supervisor"


class TaskStatus(str, enum.Enum):
    """Supervisor task status"""
    pending = "pending"
    in_progress = "in_progress"
    approved = "approved"
    rejected = "rejected"
    completed = "completed"


class TaskType(str, enum.Enum):
    """Types of supervisor tasks"""
    approval = "approval"
    review = "review"
    quality_check = "quality_check"
    signature = "signature"
    delivery_approval = "delivery_approval"


class ApprovalType(str, enum.Enum):
    """Types of approvals"""
    work_order_completion = "work_order_completion"
    inspection_result = "inspection_result"
    quality_pass = "quality_pass"
    delivery_approval = "delivery_approval"
    payment_approval = "payment_approval"


class ApprovalStatus(str, enum.Enum):
    """Approval status"""
    pending = "pending"
    approved = "approved"
    rejected = "rejected"
    on_hold = "on_hold"


class ActivityType(str, enum.Enum):
    """Activity types for logging"""
    login = "login"
    logout = "logout"
    assign_task = "assign_task"
    approve = "approve"
    reject = "reject"
    sign = "sign"
    view_report = "view_report"
    update_profile = "update_profile"


# ============================================================================
# SUPERVISOR PROFILE MODEL
# ============================================================================

class SupervisorProfile(Base):
    """Supervisor profile model"""
    __tablename__ = "supervisor_profiles"
    
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, nullable=False, unique=True)
    
    # Profile Information
    phone = Column(String(20), nullable=False)
    profile_image_url = Column(String(500), nullable=True)
    digital_signature_base64 = Column(Text, nullable=True)  # Base64 encoded signature
    department = Column(String(100), nullable=True)
    
    # Status
    status = Column(Enum(SupervisorStatus), default=SupervisorStatus.active)
    is_verified = Column(Boolean, default=False)
    is_published = Column(Boolean, default=False)
    
    # Statistics
    total_tasks_assigned = Column(Integer, default=0)
    total_tasks_completed = Column(Integer, default=0)
    total_inspections_approved = Column(Integer, default=0)
    average_rating = Column(Numeric(3, 2), default=0.00)
    
    # Activity Tracking
    last_activity_at = Column(DateTime, nullable=True)
    last_login_at = Column(DateTime, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Display name in Arabic
    @property
    def display_name(self):
        return "👨‍💼 مشرف"


# ============================================================================
# SUPERVISOR ASSIGNMENTS MODEL
# ============================================================================

class SupervisorAssignment(Base):
    """Supervisor to engineer/team assignments"""
    __tablename__ = "supervisor_assignments"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    engineer_id = Column(Integer, nullable=False)
    
    # Assignment Details
    assignment_type = Column(Enum(AssignmentType), default=AssignmentType.team_lead)
    description = Column(Text, nullable=True)
    
    # Status
    is_active = Column(Boolean, default=True)
    
    # Dates
    assigned_at = Column(DateTime, default=datetime.utcnow)
    assigned_by = Column(Integer, nullable=True)
    ended_at = Column(DateTime, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


# ============================================================================
# SUPERVISOR TASK ASSIGNMENTS MODEL
# ============================================================================

class SupervisorTaskAssignment(Base):
    """Direct task assignment to supervisors"""
    __tablename__ = "supervisor_task_assignments"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    work_order_id = Column(Integer, nullable=False)
    inspection_id = Column(Integer, nullable=True)
    
    # Task Details
    task_type = Column(Enum(TaskType), default=TaskType.approval)
    status = Column(Enum(TaskStatus), default=TaskStatus.pending)
    
    # Notes
    notes = Column(Text, nullable=True)
    rejection_reason = Column(Text, nullable=True)
    
    # Completion
    completed_at = Column(DateTime, nullable=True)
    completed_by = Column(Integer, nullable=True)
    
    # Digital Signature
    signed_at = Column(DateTime, nullable=True)
    signature_base64 = Column(Text, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


# ============================================================================
# SUPERVISOR PERFORMANCE METRICS MODEL
# ============================================================================

class SupervisorPerformanceMetrics(Base):
    """Daily performance tracking"""
    __tablename__ = "supervisor_performance_metrics"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    
    # Date Information
    metric_date = Column(Date, nullable=False)
    
    # Task Metrics
    tasks_assigned = Column(Integer, default=0)
    tasks_completed = Column(Integer, default=0)
    tasks_approved = Column(Integer, default=0)
    tasks_rejected = Column(Integer, default=0)
    
    # Inspection Metrics
    inspections_reviewed = Column(Integer, default=0)
    inspections_approved = Column(Integer, default=0)
    inspections_rejected = Column(Integer, default=0)
    
    # Performance Scores
    approval_rate = Column(Numeric(5, 2), default=0.00)
    average_response_time_minutes = Column(Numeric(10, 2), default=0.00)
    performance_score = Column(Numeric(5, 2), default=0.00)
    
    # Team Stats
    team_members_count = Column(Integer, default=0)
    team_satisfaction_rating = Column(Numeric(3, 2), default=0.00)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


# ============================================================================
# SUPERVISOR AUDIT LOG MODEL
# ============================================================================

class SupervisorAuditLog(Base):
    """Audit trail for supervisor actions"""
    __tablename__ = "supervisor_audit_logs"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    
    # Action Details
    action_type = Column(String(50), nullable=False)
    resource_type = Column(String(50), nullable=False)
    resource_id = Column(Integer, nullable=True)
    
    # Old and New Values
    old_values = Column(JSON, nullable=True)
    new_values = Column(JSON, nullable=True)
    
    # Actor Information
    performed_by = Column(Integer, nullable=True)
    ip_address = Column(INET, nullable=True)
    user_agent = Column(Text, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)


# ============================================================================
# SUPERVISOR QUALIFICATIONS MODEL
# ============================================================================

class SupervisorQualification(Base):
    """Supervisor certifications and qualifications"""
    __tablename__ = "supervisor_qualifications"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    
    # Qualification Info
    name = Column(String(150), nullable=False)
    certificate_number = Column(String(100), nullable=True)
    issuing_body = Column(String(150), nullable=True)
    
    # Dates
    issued_date = Column(Date, nullable=False)
    expiry_date = Column(Date, nullable=True)
    
    # Certificate Upload
    certificate_url = Column(String(500), nullable=True)
    certificate_base64 = Column(Text, nullable=True)
    
    # Verification
    is_verified = Column(Boolean, default=False)
    verified_by = Column(Integer, nullable=True)
    verified_at = Column(DateTime, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


# ============================================================================
# SUPERVISOR APPROVALS MODEL
# ============================================================================

class SupervisorApproval(Base):
    """Supervisor approval tracking"""
    __tablename__ = "supervisor_approvals"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    
    # Approval Target
    work_order_id = Column(Integer, nullable=True)
    inspection_id = Column(Integer, nullable=True)
    
    # Approval Details
    approval_type = Column(Enum(ApprovalType), nullable=False)
    status = Column(Enum(ApprovalStatus), default=ApprovalStatus.pending)
    
    # Comments and Notes
    comments = Column(Text, nullable=True)
    rejection_reason = Column(Text, nullable=True)
    
    # Digital Signature
    signature_timestamp = Column(DateTime, nullable=True)
    signature_base64 = Column(Text, nullable=True)
    
    # Metadata
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    approved_at = Column(DateTime, nullable=True)


# ============================================================================
# SUPERVISOR ACTIVITY LOG MODEL
# ============================================================================

class SupervisorActivityLog(Base):
    """Real-time activity tracking"""
    __tablename__ = "supervisor_activity_logs"
    
    id = Column(Integer, primary_key=True)
    supervisor_id = Column(Integer, ForeignKey('supervisor_profiles.id', ondelete='CASCADE'), nullable=False)
    
    # Activity
    activity_type = Column(Enum(ActivityType), nullable=False)
    activity_description = Column(Text, nullable=True)
    
    # Context
    related_user_id = Column(Integer, nullable=True)
    related_work_order_id = Column(Integer, nullable=True)
    related_inspection_id = Column(Integer, nullable=True)
    
    # Metadata
    ip_address = Column(INET, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)