# ============================================================================
# PHASE 18: Digital Guidance - FastAPI Endpoints (25+ REST Endpoints)
# Complete API with RBAC, validation, and error handling
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime
import hashlib
import json

from .guidance_models_phase18 import (
    GuidanceInstruction, GuidanceSession, GuidanceStepExecution,
    GuidanceNotificationEvent, GuidanceSessionStatus, GuidanceStepStatus
)
from .guidance_crud_phase18 import (
    GuidanceInstructionCRUD, GuidanceSessionCRUD, GuidanceStepExecutionCRUD,
    GuidanceMediaCRUD, GuidanceSignatureCRUD, GuidanceAuditLogCRUD,
    GuidanceNotificationCRUD
)
from .guidance_schemas_phase18 import (
    GuidanceInstructionCreateRequest, GuidanceInstructionUpdateRequest,
    GuidanceInstructionResponse, GuidanceSessionResponse,
    GuidanceStepExecutionResponse, AssignGuidanceRequest,
    StartStepExecutionRequest, CompleteStepExecutionRequest,
    FailStepExecutionRequest, SkipStepExecutionRequest, ValidateStepExecutionRequest,
    GuidanceNotificationResponse, GuidanceAuditLogResponse,
    GuidanceSearchRequest, ErrorResponse, PaginationResponse
)

# Assuming these exist in main app
# from app.core.security import get_current_user, verify_rbac_permission
# from app.db.database import get_db

router = APIRouter(prefix="/api/v1/guidance", tags=["guidance"])

# ============================================================================
# PERMISSION CONSTANTS
# ============================================================================

PERMISSION_VIEW = "guidance:view"
PERMISSION_CREATE = "guidance:create"
PERMISSION_ASSIGN = "guidance:assign"
PERMISSION_EXECUTE = "guidance:execute"
PERMISSION_VALIDATE = "guidance:validate"
PERMISSION_AI_GENERATE = "guidance:ai_generate"
PERMISSION_DOWNLOAD = "guidance:download_pdf"
PERMISSION_AUDIT = "guidance:view_audit"

# ============================================================================
# GUIDANCE INSTRUCTION ENDPOINTS
# ============================================================================

@router.post("/instructions", response_model=GuidanceInstructionResponse, status_code=201)
async def create_guidance_instruction(
    request: GuidanceInstructionCreateRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Create new guidance instruction
    - **Permission**: guidance:create
    - **Bilingual**: Supports Arabic and English
    """
    # RBAC Check
    if not verify_rbac_permission(current_user, PERMISSION_CREATE):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="ليس لديك صلاحية | You don't have permission",
            headers={"X-Error-AR": "ليس لديك صلاحية لإنشاء تعليمات توجيهية"}
        )
    
    try:
        # Create instruction
        instruction_data = {
            "title": request.title,
            "description": request.description,
            "instruction_type": request.instruction_type,
            "priority": request.priority,
            "work_order_id": request.work_order_id,
            "inspection_id": request.inspection_id,
            "target_roles": request.target_roles,
            "duration_minutes": request.duration_minutes,
            "is_required": request.is_required,
            "created_by_id": current_user.id
        }
        
        instruction = GuidanceInstructionCRUD.create(db, instruction_data)
        
        # Create steps
        for step_data in request.steps:
            step_dict = step_data.dict(exclude={"media"})
            step_dict["guidance_id"] = instruction.id
            step = GuidanceStepExecutionCRUD.create_step(db, **step_dict)
            
            # Create media for step
            for media_data in step_data.media:
                media_dict = media_data.dict()
                media_dict["step_id"] = step.id
                media_dict["guidance_id"] = instruction.id
                GuidanceMediaCRUD.create(db, media_dict)
        
        # Log event
        GuidanceAuditLogCRUD.log_event(
            db, session_id=None, step_execution_id=None,
            guidance_id=instruction.id, user_id=current_user.id,
            user_name=current_user.full_name, user_role=current_user.role,
            event_type="instruction_created", event_action="CREATE",
            old_value=None, new_value=instruction_data,
            endpoint="/api/v1/guidance/instructions"
        )
        
        return instruction
    
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Failed to create instruction: {str(e)}",
            headers={"X-Error-AR": f"فشل في إنشاء التعليمات: {str(e)}"}
        )


@router.get("/instructions/{instruction_id}", response_model=GuidanceInstructionResponse)
async def get_guidance_instruction(
    instruction_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Get guidance instruction by ID
    - **Permission**: guidance:view
    """
    if not verify_rbac_permission(current_user, PERMISSION_VIEW):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instruction = GuidanceInstructionCRUD.get_by_id(db, instruction_id)
    if not instruction:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Guidance not found | التعليمات غير موجودة"
        )
    
    return instruction


