# ============================================================================
# PHASE 12: Work Order API Endpoints with WebSocket
# المرحلة 12: نقاط نهاية API مع WebSocket
# ============================================================================

from fastapi import (
    APIRouter, Depends, HTTPException, WebSocket, Query, Body, 
    UploadFile, File, BackgroundTasks, status
)
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from typing import List, Optional, Dict, Any, Set
from datetime import datetime
import json
import logging
from concurrent.futures import ThreadPoolExecutor

from work_order_models_phase12 import (
    Subtask, Signature, WorkOrderStateHistory
)
from work_order_crud_phase12 import (
    SubtasksCRUD, SignaturesCRUD, WorkOrderStateHistoryCRUD,
    WorkOrderInspectionCRUD, WorkOrderAnalytics
)
from work_order_schemas_phase12 import *

logger = logging.getLogger(__name__)

# ============================================================================
# ROUTER SETUP
# ============================================================================

router = APIRouter(prefix="/api/v1/work-orders", tags=["Work Orders Phase 12"])

# WebSocket connection manager
class ConnectionManager:
    """Manages WebSocket connections"""
    def __init__(self):
        self.active_connections: Dict[int, Set[WebSocket]] = {}
    
    async def connect(self, websocket: WebSocket, work_order_id: int):
        await websocket.accept()
        if work_order_id not in self.active_connections:
            self.active_connections[work_order_id] = set()
        self.active_connections[work_order_id].add(websocket)
    
    def disconnect(self, websocket: WebSocket, work_order_id: int):
        if work_order_id in self.active_connections:
            self.active_connections[work_order_id].discard(websocket)
            if not self.active_connections[work_order_id]:
                del self.active_connections[work_order_id]
    
    async def broadcast_to_work_order(self, work_order_id: int, message: Dict[str, Any]):
        if work_order_id in self.active_connections:
            for connection in self.active_connections[work_order_id]:
                try:
                    await connection.send_json(message)
                except Exception as e:
                    logger.error(f"Error broadcasting message: {e}")

manager = ConnectionManager()

# ============================================================================
# DEPENDENCY INJECTIONS
# ============================================================================

def get_current_user(token: str = None) -> int:
    """Get current user ID from token"""
    # In production, implement proper JWT validation
    if not token:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED)
    # Parse token and return user_id
    return 1  # Placeholder

def check_permission(required_permission: str):
    """Check user has required permission"""
    def verify_permission(user_id: int = Depends(get_current_user)):
        # In production, check against RBAC system
        return user_id
    return verify_permission

# ============================================================================
# SUBTASKS ENDPOINTS
# ============================================================================

