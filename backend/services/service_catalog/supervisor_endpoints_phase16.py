# ============================================================================
# PHASE 16: SUPERVISOR MANAGEMENT API ENDPOINTS
# FastAPI endpoints for supervisor management
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, Query, Body, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime, date

from supervisor_models_phase16 import *
from supervisor_schemas_phase16 import *
from supervisor_crud_phase16 import (
    SupervisorProfileCRUD,
    SupervisorAssignmentCRUD,
    SupervisorTaskAssignmentCRUD,
    SupervisorPerformanceMetricsCRUD,
    SupervisorAuditLogCRUD,
    SupervisorApprovalsCRUD,
    SupervisorActivityLogCRUD,
)

# Create router
router = APIRouter(prefix="/api/v1/supervisors", tags=["supervisors"])

# ============================================================================
# DEPENDENCY INJECTION
# ============================================================================

def get_db() -> Session:
    """Get database session"""
    from sqlalchemy import create_engine
    from sqlalchemy.orm import sessionmaker
    
    DATABASE_URL = "postgresql://yaman_user:yaman_password@db:5432/yaman_hybrid"
    engine = create_engine(DATABASE_URL)
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def check_permission(permission_name: str):
    """Check user permission"""
    async def _check_permission(user_id: int = None):
        # TODO: Implement RBAC check from Phase 10
        # This is a placeholder
        return True
    return _check_permission


# ============================================================================
# 1. HEALTH CHECK
# ============================================================================

@router.get("/health", tags=["health"])
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "supervisor_management",
        "version": "1.0.0",
        "timestamp": datetime.utcnow()
    }


# ============================================================================
# 2. SUPERVISOR PROFILE ENDPOINTS
# ============================================================================

@router.post(
    "/create",
    response_model=SupervisorProfileResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["supervisor_profiles"],
    summary="Create new supervisor",
    description="Create a new supervisor profile"
)
async def create_supervisor(
    data: SupervisorProfileCreate,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Create new supervisor profile"""
    try:
        supervisor = SupervisorProfileCRUD.create_supervisor(
            db,
            user_id=data.user_id,
            phone=data.phone,
            department=data.department,
            digital_signature_base64=data.digital_signature_base64,
            profile_image_url=data.profile_image_url,
            is_verified=data.is_verified
        )
        
        # Log action
        SupervisorAuditLogCRUD.log_action(
            db,
            supervisor_id=supervisor.id,
            action_type="create",
            resource_type="supervisor_profile",
            resource_id=supervisor.id,
            performed_by=current_user_id
        )
        
        return supervisor
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error": str(e),
                "error_ar": "خطأ في إنشاء ملف المشرف"
            }
        )


@router.get(
    "/{supervisor_id}",
    response_model=SupervisorProfileResponse,
    tags=["supervisor_profiles"],
    summary="Get supervisor by ID",
    description="Retrieve supervisor profile by ID"
)
async def get_supervisor(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get supervisor by ID"""
    supervisor = SupervisorProfileCRUD.get_supervisor(db, supervisor_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": f"Supervisor with ID {supervisor_id} not found",
                "error_ar": f"لم يتم العثور على مشرف برقم {supervisor_id}"
            }
        )
    
    return supervisor


@router.get(
    "/user/{user_id}",
    response_model=SupervisorProfileResponse,
    tags=["supervisor_profiles"],
    summary="Get supervisor by user ID"
)
async def get_supervisor_by_user(
    user_id: int,
    db: Session = Depends(get_db)
):
    """Get supervisor by user ID"""
    supervisor = SupervisorProfileCRUD.get_supervisor_by_user(db, user_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": f"Supervisor for user {user_id} not found",
                "error_ar": f"لم يتم العثور على مشرف للمستخدم {user_id}"
            }
        )
    
    return supervisor