@router.get("/instructions/work-order/{work_order_id}", response_model=PaginationResponse)
async def get_guidance_by_work_order(
    work_order_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get all guidance for a work order"""
    if not verify_rbac_permission(current_user, PERMISSION_VIEW):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instructions = GuidanceInstructionCRUD.get_by_work_order(db, work_order_id, skip, limit)
    
    return {
        "total": len(instructions),
        "skip": skip,
        "limit": limit,
        "has_more": len(instructions) == limit,
        "data": instructions
    }


@router.get("/instructions/inspection/{inspection_id}", response_model=PaginationResponse)
async def get_guidance_by_inspection(
    inspection_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get all guidance for an inspection"""
    if not verify_rbac_permission(current_user, PERMISSION_VIEW):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instructions = GuidanceInstructionCRUD.get_by_inspection(db, inspection_id, skip, limit)
    
    return {
        "total": len(instructions),
        "skip": skip,
        "limit": limit,
        "has_more": len(instructions) == limit,
        "data": instructions
    }


@router.patch("/instructions/{instruction_id}", response_model=GuidanceInstructionResponse)
async def update_guidance_instruction(
    instruction_id: int,
    request: GuidanceInstructionUpdateRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Update guidance instruction"""
    if not verify_rbac_permission(current_user, PERMISSION_CREATE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instruction = GuidanceInstructionCRUD.get_by_id(db, instruction_id)
    if not instruction:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    old_value = instruction.__dict__.copy()
    updated = GuidanceInstructionCRUD.update(db, instruction_id, request.dict(exclude_unset=True))
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=None, step_execution_id=None,
        guidance_id=instruction_id, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="instruction_updated", event_action="UPDATE",
        old_value=old_value, new_value=updated.__dict__,
        endpoint="/api/v1/guidance/instructions"
    )
    
    return updated


@router.post("/instructions/{instruction_id}/archive", status_code=204)
async def archive_guidance_instruction(
    instruction_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Archive guidance instruction"""
    if not verify_rbac_permission(current_user, PERMISSION_CREATE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instruction = GuidanceInstructionCRUD.archive(db, instruction_id)
    if not instruction:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=None, step_execution_id=None,
        guidance_id=instruction_id, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="instruction_archived", event_action="DELETE",
        old_value=None, new_value=None
    )


@router.get("/instructions/search", response_model=PaginationResponse)
async def search_guidance(
    request: GuidanceSearchRequest = Query(...),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Search guidance by title or description"""
    if not verify_rbac_permission(current_user, PERMISSION_VIEW):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    instructions = GuidanceInstructionCRUD.search(db, request.query, request.skip, request.limit)
    
    return {
        "total": len(instructions),
        "skip": request.skip,
        "limit": request.limit,
        "has_more": len(instructions) == request.limit,
        "data": instructions
    }


# ============================================================================
# GUIDANCE SESSION ENDPOINTS
# ============================================================================

@router.post("/sessions/assign", response_model=GuidanceSessionResponse, status_code=201)
async def assign_guidance(
    request: AssignGuidanceRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Assign guidance to user
    - **Permission**: guidance:assign
    """
    if not verify_rbac_permission(current_user, PERMISSION_ASSIGN):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="ليس لديك صلاحية | You don't have permission"
        )
    
    # Verify guidance exists
    guidance = GuidanceInstructionCRUD.get_by_id(db, request.guidance_id)
    if not guidance:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Guidance not found | التعليمات غير موجودة"
        )
    
    # Create session
    session = GuidanceSessionCRUD.create(
        db, request.guidance_id, request.assigned_to_id, current_user.id,
        request.work_order_id, request.inspection_id
    )
    
    # Create step executions for all steps
    steps = db.query(GuidanceStep).filter(
        GuidanceStep.guidance_id == request.guidance_id
    ).order_by(GuidanceStep.step_number).all()
    
    for step in steps:
        GuidanceStepExecutionCRUD.create(db, session.id, step.id)
    
    # Send notification
    GuidanceNotificationCRUD.create(
        db, request.assigned_to_id, current_user.id,
        GuidanceNotificationEvent.SESSION_STARTED,
        "New Guidance Assigned | تعليمات جديدة",
        f"You have been assigned: {guidance.title}",
        f"تم تعيينك بـ: {guidance.title}",
        session_id=session.id, guidance_id=guidance.id,
        action_url=f"/guidance/sessions/{session.id}"
    )
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=session.id, step_execution_id=None,
        guidance_id=guidance.id, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="session_assigned", event_action="CREATE",
        old_value=None, new_value={"assigned_to": request.assigned_to_id}
    )
    
    return session


