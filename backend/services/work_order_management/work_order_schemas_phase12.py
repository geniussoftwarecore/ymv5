# ============================================================================
# PHASE 12: Work Order Schemas - Pydantic Models
# المرحلة 12: نماذج البيانات للتحقق
# ============================================================================

from pydantic import BaseModel, Field, EmailStr, validator
from typing import List, Optional, Dict, Any
from datetime import datetime
from enum import Enum

# ============================================================================
# ENUMS
# ============================================================================

class SubtaskStatusEnum(str, Enum):
    PENDING = "Pending"
    IN_PROGRESS = "In_Progress"
    POSTPONED = "Postponed"
    COMPLETED = "Completed"
    CANCELLED = "Cancelled"

class SubtaskPriorityEnum(str, Enum):
    LOW = "Low"
    MEDIUM = "Medium"
    HIGH = "High"
    CRITICAL = "Critical"

class SignatureTypeEnum(str, Enum):
    COMPLETION = "Completion"
    APPROVAL = "Approval"
    CUSTOMER_RECEIPT = "Customer_Receipt"

class VerificationMethodEnum(str, Enum):
    OTP = "OTP"
    BIOMETRIC = "BiometricAuth"
    MANUAL = "Manual"
    PASSWORD = "Password"

# ============================================================================
# SUBTASK SCHEMAS
# ============================================================================

class SubtaskCreateRequest(BaseModel):
    """Request to create a new subtask"""
    title: str = Field(..., min_length=3, max_length=255, description="Task title")
    description: Optional[str] = Field(None, max_length=1000, description="Task description")
    assigned_to: int = Field(..., description="User ID of assigned engineer")
    due_date: datetime = Field(..., description="Due date for completion")
    priority: SubtaskPriorityEnum = Field(SubtaskPriorityEnum.MEDIUM, description="Task priority")
    estimated_duration: Optional[int] = Field(None, ge=1, description="Estimated duration in minutes")
    notes: Optional[str] = Field(None, max_length=500, description="Additional notes")

class SubtaskUpdateRequest(BaseModel):
    """Request to update a subtask"""
    title: Optional[str] = Field(None, min_length=3, max_length=255)
    description: Optional[str] = Field(None, max_length=1000)
    priority: Optional[SubtaskPriorityEnum] = None
    due_date: Optional[datetime] = None
    estimated_duration: Optional[int] = Field(None, ge=1)
    notes: Optional[str] = Field(None, max_length=500)

class SubtaskStatusUpdateRequest(BaseModel):
    """Request to update subtask status"""
    new_status: SubtaskStatusEnum = Field(..., description="New status")
    reason: Optional[str] = Field(None, description="Reason for status change")
    actual_duration: Optional[int] = Field(None, ge=1, description="Actual duration if completed")
    findings: Optional[Dict[str, Any]] = Field(None, description="Task findings")
    postponement_reason: Optional[str] = Field(None, description="Why task is postponed")
    postponed_until: Optional[datetime] = Field(None, description="When to resume")

class SubtaskResponse(BaseModel):
    """Response model for a subtask"""
    id: int
    uuid: str
    task_number: str
    work_order_id: int
    title: str
    description: Optional[str]
    assigned_to: int
    priority: str
    status: str
    due_date: datetime
    completed_at: Optional[datetime]
    estimated_duration: Optional[int]
    actual_duration: Optional[int]
    findings: Dict[str, Any]
    notes: Optional[str]
    postponement_reason: Optional[str]
    postponed_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class SubtaskDetailResponse(SubtaskResponse):
    """Detailed response including history"""
    history: List[Dict[str, Any]]
    assigned_engineer_name: Optional[str]
    assigned_engineer_email: Optional[str]

# ============================================================================
# SIGNATURE SCHEMAS
# ============================================================================

class SignatureCreateRequest(BaseModel):
    """Request to create a signature"""
    signer_role: str = Field(..., description="Role of the signer")
    signature_type: SignatureTypeEnum = Field(..., description="Type of signature")
    signature_image_url: Optional[str] = Field(None, description="URL to signature image")
    signature_data: Optional[Dict[str, Any]] = Field(None, description="Raw signature stroke data")
    device_info: Optional[Dict[str, Any]] = Field(None, description="Device metadata")
    location_data: Optional[Dict[str, Any]] = Field(None, description="GPS coordinates")
    notes: Optional[str] = Field(None, max_length=500)

class SignatureVerifyRequest(BaseModel):
    """Request to verify a signature"""
    verification_method: VerificationMethodEnum = Field(..., description="Verification method")
    verification_code: Optional[str] = Field(None, description="OTP or verification code")
    biometric_data: Optional[Dict[str, Any]] = Field(None, description="Biometric data")
    password: Optional[str] = Field(None, description="User password for verification")
    notes: Optional[str] = Field(None, max_length=500)

class SignatureResponse(BaseModel):
    """Response model for a signature"""
    id: int
    uuid: str
    work_order_id: int
    signer_name: str
    signer_role: str
    signature_type: str
    signature_image_url: Optional[str]
    is_verified: bool
    verification_method: Optional[str]
    verified_at: Optional[datetime]
    signature_timestamp: datetime
    notes: Optional[str]

    class Config:
        from_attributes = True

class SignatureDetailResponse(SignatureResponse):
    """Detailed signature response"""
    device_info: Optional[Dict[str, Any]]
    location_data: Optional[Dict[str, Any]]
    verified_by_name: Optional[str]

# ============================================================================
# WORK ORDER STATUS SCHEMAS
# ============================================================================