@router.get(
    "/list/all",
    response_model=SupervisorListResponse,
    tags=["supervisor_profiles"],
    summary="List all supervisors",
    description="Get list of all supervisors with pagination"
)
async def list_supervisors(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    status: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    """List all supervisors"""
    supervisors = SupervisorProfileCRUD.get_all_supervisors(db, skip, limit, status)
    
    total = db.query(SupervisorProfile).count()
    
    return SupervisorListResponse(
        total=total,
        limit=limit,
        skip=skip,
        supervisors=supervisors
    )


@router.put(
    "/{supervisor_id}",
    response_model=SupervisorProfileResponse,
    tags=["supervisor_profiles"],
    summary="Update supervisor",
    description="Update supervisor profile information"
)
async def update_supervisor(
    supervisor_id: int,
    data: SupervisorProfileUpdate,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Update supervisor profile"""
    supervisor = SupervisorProfileCRUD.get_supervisor(db, supervisor_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Supervisor not found",
                "error_ar": "المشرف غير موجود"
            }
        )
    
    # Store old values
    old_values = {
        "phone": supervisor.phone,
        "status": supervisor.status
    }
    
    updated = SupervisorProfileCRUD.update_supervisor(
        db, supervisor_id,
        **data.dict(exclude_unset=True)
    )
    
    # Log action
    SupervisorAuditLogCRUD.log_action(
        db,
        supervisor_id=supervisor_id,
        action_type="update",
        resource_type="supervisor_profile",
        resource_id=supervisor_id,
        old_values=old_values,
        new_values=data.dict(exclude_unset=True),
        performed_by=current_user_id
    )
    
    return updated


@router.post(
    "/{supervisor_id}/suspend",
    response_model=SupervisorProfileResponse,
    tags=["supervisor_profiles"],
    summary="Suspend supervisor",
    description="Suspend supervisor account"
)
async def suspend_supervisor(
    supervisor_id: int,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Suspend supervisor"""
    supervisor = SupervisorProfileCRUD.suspend_supervisor(db, supervisor_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Supervisor not found",
                "error_ar": "المشرف غير موجود"
            }
        )
    
    return supervisor


@router.post(
    "/{supervisor_id}/activate",
    response_model=SupervisorProfileResponse,
    tags=["supervisor_profiles"],
    summary="Activate supervisor",
    description="Activate suspended supervisor account"
)
async def activate_supervisor(
    supervisor_id: int,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Activate supervisor"""
    supervisor = SupervisorProfileCRUD.activate_supervisor(db, supervisor_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Supervisor not found",
                "error_ar": "المشرف غير موجود"
            }
        )
    
    return supervisor


# ============================================================================
# 3. SUPERVISOR ASSIGNMENTS ENDPOINTS
# ============================================================================

@router.post(
    "/{supervisor_id}/assign-engineer",
    response_model=SupervisorAssignmentResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["assignments"],
    summary="Assign engineer to supervisor",
    description="Create assignment between supervisor and engineer"
)
async def assign_engineer(
    supervisor_id: int,
    data: SupervisorAssignmentCreate,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Assign engineer to supervisor"""
    try:
        assignment = SupervisorAssignmentCRUD.create_assignment(
            db,
            supervisor_id=supervisor_id,
            engineer_id=data.engineer_id,
            assignment_type=data.assignment_type.value,
            description=data.description,
            assigned_by=current_user_id
        )
        
        # Log action
        SupervisorAuditLogCRUD.log_action(
            db,
            supervisor_id=supervisor_id,
            action_type="assign_engineer",
            resource_type="assignment",
            resource_id=assignment.id,
            performed_by=current_user_id
        )
        
        return assignment
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error": str(e),
                "error_ar": "خطأ في إسناد المهندس"
            }
        )


@router.get(
    "/{supervisor_id}/team",
    response_model=List[SupervisorAssignmentResponse],
    tags=["assignments"],
    summary="Get supervisor team",
    description="Get all engineers assigned to supervisor"
)
async def get_supervisor_team(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get supervisor team"""
    assignments = SupervisorAssignmentCRUD.get_supervisor_team(db, supervisor_id)
    return assignments


@router.get(
    "/{supervisor_id}/team-size",
    tags=["assignments"],
    summary="Get team size",
    description="Get number of team members"
)
async def get_team_size(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get team size"""
    size = SupervisorAssignmentCRUD.get_team_size(db, supervisor_id)
    return {"team_size": size}


@router.delete(
    "/assignments/{assignment_id}",
    tags=["assignments"],
    summary="End assignment",
    description="End supervisor assignment"
)
async def end_assignment(
    assignment_id: int,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """End assignment"""
    assignment = SupervisorAssignmentCRUD.end_assignment(db, assignment_id)
    
    if not assignment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Assignment not found",
                "error_ar": "الإسناد غير موجود"
            }
        )
    
    return {"message": "Assignment ended successfully"}


# ============================================================================
# 4. SUPERVISOR TASK ASSIGNMENTS ENDPOINTS
# ============================================================================

