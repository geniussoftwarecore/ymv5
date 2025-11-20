# ============================================================================
# PHASE 16: SUPERVISOR MANAGEMENT PYDANTIC SCHEMAS
# Request/Response validation for API endpoints
# ============================================================================

from pydantic import BaseModel, EmailStr, Field, validator
from datetime import datetime, date
from typing import Optional, List, Dict, Any
from enum import Enum

# ============================================================================
# ENUMS
# ============================================================================

class SupervisorStatusEnum(str, Enum):
    """Supervisor status"""
    active = "active"
    inactive = "inactive"
    suspended = "suspended"
    on_leave = "on_leave"


class AssignmentTypeEnum(str, Enum):
    """Assignment type"""
    team_lead = "team_lead"
    quality_checker = "quality_checker"
    work_order_approver = "work_order_approver"
    sales_supervisor = "sales_supervisor"


class TaskStatusEnum(str, Enum):
    """Task status"""
    pending = "pending"
    in_progress = "in_progress"
    approved = "approved"
    rejected = "rejected"
    completed = "completed"


class TaskTypeEnum(str, Enum):
    """Task type"""
    approval = "approval"
    review = "review"
    quality_check = "quality_check"
    signature = "signature"
    delivery_approval = "delivery_approval"


class ApprovalTypeEnum(str, Enum):
    """Approval type"""
    work_order_completion = "work_order_completion"
    inspection_result = "inspection_result"
    quality_pass = "quality_pass"
    delivery_approval = "delivery_approval"
    payment_approval = "payment_approval"


class ApprovalStatusEnum(str, Enum):
    """Approval status"""
    pending = "pending"
    approved = "approved"
    rejected = "rejected"
    on_hold = "on_hold"


# ============================================================================
# ERROR SCHEMAS
# ============================================================================

class ErrorSchema(BaseModel):
    """Error response"""
    error: str = Field(..., description="Error message in English")
    error_ar: str = Field(..., description="Error message in Arabic")
    status_code: int = Field(..., description="HTTP status code")
    timestamp: datetime = Field(default_factory=datetime.utcnow)


# ============================================================================
# SUPERVISOR PROFILE SCHEMAS
# ============================================================================

class SupervisorProfileBase(BaseModel):
    """Base supervisor profile"""
    phone: str = Field(..., min_length=10, max_length=20, description="Phone number")
    department: Optional[str] = Field(None, max_length=100, description="Department name")
    is_verified: Optional[bool] = False


class SupervisorProfileCreate(SupervisorProfileBase):
    """Create supervisor profile"""
    user_id: int = Field(..., description="User ID")
    digital_signature_base64: Optional[str] = Field(None, description="Base64 encoded signature")
    profile_image_url: Optional[str] = Field(None, description="Profile image URL")


class SupervisorProfileUpdate(BaseModel):
    """Update supervisor profile"""
    phone: Optional[str] = Field(None, min_length=10, max_length=20)
    department: Optional[str] = Field(None, max_length=100)
    digital_signature_base64: Optional[str] = None
    profile_image_url: Optional[str] = None
    status: Optional[SupervisorStatusEnum] = None


class SupervisorProfileResponse(SupervisorProfileBase):
    """Supervisor profile response"""
    id: int
    user_id: int
    status: SupervisorStatusEnum
    is_published: bool
    total_tasks_assigned: int
    total_tasks_completed: int
    total_inspections_approved: int
    average_rating: float
    last_activity_at: Optional[datetime]
    last_login_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR ASSIGNMENTS SCHEMAS
# ============================================================================

class SupervisorAssignmentCreate(BaseModel):
    """Create supervisor assignment"""
    supervisor_id: int = Field(..., description="Supervisor ID")
    engineer_id: int = Field(..., description="Engineer ID")
    assignment_type: AssignmentTypeEnum = Field(..., description="Assignment type")
    description: Optional[str] = Field(None, description="Assignment description")


class SupervisorAssignmentUpdate(BaseModel):
    """Update supervisor assignment"""
    assignment_type: Optional[AssignmentTypeEnum] = None
    description: Optional[str] = None


class SupervisorAssignmentResponse(BaseModel):
    """Supervisor assignment response"""
    id: int
    supervisor_id: int
    engineer_id: int
    assignment_type: AssignmentTypeEnum
    description: Optional[str]
    is_active: bool
    assigned_at: datetime
    assigned_by: Optional[int]
    ended_at: Optional[datetime]
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR TASK ASSIGNMENT SCHEMAS
# ============================================================================

class SupervisorTaskAssignmentCreate(BaseModel):
    """Create task assignment"""
    supervisor_id: int = Field(..., description="Supervisor ID")
    work_order_id: int = Field(..., description="Work order ID")
    task_type: TaskTypeEnum = Field(..., description="Task type")
    inspection_id: Optional[int] = Field(None, description="Inspection ID")
    notes: Optional[str] = Field(None, description="Task notes")


class SupervisorTaskAssignmentUpdate(BaseModel):
    """Update task assignment"""
    status: Optional[TaskStatusEnum] = None
    notes: Optional[str] = None
    rejection_reason: Optional[str] = None
    signature_base64: Optional[str] = None


class SupervisorTaskAssignmentResponse(BaseModel):
    """Task assignment response"""
    id: int
    supervisor_id: int
    work_order_id: int
    inspection_id: Optional[int]
    task_type: TaskTypeEnum
    status: TaskStatusEnum
    notes: Optional[str]
    rejection_reason: Optional[str]
    completed_at: Optional[datetime]
    completed_by: Optional[int]
    signed_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR APPROVALS SCHEMAS