class WorkOrderStateChangeRequest(BaseModel):
    """Request to change work order state"""
    new_state: str = Field(..., description="New state")
    reason: Optional[str] = Field(None, description="Reason for change")
    updated_fields: Optional[Dict[str, Any]] = Field(None, description="Fields being updated")

class WorkOrderStateHistoryResponse(BaseModel):
    """Response model for work order state history"""
    id: int
    uuid: str
    work_order_id: int
    previous_state: Optional[str]
    new_state: str
    changed_by: int
    changed_at: datetime
    reason: Optional[str]
    updated_fields: Optional[Dict[str, Any]]

    class Config:
        from_attributes = True

# ============================================================================
# WORK ORDER INSPECTION LINK SCHEMAS
# ============================================================================

class WorkOrderInspectionLinkRequest(BaseModel):
    """Request to link an inspection"""
    inspection_id: int = Field(..., description="Inspection ID to link")
    notes: Optional[str] = Field(None, max_length=500)

class WorkOrderInspectionResponse(BaseModel):
    """Response model for work order inspection link"""
    id: int
    uuid: str
    work_order_id: int
    inspection_id: int
    created_at: datetime
    notes: Optional[str]

    class Config:
        from_attributes = True

# ============================================================================
# WORK ORDER COMPLETION SCHEMAS
# ============================================================================

class WorkOrderCompletionStatusResponse(BaseModel):
    """Response for work order completion status"""
    work_order_id: int
    total_subtasks: int
    completed_subtasks: int
    postponed_subtasks: int
    completion_percentage: float
    remaining_subtasks: int
    can_close: bool
    required_signatures_present: bool
    supervisor_signature: Optional[SignatureResponse]
    customer_signature: Optional[SignatureResponse]

class EngineerWorkloadResponse(BaseModel):
    """Response for engineer workload"""
    engineer_id: int
    pending_tasks: int
    in_progress_tasks: int
    overdue_tasks: int
    total_active_tasks: int
    average_task_duration: Optional[float]
    efficiency_percentage: Optional[float]

# ============================================================================
# BATCH OPERATIONS SCHEMAS
# ============================================================================

class BulkSubtaskUpdateRequest(BaseModel):
    """Request to update multiple subtasks"""
    subtask_ids: List[int] = Field(..., min_items=1, max_items=50)
    new_status: Optional[SubtaskStatusEnum] = None
    new_priority: Optional[SubtaskPriorityEnum] = None
    new_assigned_to: Optional[int] = None
    reason: Optional[str] = None

class BulkSubtaskResponse(BaseModel):
    """Response for bulk operations"""
    success_count: int
    failed_count: int
    total_count: int
    failed_subtask_ids: List[int]
    errors: List[Dict[str, Any]]

# ============================================================================
# FILTER SCHEMAS
# ============================================================================

class SubtaskFilterRequest(BaseModel):
    """Filter request for subtasks"""
    work_order_id: Optional[int] = None
    assigned_to: Optional[int] = None
    status: Optional[List[SubtaskStatusEnum]] = None
    priority: Optional[List[SubtaskPriorityEnum]] = None
    due_date_from: Optional[datetime] = None
    due_date_to: Optional[datetime] = None
    search_text: Optional[str] = Field(None, max_length=100)
    page: int = Field(1, ge=1)
    page_size: int = Field(20, ge=1, le=100)

class SignatureFilterRequest(BaseModel):
    """Filter request for signatures"""
    work_order_id: Optional[int] = None
    signature_type: Optional[SignatureTypeEnum] = None
    is_verified: Optional[bool] = None
    signer_role: Optional[str] = None
    page: int = Field(1, ge=1)
    page_size: int = Field(20, ge=1, le=100)

# ============================================================================
# WEBSOCKET SCHEMAS
# ============================================================================

class WebSocketMessage(BaseModel):
    """WebSocket message format"""
    type: str = Field(..., description="Message type: subtask_update, signature_update, etc.")
    action: str = Field(..., description="Action: created, updated, deleted, status_changed")
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    data: Dict[str, Any] = Field(..., description="Message data")
    source_user_id: Optional[int] = None
    work_order_id: Optional[int] = None

class SubtaskUpdateNotification(BaseModel):
    """Notification for subtask updates"""
    subtask_id: int
    task_number: str
    old_status: Optional[str]
    new_status: str
    assigned_to: int
    assigned_to_name: str
    work_order_id: int
    reason: Optional[str]
    timestamp: datetime = Field(default_factory=datetime.utcnow)

class SignatureNotification(BaseModel):
    """Notification for signature events"""
    signature_id: int
    work_order_id: int
    signer_name: str
    signer_role: str
    signature_type: str
    is_verified: bool
    timestamp: datetime = Field(default_factory=datetime.utcnow)

# ============================================================================
# REPORT SCHEMAS
# ============================================================================

class SubtaskReportResponse(BaseModel):
    """Report for subtask metrics"""
    work_order_id: int
    order_number: str
    total_subtasks: int
    completed_count: int
    in_progress_count: int
    postponed_count: int
    completion_percentage: float
    average_duration: Optional[float]
    total_estimated_hours: Optional[float]
    total_actual_hours: Optional[float]

class EngineerPerformanceResponse(BaseModel):
    """Performance metrics for engineers"""
    engineer_id: int
    engineer_name: str
    total_assigned_tasks: int
    completed_tasks: int
    completion_rate: float
    overdue_tasks: int
    average_duration_variance: Optional[float]
    quality_rating: Optional[float]