@router.post(
    "/{supervisor_id}/assign-task",
    response_model=SupervisorTaskAssignmentResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["tasks"],
    summary="Assign task to supervisor",
    description="Create new task assignment for supervisor"
)
async def assign_task(
    supervisor_id: int,
    data: SupervisorTaskAssignmentCreate,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Assign task to supervisor"""
    try:
        task = SupervisorTaskAssignmentCRUD.create_task_assignment(
            db,
            supervisor_id=supervisor_id,
            work_order_id=data.work_order_id,
            task_type=data.task_type.value,
            inspection_id=data.inspection_id,
            notes=data.notes
        )
        
        # Log action
        SupervisorActivityLogCRUD.log_activity(
            db,
            supervisor_id=supervisor_id,
            activity_type=ActivityType.assign_task.value,
            related_work_order_id=data.work_order_id
        )
        
        return task
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error": str(e),
                "error_ar": "خطأ في إسناد المهمة"
            }
        )


@router.get(
    "/{supervisor_id}/tasks",
    response_model=List[SupervisorTaskAssignmentResponse],
    tags=["tasks"],
    summary="Get supervisor tasks",
    description="Get all tasks assigned to supervisor"
)
async def get_supervisor_tasks(
    supervisor_id: int,
    status: Optional[str] = Query(None),
    task_type: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    """Get supervisor tasks"""
    tasks = SupervisorTaskAssignmentCRUD.get_supervisor_tasks(
        db, supervisor_id, status, task_type
    )
    return tasks


@router.get(
    "/{supervisor_id}/tasks/pending",
    response_model=List[SupervisorTaskAssignmentResponse],
    tags=["tasks"],
    summary="Get pending tasks",
    description="Get pending and in-progress tasks for supervisor"
)
async def get_pending_tasks(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get pending tasks"""
    tasks = SupervisorTaskAssignmentCRUD.get_pending_tasks(db, supervisor_id)
    return tasks


@router.put(
    "/tasks/{task_id}/status",
    response_model=SupervisorTaskAssignmentResponse,
    tags=["tasks"],
    summary="Update task status",
    description="Update task status and add completion info"
)
async def update_task_status(
    task_id: int,
    status: TaskStatusEnum = Query(...),
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Update task status"""
    task = SupervisorTaskAssignmentCRUD.update_task_status(
        db, task_id, status.value, completed_by=current_user_id
    )
    
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Task not found",
                "error_ar": "المهمة غير موجودة"
            }
        )
    
    return task


@router.post(
    "/tasks/{task_id}/approve",
    response_model=SupervisorTaskAssignmentResponse,
    tags=["tasks"],
    summary="Approve task",
    description="Approve task with optional signature"
)
async def approve_task(
    task_id: int,
    signature_base64: Optional[str] = Body(None),
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Approve task"""
    task = SupervisorTaskAssignmentCRUD.update_task_status(
        db, task_id, TaskStatus.approved.value,
        completed_by=current_user_id,
        signature=signature_base64
    )
    
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Task not found",
                "error_ar": "المهمة غير موجودة"
            }
        )
    
    # Log activity
    SupervisorActivityLogCRUD.log_activity(
        db,
        supervisor_id=task.supervisor_id,
        activity_type=ActivityType.approve.value,
        related_work_order_id=task.work_order_id
    )
    
    return task


# ============================================================================
# 5. SUPERVISOR APPROVALS ENDPOINTS
# ============================================================================

@router.post(
    "/{supervisor_id}/approvals/create",
    response_model=SupervisorApprovalResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["approvals"],
    summary="Create approval request",
    description="Create new approval request for supervisor"
)
async def create_approval(
    supervisor_id: int,
    data: SupervisorApprovalCreate,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Create approval request"""
    try:
        approval = SupervisorApprovalsCRUD.create_approval(
            db,
            supervisor_id=supervisor_id,
            approval_type=data.approval_type.value,
            work_order_id=data.work_order_id,
            inspection_id=data.inspection_id,
            comments=data.comments
        )
        
        # Log action
        SupervisorAuditLogCRUD.log_action(
            db,
            supervisor_id=supervisor_id,
            action_type="create_approval",
            resource_type="approval",
            resource_id=approval.id,
            performed_by=current_user_id
        )
        
        return approval
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error": str(e),
                "error_ar": "خطأ في إنشاء طلب الاعتماد"
            }
        )


@router.get(
    "/{supervisor_id}/approvals/pending",
    response_model=List[SupervisorApprovalResponse],
    tags=["approvals"],
    summary="Get pending approvals",
    description="Get all pending approval requests for supervisor"
)
async def get_pending_approvals(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get pending approvals"""
    approvals = SupervisorApprovalsCRUD.get_pending_approvals(db, supervisor_id)
    return approvals


@router.post(
    "/approvals/{approval_id}/approve",
    response_model=SupervisorApprovalResponse,
    tags=["approvals"],
    summary="Approve request",
    description="Approve pending approval request"
)
async def approve_request(
    approval_id: int,
    data: SupervisorApprovalApprove,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Approve request"""
    approval = SupervisorApprovalsCRUD.approve_request(
        db, approval_id,
        signature=data.signature_base64,
        comments=data.comments
    )
    
    if not approval:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Approval not found",
                "error_ar": "طلب الاعتماد غير موجود"
            }
        )
    
    # Log activity
    SupervisorActivityLogCRUD.log_activity(
        db,
        supervisor_id=approval.supervisor_id,
        activity_type=ActivityType.approve.value
    )
    
    return approval


@router.post(
    "/approvals/{approval_id}/reject",
    response_model=SupervisorApprovalResponse,
    tags=["approvals"],
    summary="Reject request",
    description="Reject approval request with reason"
)
async def reject_request(
    approval_id: int,
    data: SupervisorApprovalReject,
    db: Session = Depends(get_db),
    current_user_id: int = None
):
    """Reject request"""
    approval = SupervisorApprovalsCRUD.reject_request(
        db, approval_id,
        rejection_reason=data.rejection_reason
    )
    
    if not approval:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Approval not found",
                "error_ar": "طلب الاعتماد غير موجود"
            }
        )
    
    return approval


# ============================================================================
# 6. PERFORMANCE METRICS ENDPOINTS
# ============================================================================

@router.get(
    "/{supervisor_id}/performance/today",
    response_model=SupervisorPerformanceMetricsResponse,
    tags=["performance"],
    summary="Get today performance",
    description="Get today's performance metrics for supervisor"
)
async def get_today_performance(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get today's performance"""
    metrics = SupervisorPerformanceMetricsCRUD.get_daily_metrics(db, supervisor_id)
    
    if not metrics:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Metrics not found",
                "error_ar": "المقاييس غير موجودة"
            }
        )
    
    return metrics


