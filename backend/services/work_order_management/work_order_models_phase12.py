# ============================================================================
# PHASE 12: Work Order Models - SQLAlchemy ORM
# المرحلة 12: نماذج أوامر العمل
# ============================================================================

from sqlalchemy import (
    Column, Integer, String, Text, DateTime, DECIMAL, Boolean, 
    ForeignKey, JSONB, Enum as SQLEnum, UUID, Numeric, create_engine
)
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
from enum import Enum
import uuid

Base = declarative_base()

# ============================================================================
# ENUMS
# ============================================================================

class SubtaskStatus(str, Enum):
    PENDING = "Pending"
    IN_PROGRESS = "In_Progress"
    POSTPONED = "Postponed"
    COMPLETED = "Completed"
    CANCELLED = "Cancelled"

class SubtaskPriority(str, Enum):
    LOW = "Low"
    MEDIUM = "Medium"
    HIGH = "High"
    CRITICAL = "Critical"

class SignatureType(str, Enum):
    COMPLETION = "Completion"  # Supervisor/Manager
    APPROVAL = "Approval"      # QA/Manager
    CUSTOMER_RECEIPT = "Customer_Receipt"  # Customer

class VerificationMethod(str, Enum):
    OTP = "OTP"
    BIOMETRIC = "BiometricAuth"
    MANUAL = "Manual"
    PASSWORD = "Password"

# ============================================================================
# SUBTASKS MODEL
# ============================================================================

class Subtask(Base):
    __tablename__ = "subtasks"
    __table_args__ = {"schema": "work_orders_phase12"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), default=uuid.uuid4, unique=True, nullable=False)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    
    # Task details
    task_number = Column(String(50), unique=True, nullable=False)  # WO-12345-001
    title = Column(String(255), nullable=False)
    description = Column(Text)
    
    # Assignment
    assigned_to = Column(Integer, nullable=False)  # user_id
    priority = Column(String(20), default="Medium")
    
    # Status tracking
    status = Column(String(50), default="Pending")
    start_date = Column(DateTime(timezone=True))
    due_date = Column(DateTime(timezone=True), nullable=False)
    completed_at = Column(DateTime(timezone=True))
    
    # Duration
    estimated_duration = Column(Integer)  # in minutes
    actual_duration = Column(Integer)
    
    # Details
    findings = Column(JSONB, default={})
    notes = Column(Text)
    postponement_reason = Column(Text)
    postponed_until = Column(DateTime(timezone=True))
    
    # Dependencies
    depends_on_subtask_id = Column(Integer, ForeignKey("work_orders_phase12.subtasks.id"))
    
    # Audit
    created_by = Column(Integer, nullable=False)
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at = Column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    status_history = relationship("SubtaskStatusHistory", back_populates="subtask")

# ============================================================================
# SUBTASK STATUS HISTORY MODEL
# ============================================================================

class SubtaskStatusHistory(Base):
    __tablename__ = "subtask_status_history"
    __table_args__ = {"schema": "work_orders_phase12"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), default=uuid.uuid4, unique=True, nullable=False)
    subtask_id = Column(Integer, ForeignKey("work_orders_phase12.subtasks.id"), nullable=False)
    
    # Status change
    previous_status = Column(String(50))
    new_status = Column(String(50), nullable=False)
    
    # Change details
    changed_by = Column(Integer, nullable=False)
    changed_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    reason = Column(Text)
    
    # Additional context
    postponement_details = Column(JSONB)
    
    # Relationships
    subtask = relationship("Subtask", back_populates="status_history")

# ============================================================================
# DIGITAL SIGNATURES MODEL
# ============================================================================

class Signature(Base):
    __tablename__ = "signatures"
    __table_args__ = {"schema": "work_orders_phase12"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), default=uuid.uuid4, unique=True, nullable=False)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    
    # Signer information
    signed_by = Column(Integer, nullable=False)  # user_id
    signer_name = Column(String(255), nullable=False)
    signer_role = Column(String(100), nullable=False)  # Supervisor, Engineer, Customer
    
    # Signature type
    signature_type = Column(String(50), nullable=False)  # Completion, Approval, Customer_Receipt
    
    # Signature data
    signature_image_url = Column(String(500))  # URL to stored image
    signature_data = Column(JSONB)  # Raw stroke data
    signature_timestamp = Column(DateTime(timezone=True), nullable=False)
    
    # Verification
    is_verified = Column(Boolean, default=False)
    verification_method = Column(String(100))  # OTP, BiometricAuth, Manual
    verified_at = Column(DateTime(timezone=True))
    verified_by = Column(Integer)  # user_id
    
    # Additional info
    device_info = Column(JSONB)  # Device metadata
    location_data = Column(JSONB)  # GPS coordinates
    notes = Column(Text)
    
    # Audit
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)

# ============================================================================
# WORK ORDER STATE HISTORY MODEL
# ============================================================================

class WorkOrderStateHistory(Base):
    __tablename__ = "work_order_state_history"
    __table_args__ = {"schema": "work_orders_phase12"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), default=uuid.uuid4, unique=True, nullable=False)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    
    # State transition
    previous_state = Column(String(50))
    new_state = Column(String(50), nullable=False)
    
    # Change details
    changed_by = Column(Integer, nullable=False)
    changed_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    reason = Column(Text)
    
    # Additional fields updated
    updated_fields = Column(JSONB)

# ============================================================================
# WORK ORDER INSPECTION LINK MODEL
# ============================================================================

class WorkOrderInspection(Base):
    __tablename__ = "work_order_inspections"
    __table_args__ = {"schema": "work_orders_phase12"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), default=uuid.uuid4, unique=True, nullable=False)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    inspection_id = Column(Integer, nullable=False)  # from public.inspections_v2
    
    # Relationship
    created_at = Column(DateTime(timezone=True), default=datetime.utcnow)
    notes = Column(Text)

# ============================================================================
# DTO CLASSES FOR RESPONSES
# ============================================================================

class SubtaskDTO:
    """Data Transfer Object for Subtask"""
    def __init__(self, subtask: Subtask):
        self.id = subtask.id
        self.uuid = str(subtask.uuid)
        self.task_number = subtask.task_number
        self.title = subtask.title
        self.description = subtask.description
        self.assigned_to = subtask.assigned_to
        self.priority = subtask.priority
        self.status = subtask.status
        self.due_date = subtask.due_date.isoformat() if subtask.due_date else None
        self.completed_at = subtask.completed_at.isoformat() if subtask.completed_at else None
        self.estimated_duration = subtask.estimated_duration
        self.actual_duration = subtask.actual_duration
        self.findings = subtask.findings or {}
        self.notes = subtask.notes
        self.postponement_reason = subtask.postponement_reason
        self.postponed_until = subtask.postponed_until.isoformat() if subtask.postponed_until else None

class SignatureDTO:
    """Data Transfer Object for Signature"""
    def __init__(self, sig: Signature):
        self.id = sig.id
        self.uuid = str(sig.uuid)
        self.work_order_id = sig.work_order_id
        self.signed_by = sig.signed_by
        self.signer_name = sig.signer_name
        self.signer_role = sig.signer_role
        self.signature_type = sig.signature_type
        self.signature_image_url = sig.signature_image_url
        self.is_verified = sig.is_verified
        self.verification_method = sig.verification_method
        self.verified_at = sig.verified_at.isoformat() if sig.verified_at else None
        self.signature_timestamp = sig.signature_timestamp.isoformat()