# ============================================================================

class SupervisorApprovalCreate(BaseModel):
    """Create approval request"""
    supervisor_id: int = Field(..., description="Supervisor ID")
    approval_type: ApprovalTypeEnum = Field(..., description="Approval type")
    work_order_id: Optional[int] = Field(None, description="Work order ID")
    inspection_id: Optional[int] = Field(None, description="Inspection ID")
    comments: Optional[str] = Field(None, description="Initial comments")


class SupervisorApprovalApprove(BaseModel):
    """Approve request"""
    signature_base64: Optional[str] = Field(None, description="Digital signature")
    comments: Optional[str] = Field(None, description="Approval comments")


class SupervisorApprovalReject(BaseModel):
    """Reject request"""
    rejection_reason: str = Field(..., description="Rejection reason")


class SupervisorApprovalResponse(BaseModel):
    """Approval response"""
    id: int
    supervisor_id: int
    approval_type: ApprovalTypeEnum
    status: ApprovalStatusEnum
    work_order_id: Optional[int]
    inspection_id: Optional[int]
    comments: Optional[str]
    rejection_reason: Optional[str]
    approved_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR PERFORMANCE METRICS SCHEMAS
# ============================================================================

class SupervisorPerformanceMetricsResponse(BaseModel):
    """Performance metrics response"""
    id: int
    supervisor_id: int
    metric_date: date
    tasks_assigned: int
    tasks_completed: int
    tasks_approved: int
    tasks_rejected: int
    inspections_reviewed: int
    inspections_approved: int
    inspections_rejected: int
    approval_rate: float
    average_response_time_minutes: float
    performance_score: float
    team_members_count: int
    team_satisfaction_rating: float
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR AUDIT LOG SCHEMAS
# ============================================================================

class SupervisorAuditLogResponse(BaseModel):
    """Audit log response"""
    id: int
    supervisor_id: int
    action_type: str
    resource_type: str
    resource_id: Optional[int]
    old_values: Optional[Dict[str, Any]]
    new_values: Optional[Dict[str, Any]]
    performed_by: Optional[int]
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR QUALIFICATIONS SCHEMAS
# ============================================================================

class SupervisorQualificationCreate(BaseModel):
    """Create qualification"""
    supervisor_id: int = Field(..., description="Supervisor ID")
    name: str = Field(..., max_length=150, description="Qualification name")
    certificate_number: Optional[str] = Field(None, max_length=100)
    issuing_body: Optional[str] = Field(None, max_length=150)
    issued_date: date = Field(..., description="Issue date")
    expiry_date: Optional[date] = Field(None, description="Expiry date")
    certificate_base64: Optional[str] = Field(None, description="Base64 encoded certificate")


class SupervisorQualificationResponse(BaseModel):
    """Qualification response"""
    id: int
    supervisor_id: int
    name: str
    certificate_number: Optional[str]
    issuing_body: Optional[str]
    issued_date: date
    expiry_date: Optional[date]
    is_verified: bool
    verified_by: Optional[int]
    verified_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUPERVISOR ACTIVITY LOG SCHEMAS
# ============================================================================

class SupervisorActivityLogResponse(BaseModel):
    """Activity log response"""
    id: int
    supervisor_id: int
    activity_type: str
    activity_description: Optional[str]
    related_user_id: Optional[int]
    related_work_order_id: Optional[int]
    related_inspection_id: Optional[int]
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SUMMARY AND STATISTICS SCHEMAS
# ============================================================================

class SupervisorTeamSummary(BaseModel):
    """Team summary"""
    supervisor_id: int
    team_members_count: int
    active_tasks: int
    pending_approvals: int
    total_completed_tasks: int


class SupervisorDashboardResponse(BaseModel):
    """Dashboard response"""
    supervisor: SupervisorProfileResponse
    pending_tasks: int
    pending_approvals: int
    today_completed_tasks: int
    today_approvals: int
    average_rating: float
    team_members: int
    recent_activities: List[SupervisorActivityLogResponse]
    today_performance_metrics: Optional[SupervisorPerformanceMetricsResponse]


class SupervisorListResponse(BaseModel):
    """Supervisor list response"""
    total: int
    limit: int
    skip: int
    supervisors: List[SupervisorProfileResponse]


# ============================================================================
# BULK OPERATIONS SCHEMAS
# ============================================================================

class BulkAssignmentCreate(BaseModel):
    """Bulk assignment creation"""
    supervisor_id: int = Field(..., description="Supervisor ID")
    engineer_ids: List[int] = Field(..., description="List of engineer IDs")
    assignment_type: AssignmentTypeEnum = Field(..., description="Assignment type")


class BulkApprovalResponse(BaseModel):
    """Bulk approval response"""
    successful: int
    failed: int
    errors: List[str] = []


# ============================================================================
# PAGINATION AND FILTERING SCHEMAS
# ============================================================================

class SupervisorFilterSchema(BaseModel):
    """Filter parameters"""
    status: Optional[SupervisorStatusEnum] = None
    department: Optional[str] = None
    is_verified: Optional[bool] = None
    min_rating: Optional[float] = Field(None, ge=0, le=5)
    skip: int = Field(0, ge=0)
    limit: int = Field(100, ge=1, le=1000)