@router.get(
    "/{supervisor_id}/performance/monthly",
    response_model=List[SupervisorPerformanceMetricsResponse],
    tags=["performance"],
    summary="Get monthly performance",
    description="Get monthly performance metrics"
)
async def get_monthly_performance(
    supervisor_id: int,
    year: int = Query(...),
    month: int = Query(..., ge=1, le=12),
    db: Session = Depends(get_db)
):
    """Get monthly performance"""
    metrics = SupervisorPerformanceMetricsCRUD.get_monthly_metrics(
        db, supervisor_id, year, month
    )
    return metrics


# ============================================================================
# 7. AUDIT LOGS ENDPOINTS
# ============================================================================

@router.get(
    "/{supervisor_id}/audit-logs",
    response_model=List[SupervisorAuditLogResponse],
    tags=["audit"],
    summary="Get audit logs",
    description="Get audit logs for supervisor"
)
async def get_audit_logs(
    supervisor_id: int,
    days: int = Query(30, ge=1, le=365),
    action_type: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    """Get audit logs"""
    logs = SupervisorAuditLogCRUD.get_audit_logs(
        db, supervisor_id, action_type, days
    )
    return logs


# ============================================================================
# 8. ACTIVITY LOGS ENDPOINTS
# ============================================================================

@router.get(
    "/{supervisor_id}/activities",
    response_model=List[SupervisorActivityLogResponse],
    tags=["activities"],
    summary="Get recent activities",
    description="Get recent activities for supervisor"
)
async def get_activities(
    supervisor_id: int,
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db)
):
    """Get recent activities"""
    activities = SupervisorActivityLogCRUD.get_recent_activities(db, supervisor_id, limit)
    return activities


# ============================================================================
# 9. DASHBOARD ENDPOINT
# ============================================================================

@router.get(
    "/{supervisor_id}/dashboard",
    response_model=SupervisorDashboardResponse,
    tags=["dashboard"],
    summary="Get supervisor dashboard",
    description="Get complete supervisor dashboard with summary"
)
async def get_supervisor_dashboard(
    supervisor_id: int,
    db: Session = Depends(get_db)
):
    """Get supervisor dashboard"""
    supervisor = SupervisorProfileCRUD.get_supervisor(db, supervisor_id)
    
    if not supervisor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error": "Supervisor not found",
                "error_ar": "المشرف غير موجود"
            }
        )
    
    pending_tasks = SupervisorTaskAssignmentCRUD.get_task_count(
        db, supervisor_id, TaskStatus.pending.value
    )
    pending_approvals = len(SupervisorApprovalsCRUD.get_pending_approvals(db, supervisor_id))
    
    today_completed = SupervisorTaskAssignmentCRUD.get_task_count(
        db, supervisor_id, TaskStatus.completed.value
    )
    
    today_metrics = SupervisorPerformanceMetricsCRUD.get_daily_metrics(db, supervisor_id)
    team_size = SupervisorAssignmentCRUD.get_team_size(db, supervisor_id)
    recent_activities = SupervisorActivityLogCRUD.get_recent_activities(db, supervisor_id, 5)
    
    return SupervisorDashboardResponse(
        supervisor=supervisor,
        pending_tasks=pending_tasks,
        pending_approvals=pending_approvals,
        today_completed_tasks=today_completed,
        today_approvals=0,  # TODO: Calculate from metrics
        average_rating=float(supervisor.average_rating),
        team_members=team_size,
        recent_activities=recent_activities,
        today_performance_metrics=today_metrics
    )