@router.post(
    "/{work_order_id}/subtasks",
    response_model=SubtaskResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create new subtask",
    tags=["Subtasks"]
)
async def create_subtask(
    work_order_id: int,
    request: SubtaskCreateRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("manage_subtasks")),
    db: Session = Depends(lambda: None)
):
    """
    Create a new subtask for a work order
    
    - **work_order_id**: ID of the parent work order
    - **title**: Task title
    - **assigned_to**: Engineer ID
    - **due_date**: Task due date
    """
    try:
        subtask = SubtasksCRUD.create_subtask(
            db=db,
            work_order_id=work_order_id,
            title=request.title,
            description=request.description,
            assigned_to=request.assigned_to,
            due_date=request.due_date,
            priority=request.priority.value,
            estimated_duration=request.estimated_duration,
            created_by=user_id
        )
        
        # Broadcast to WebSocket
        notification = {
            'type': 'subtask_update',
            'action': 'created',
            'data': {
                'subtask_id': subtask.id,
                'task_number': subtask.task_number,
                'title': subtask.title,
                'assigned_to': subtask.assigned_to
            },
            'timestamp': datetime.utcnow().isoformat()
        }
        background_tasks.add_task(manager.broadcast_to_work_order, work_order_id, notification)
        
        return SubtaskResponse.from_orm(subtask)
    except Exception as e:
        logger.error(f"Error creating subtask: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/{work_order_id}/subtasks",
    response_model=List[SubtaskResponse],
    summary="Get all subtasks for work order",
    tags=["Subtasks"]
)
async def get_work_order_subtasks(
    work_order_id: int,
    status: Optional[str] = Query(None, description="Filter by status"),
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get all subtasks for a specific work order"""
    try:
        subtasks = SubtasksCRUD.get_work_order_subtasks(
            db=db,
            work_order_id=work_order_id,
            status_filter=status
        )
        return [SubtaskResponse.from_orm(s) for s in subtasks]
    except Exception as e:
        logger.error(f"Error getting subtasks: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/subtasks/{subtask_id}",
    response_model=SubtaskDetailResponse,
    summary="Get subtask details",
    tags=["Subtasks"]
)
async def get_subtask(
    subtask_id: int,
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get detailed information about a specific subtask"""
    try:
        subtask = SubtasksCRUD.get_subtask(db, subtask_id)
        if not subtask:
            raise HTTPException(status_code=404, detail="Subtask not found")
        
        history = SubtasksCRUD.get_subtask_history(db, subtask_id)
        
        response = SubtaskDetailResponse.from_orm(subtask)
        response.history = [
            {
                'previous_status': h.previous_status,
                'new_status': h.new_status,
                'changed_at': h.changed_at.isoformat(),
                'reason': h.reason
            } for h in history
        ]
        
        return response
    except Exception as e:
        logger.error(f"Error getting subtask: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.patch(
    "/subtasks/{subtask_id}/status",
    response_model=SubtaskResponse,
    summary="Update subtask status",
    tags=["Subtasks"]
)
async def update_subtask_status(
    subtask_id: int,
    request: SubtaskStatusUpdateRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("manage_subtasks")),
    db: Session = Depends(lambda: None)
):
    """Update subtask status with full audit trail"""
    try:
        subtask = SubtasksCRUD.get_subtask(db, subtask_id)
        if not subtask:
            raise HTTPException(status_code=404, detail="Subtask not found")
        
        SubtasksCRUD.update_subtask_status(
            db=db,
            subtask_id=subtask_id,
            new_status=request.new_status.value,
            changed_by=user_id,
            reason=request.reason,
            postponement_reason=request.postponement_reason,
            postponed_until=request.postponed_until,
            actual_duration=request.actual_duration
        )
        
        # Broadcast update
        notification = {
            'type': 'subtask_update',
            'action': 'status_changed',
            'data': {
                'subtask_id': subtask_id,
                'task_number': subtask.task_number,
                'old_status': subtask.status,
                'new_status': request.new_status.value,
                'assigned_to': subtask.assigned_to,
                'reason': request.reason
            },
            'timestamp': datetime.utcnow().isoformat()
        }
        background_tasks.add_task(manager.broadcast_to_work_order, subtask.work_order_id, notification)
        
        subtask = SubtasksCRUD.get_subtask(db, subtask_id)
        return SubtaskResponse.from_orm(subtask)
    except Exception as e:
        logger.error(f"Error updating subtask status: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/engineer/{engineer_id}/subtasks",
    response_model=List[SubtaskResponse],
    summary="Get engineer's subtasks",
    tags=["Subtasks"]
)
async def get_engineer_subtasks(
    engineer_id: int,
    status: Optional[str] = Query(None),
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get all subtasks assigned to an engineer"""
    try:
        subtasks = SubtasksCRUD.get_engineer_subtasks(db, engineer_id, status)
        return [SubtaskResponse.from_orm(s) for s in subtasks]
    except Exception as e:
        logger.error(f"Error getting engineer subtasks: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# SIGNATURES ENDPOINTS
# ============================================================================

@router.post(
    "/{work_order_id}/signatures",
    response_model=SignatureResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create signature",
    tags=["Signatures"]
)
async def create_signature(
    work_order_id: int,
    request: SignatureCreateRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("sign_work_orders")),
    db: Session = Depends(lambda: None)
):
    """
    Create a digital signature for work order
    
    Types: Completion (supervisor), Approval (QA), Customer_Receipt (customer)
    """
    try:
        # Get user details
        # signer_name = get_user_details(user_id)['full_name']
        signer_name = "User"  # Placeholder
        
        signature = SignaturesCRUD.create_signature(
            db=db,
            work_order_id=work_order_id,
            signed_by=user_id,
            signer_name=signer_name,
            signer_role=request.signer_role,
            signature_type=request.signature_type.value,
            signature_image_url=request.signature_image_url,
            signature_data=request.signature_data,
            device_info=request.device_info,
            location_data=request.location_data
        )
        
        # Broadcast
        notification = {
            'type': 'signature_created',
            'action': 'created',
            'data': {
                'signature_id': signature.id,
                'signer_role': request.signer_role,
                'signature_type': request.signature_type.value
            },
            'timestamp': datetime.utcnow().isoformat()
        }
        background_tasks.add_task(manager.broadcast_to_work_order, work_order_id, notification)
        
        return SignatureResponse.from_orm(signature)
    except Exception as e:
        logger.error(f"Error creating signature: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.post(
    "/signatures/{signature_id}/verify",
    response_model=SignatureResponse,
    summary="Verify signature",
    tags=["Signatures"]
)
async def verify_signature(
    signature_id: int,
    request: SignatureVerifyRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("sign_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Verify a digital signature with OTP/Biometric/Manual verification"""
    try:
        # Validate verification code/method
        # In production, implement actual OTP/biometric validation
        
        SignaturesCRUD.verify_signature(
            db=db,
            signature_id=signature_id,
            verification_method=request.verification_method.value,
            verified_by=user_id,
            notes=request.notes
        )
        
        signature = SignaturesCRUD.get_signature(db, signature_id)
        
        # Broadcast
        notification = {
            'type': 'signature_verified',
            'action': 'verified',
            'data': {
                'signature_id': signature_id,
                'verified_by': user_id,
                'verification_method': request.verification_method.value
            },
            'timestamp': datetime.utcnow().isoformat()
        }
        background_tasks.add_task(
            manager.broadcast_to_work_order, 
            signature.work_order_id, 
            notification
        )
        
        return SignatureResponse.from_orm(signature)
    except Exception as e:
        logger.error(f"Error verifying signature: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/{work_order_id}/signatures",
    response_model=List[SignatureResponse],
    summary="Get work order signatures",
    tags=["Signatures"]
)
async def get_work_order_signatures(
    work_order_id: int,
    signature_type: Optional[str] = Query(None),
    user_id: int = Depends(check_permission("view_signatures")),
    db: Session = Depends(lambda: None)
):
    """Get all signatures for a work order"""
    try:
        signatures = SignaturesCRUD.get_work_order_signatures(
            db=db,
            work_order_id=work_order_id,
            signature_type=signature_type
        )
        return [SignatureResponse.from_orm(s) for s in signatures]
    except Exception as e:
        logger.error(f"Error getting signatures: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/{work_order_id}/can-close",
    response_model=Dict[str, Any],
    summary="Check if work order can be closed",
    tags=["Signatures"]
)
async def check_can_close_work_order(
    work_order_id: int,
    user_id: int = Depends(check_permission("edit_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Check if work order can be closed (all requirements met)"""
    try:
        can_close = SignaturesCRUD.can_close_work_order(db, work_order_id)
        
        signatures = SignaturesCRUD.get_verified_signatures(db, work_order_id)
        
        return {
            'can_close': can_close,
            'work_order_id': work_order_id,
            'verified_signatures': len(signatures),
            'required_signatures': 2  # Supervisor + Customer
        }
    except Exception as e:
        logger.error(f"Error checking close status: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# WORK ORDER STATE HISTORY ENDPOINTS
# ============================================================================

@router.get(
    "/{work_order_id}/history",
    response_model=List[WorkOrderStateHistoryResponse],
    summary="Get work order state history",
    tags=["History"]
)
async def get_work_order_history(
    work_order_id: int,
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get complete state change history for a work order"""
    try:
        history = WorkOrderStateHistoryCRUD.get_work_order_history(db, work_order_id)
        return [WorkOrderStateHistoryResponse.from_orm(h) for h in history]
    except Exception as e:
        logger.error(f"Error getting history: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# WORK ORDER INSPECTION LINKING ENDPOINTS
# ============================================================================

@router.post(
    "/{work_order_id}/inspections/link",
    response_model=WorkOrderInspectionResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Link inspection to work order",
    tags=["Inspections"]
)
async def link_inspection_to_work_order(
    work_order_id: int,
    request: WorkOrderInspectionLinkRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("manage_subtasks")),
    db: Session = Depends(lambda: None)
):
    """Link an inspection to a work order"""
    try:
        link = WorkOrderInspectionCRUD.link_inspection(
            db=db,
            work_order_id=work_order_id,
            inspection_id=request.inspection_id,
            notes=request.notes
        )
        
        # Broadcast
        notification = {
            'type': 'inspection_linked',
            'action': 'linked',
            'data': {
                'inspection_id': request.inspection_id,
                'work_order_id': work_order_id
            },
            'timestamp': datetime.utcnow().isoformat()
        }
        background_tasks.add_task(manager.broadcast_to_work_order, work_order_id, notification)
        
        return WorkOrderInspectionResponse.from_orm(link)
    except Exception as e:
        logger.error(f"Error linking inspection: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/{work_order_id}/inspections",
    response_model=List[WorkOrderInspectionResponse],
    summary="Get linked inspections",
    tags=["Inspections"]
)
async def get_work_order_inspections(
    work_order_id: int,
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get all inspections linked to a work order"""
    try:
        links = WorkOrderInspectionCRUD.get_work_order_inspections(db, work_order_id)
        return [WorkOrderInspectionResponse.from_orm(l) for l in links]
    except Exception as e:
        logger.error(f"Error getting inspections: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# ANALYTICS ENDPOINTS
# ============================================================================

@router.get(
    "/{work_order_id}/completion-status",
    response_model=WorkOrderCompletionStatusResponse,
    summary="Get work order completion status",
    tags=["Analytics"]
)
async def get_completion_status(
    work_order_id: int,
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get detailed completion status including signatures"""
    try:
        status_data = WorkOrderAnalytics.get_work_order_completion_status(db, work_order_id)
        can_close = SignaturesCRUD.can_close_work_order(db, work_order_id)
        
        return {
            'work_order_id': work_order_id,
            'can_close': can_close,
            'required_signatures_present': can_close,
            **status_data
        }
    except Exception as e:
        logger.error(f"Error getting completion status: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/engineer/{engineer_id}/workload",
    response_model=EngineerWorkloadResponse,
    summary="Get engineer workload",
    tags=["Analytics"]
)
async def get_engineer_workload(
    engineer_id: int,
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get workload summary for an engineer"""
    try:
        workload = WorkOrderAnalytics.get_engineer_workload(db, engineer_id)
        return EngineerWorkloadResponse(**workload)
    except Exception as e:
        logger.error(f"Error getting engineer workload: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# WEBSOCKET ENDPOINT
# ============================================================================

@router.websocket("/ws/{work_order_id}/{user_id}")
async def websocket_endpoint(
    websocket: WebSocket,
    work_order_id: int,
    user_id: int
):
    """
    WebSocket endpoint for real-time updates on work order
    
    Broadcasts:
    - Subtask status changes
    - Signature updates
    - State transitions
    """
    await manager.connect(websocket, work_order_id)
    try:
        while True:
            data = await websocket.receive_json()
            
            # Handle incoming messages (ping, status requests, etc.)
            if data.get('type') == 'ping':
                await websocket.send_json({
                    'type': 'pong',
                    'timestamp': datetime.utcnow().isoformat()
                })
            
            elif data.get('type') == 'get_status':
                # Send current status
                # This would typically query the database
                status_info = {
                    'type': 'status_update',
                    'work_order_id': work_order_id,
                    'timestamp': datetime.utcnow().isoformat()
                }
                await websocket.send_json(status_info)
                
    except Exception as e:
        logger.error(f"WebSocket error: {str(e)}")
    finally:
        manager.disconnect(websocket, work_order_id)

# ============================================================================
# BATCH OPERATIONS
# ============================================================================

@router.patch(
    "/subtasks/bulk-update",
    response_model=BulkSubtaskResponse,
    summary="Bulk update subtasks",
    tags=["Bulk Operations"]
)
async def bulk_update_subtasks(
    request: BulkSubtaskUpdateRequest,
    background_tasks: BackgroundTasks,
    user_id: int = Depends(check_permission("manage_subtasks")),
    db: Session = Depends(lambda: None)
):
    """Update multiple subtasks in a single request"""
    try:
        success_count = 0
        failed_count = 0
        failed_ids = []
        
        for subtask_id in request.subtask_ids:
            try:
                subtask = SubtasksCRUD.get_subtask(db, subtask_id)
                if not subtask:
                    failed_ids.append(subtask_id)
                    failed_count += 1
                    continue
                
                # Update status if provided
                if request.new_status:
                    SubtasksCRUD.update_subtask_status(
                        db=db,
                        subtask_id=subtask_id,
                        new_status=request.new_status.value,
                        changed_by=user_id,
                        reason=request.reason
                    )
                
                # Update other fields
                if request.new_priority:
                    subtask.priority = request.new_priority.value
                if request.new_assigned_to:
                    subtask.assigned_to = request.new_assigned_to
                
                db.commit()
                success_count += 1
                
            except Exception as e:
                failed_count += 1
                failed_ids.append(subtask_id)
                logger.error(f"Error updating subtask {subtask_id}: {str(e)}")
        
        return BulkSubtaskResponse(
            success_count=success_count,
            failed_count=failed_count,
            total_count=len(request.subtask_ids),
            failed_subtask_ids=failed_ids,
            errors=[]
        )
    except Exception as e:
        logger.error(f"Error in bulk update: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# POSTPONED TASKS ENDPOINT
# ============================================================================

@router.get(
    "/postponed",
    response_model=List[SubtaskResponse],
    summary="Get postponed subtasks",
    tags=["Subtasks"]
)
async def get_postponed_subtasks(
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get all postponed subtasks scheduled to resume soon"""
    try:
        subtasks = SubtasksCRUD.get_postponed_subtasks(db)
        return [SubtaskResponse.from_orm(s) for s in subtasks]
    except Exception as e:
        logger.error(f"Error getting postponed subtasks: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/overdue",
    response_model=List[SubtaskResponse],
    summary="Get overdue subtasks",
    tags=["Subtasks"]
)
async def get_overdue_subtasks(
    engineer_id: Optional[int] = Query(None),
    user_id: int = Depends(check_permission("view_work_orders")),
    db: Session = Depends(lambda: None)
):
    """Get all overdue subtasks"""
    try:
        subtasks = SubtasksCRUD.get_overdue_subtasks(db, engineer_id)
        return [SubtaskResponse.from_orm(s) for s in subtasks]
    except Exception as e:
        logger.error(f"Error getting overdue subtasks: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))