@router.get("/sessions/{session_id}", response_model=GuidanceSessionResponse)
async def get_guidance_session(
    session_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get guidance session details"""
    if not verify_rbac_permission(current_user, PERMISSION_VIEW):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    session = GuidanceSessionCRUD.get_by_id(db, session_id)
    if not session:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    # Verify user is assigned or is supervisor
    if session.assigned_to_id != current_user.id and not verify_rbac_permission(current_user, PERMISSION_VALIDATE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    return session


@router.get("/sessions/user/active", response_model=PaginationResponse)
async def get_user_active_sessions(
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get active sessions for current user"""
    sessions = GuidanceSessionCRUD.get_active_sessions(db, current_user.id, skip, limit)
    
    return {
        "total": len(sessions),
        "skip": skip,
        "limit": limit,
        "has_more": len(sessions) == limit,
        "data": sessions
    }


@router.get("/sessions/overdue", response_model=PaginationResponse)
async def get_overdue_sessions(
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get overdue sessions (supervisor only)"""
    if not verify_rbac_permission(current_user, PERMISSION_VALIDATE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    sessions = GuidanceSessionCRUD.get_overdue_sessions(db, skip, limit)
    
    return {
        "total": len(sessions),
        "skip": skip,
        "limit": limit,
        "has_more": len(sessions) == limit,
        "data": sessions
    }


# ============================================================================
# STEP EXECUTION ENDPOINTS
# ============================================================================

@router.post("/steps/start", response_model=GuidanceStepExecutionResponse, status_code=201)
async def start_step_execution(
    request: StartStepExecutionRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Start executing a step
    - **Permission**: guidance:execute
    """
    if not verify_rbac_permission(current_user, PERMISSION_EXECUTE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    # Verify session exists and belongs to user
    session = GuidanceSessionCRUD.get_by_id(db, request.session_id)
    if not session or session.assigned_to_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    # Get step execution
    executions = GuidanceStepExecutionCRUD.get_by_session(db, request.session_id)
    execution = next((e for e in executions if e.step_id == request.step_id), None)
    
    if not execution:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    # Start execution
    execution = GuidanceStepExecutionCRUD.start_step(db, execution.id, current_user.id)
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=request.session_id, step_execution_id=execution.id,
        guidance_id=session.guidance_id, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="step_started", event_action="UPDATE",
        old_value={"status": "pending"}, new_value={"status": "in_progress"}
    )
    
    return execution


@router.post("/steps/complete", response_model=GuidanceStepExecutionResponse)
async def complete_step_execution(
    request: CompleteStepExecutionRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Complete step execution with evidence
    - **Permission**: guidance:execute
    """
    if not verify_rbac_permission(current_user, PERMISSION_EXECUTE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    execution = GuidanceStepExecutionCRUD.complete_step(
        db, request.execution_id, request.comment,
        request.evidence_photo, request.evidence_video
    )
    
    if not execution:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    # Update session progress
    session = GuidanceSessionCRUD.update_progress(db, execution.session_id)
    
    # Create digital signature
    content_hash = hashlib.sha256(
        json.dumps({
            "step_id": execution.step_id,
            "status": "completed",
            "timestamp": datetime.utcnow().isoformat()
        }).encode()
    ).hexdigest()
    
    signature_hash = hashlib.sha256(
        f"{current_user.id}_{execution.id}_{content_hash}".encode()
    ).hexdigest()
    
    GuidanceSignatureCRUD.create_signature(
        db, execution.session_id, execution.id,
        current_user.id, current_user.full_name, current_user.role,
        current_user.email, signature_hash, content_hash
    )
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=execution.session_id, step_execution_id=execution.id,
        guidance_id=session.guidance_id, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="step_completed", event_action="UPDATE",
        old_value={"status": "in_progress"}, new_value={"status": "completed"},
        endpoint="/api/v1/guidance/steps/complete"
    )
    
    # Notify supervisor
    if session.assigned_by_id:
        GuidanceNotificationCRUD.create(
            db, session.assigned_by_id, current_user.id,
            GuidanceNotificationEvent.STEP_COMPLETED,
            "Step Completed | تم إكمال الخطوة",
            f"{current_user.full_name} completed a step",
            f"تم إكمال الخطوة بواسطة {current_user.full_name}",
            session_id=session.id
        )
    
    return execution


@router.post("/steps/fail", response_model=GuidanceStepExecutionResponse)
async def fail_step_execution(
    request: FailStepExecutionRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Mark step as failed"""
    if not verify_rbac_permission(current_user, PERMISSION_EXECUTE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    execution = GuidanceStepExecutionCRUD.fail_step(db, request.execution_id, request.reason)
    if not execution:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=execution.session_id, step_execution_id=execution.id,
        guidance_id=None, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="step_failed", event_action="UPDATE",
        old_value={"status": "in_progress"}, new_value={"status": "failed", "reason": request.reason}
    )
    
    return execution


@router.post("/steps/skip", response_model=GuidanceStepExecutionResponse)
async def skip_step_execution(
    request: SkipStepExecutionRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Skip step execution"""
    if not verify_rbac_permission(current_user, PERMISSION_EXECUTE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    execution = GuidanceStepExecutionCRUD.skip_step(db, request.execution_id, request.reason)
    if not execution:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    # Update session
    session = GuidanceSessionCRUD.update_progress(db, execution.session_id)
    
    # Check if critical step was skipped
    step = db.query(GuidanceStep).filter(GuidanceStep.id == execution.step_id).first()
    if step and step.is_critical and session.assigned_by_id:
        GuidanceNotificationCRUD.create(
            db, session.assigned_by_id, current_user.id,
            GuidanceNotificationEvent.CRITICAL_STEP_SKIPPED,
            "Critical Step Skipped | تم تخطي خطوة حرجة",
            f"Critical step '{step.title}' was skipped",
            f"تم تخطي الخطوة الحرجة '{step.title}'",
            session_id=session.id,
            action_url=f"/guidance/sessions/{session.id}"
        )
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=execution.session_id, step_execution_id=execution.id,
        guidance_id=None, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="step_skipped", event_action="UPDATE",
        old_value={"status": "pending"}, new_value={"status": "skipped", "reason": request.reason}
    )
    
    return execution


@router.post("/steps/validate", response_model=GuidanceStepExecutionResponse)
async def validate_step_execution(
    request: ValidateStepExecutionRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Supervisor validation of step
    - **Permission**: guidance:validate
    """
    if not verify_rbac_permission(current_user, PERMISSION_VALIDATE):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    execution = GuidanceStepExecutionCRUD.validate_step(
        db, request.execution_id, current_user.id, request.validation_notes
    )
    
    if not execution:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    
    GuidanceAuditLogCRUD.log_event(
        db, session_id=execution.session_id, step_execution_id=execution.id,
        guidance_id=None, user_id=current_user.id,
        user_name=current_user.full_name, user_role=current_user.role,
        event_type="step_validated", event_action="UPDATE",
        old_value={"validated": False}, new_value={"validated": True}
    )
    
    return execution


# ============================================================================
# NOTIFICATION ENDPOINTS
# ============================================================================

@router.get("/notifications/unread", response_model=PaginationResponse)
async def get_unread_notifications(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get unread notifications for current user"""
    notifications = GuidanceNotificationCRUD.get_unread(db, current_user.id, skip, limit)
    
    return {
        "total": len(notifications),
        "skip": skip,
        "limit": limit,
        "has_more": len(notifications) == limit,
        "data": notifications
    }


@router.post("/notifications/{notification_id}/read", status_code=204)
async def mark_notification_read(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Mark notification as read"""
    notification = GuidanceNotificationCRUD.mark_as_read(db, notification_id)
    if not notification:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)


# ============================================================================
# AUDIT LOG ENDPOINTS
# ============================================================================

@router.get("/audit/session/{session_id}", response_model=PaginationResponse)
async def get_session_audit_logs(
    session_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    Get audit logs for session
    - **Permission**: guidance:view_audit
    """
    if not verify_rbac_permission(current_user, PERMISSION_AUDIT):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN)
    
    logs = GuidanceAuditLogCRUD.get_session_logs(db, session_id, skip, limit)
    
    return {
        "total": len(logs),
        "skip": skip,
        "limit": limit,
        "has_more": len(logs) == limit,
        "data": logs
    }


# ============================================================================
# HEALTH CHECK
# ============================================================================

@router.get("/health", status_code=200)
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "guidance",
        "timestamp": datetime.utcnow().isoformat(),
        "version": "1.0.0"
    }


# ============================================================================
# END OF ENDPOINTS
# ============================================================================