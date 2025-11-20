# ============================================================================
# PHASE 12: Work Order CRUD Operations
# المرحلة 12: عمليات CRUD لأوامر العمل
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, desc, func
from datetime import datetime, timedelta
from typing import List, Optional, Dict, Any
import logging

from work_order_models_phase12 import (
    Subtask, SubtaskStatusHistory, Signature, WorkOrderStateHistory,
    WorkOrderInspection, SubtaskStatus, SignatureType, VerificationMethod
)

logger = logging.getLogger(__name__)

# ============================================================================
# SUBTASKS CRUD
# ============================================================================

class SubtasksCRUD:
    """CRUD operations for Subtasks"""
    
    @staticmethod
    def create_subtask(
        db: Session,
        work_order_id: int,
        title: str,
        description: str,
        assigned_to: int,
        due_date: datetime,
        priority: str = "Medium",
        estimated_duration: Optional[int] = None,
        created_by: int = None
    ) -> Subtask:
        """Create new subtask"""
        try:
            # Generate task number
            last_task = db.query(Subtask)\
                .filter(Subtask.work_order_id == work_order_id)\
                .order_by(Subtask.id.desc())\
                .first()
            
            task_sequence = (last_task.id % 1000) + 1 if last_task else 1
            task_number = f"WO-{work_order_id}-{str(task_sequence).zfill(3)}"
            
            subtask = Subtask(
                work_order_id=work_order_id,
                task_number=task_number,
                title=title,
                description=description,
                assigned_to=assigned_to,
                due_date=due_date,
                priority=priority,
                estimated_duration=estimated_duration,
                created_by=created_by or assigned_to,
                status=SubtaskStatus.PENDING.value
            )
            
            db.add(subtask)
            db.commit()
            db.refresh(subtask)
            
            logger.info(f"Created subtask {task_number}")
            return subtask
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating subtask: {str(e)}")
            raise
    
    @staticmethod
    def update_subtask_status(
        db: Session,
        subtask_id: int,
        new_status: str,
        changed_by: int,
        reason: Optional[str] = None,
        postponement_reason: Optional[str] = None,
        postponed_until: Optional[datetime] = None,
        actual_duration: Optional[int] = None
    ) -> bool:
        """Update subtask status with history recording"""
        try:
            subtask = db.query(Subtask).filter(Subtask.id == subtask_id).first()
            if not subtask:
                raise ValueError(f"Subtask {subtask_id} not found")
            
            previous_status = subtask.status
            
            # Update subtask
            subtask.status = new_status
            subtask.updated_at = datetime.utcnow()
            
            if new_status == SubtaskStatus.COMPLETED.value:
                subtask.completed_at = datetime.utcnow()
                if actual_duration:
                    subtask.actual_duration = actual_duration
            
            if new_status == SubtaskStatus.POSTPONED.value:
                subtask.postponement_reason = postponement_reason
                subtask.postponed_until = postponed_until
            
            # Record in history
            history = SubtaskStatusHistory(
                subtask_id=subtask_id,
                previous_status=previous_status,
                new_status=new_status,
                changed_by=changed_by,
                reason=reason,
                postponement_details={
                    'reason': postponement_reason,
                    'postponed_until': postponed_until.isoformat() if postponed_until else None
                } if new_status == SubtaskStatus.POSTPONED.value else None
            )
            
            db.add(history)
            db.commit()
            
            logger.info(f"Updated subtask {subtask_id} status to {new_status}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating subtask status: {str(e)}")
            raise
    
    @staticmethod
    def get_subtask(db: Session, subtask_id: int) -> Optional[Subtask]:
        """Get subtask by ID"""
        return db.query(Subtask).filter(Subtask.id == subtask_id).first()
    
    @staticmethod
    def get_work_order_subtasks(
        db: Session,
        work_order_id: int,
        status_filter: Optional[str] = None
    ) -> List[Subtask]:
        """Get all subtasks for a work order"""
        query = db.query(Subtask).filter(Subtask.work_order_id == work_order_id)
        
        if status_filter:
            query = query.filter(Subtask.status == status_filter)
        
        return query.order_by(Subtask.due_date).all()
    
    @staticmethod
    def get_engineer_subtasks(
        db: Session,
        engineer_id: int,
        status_filter: Optional[str] = None
    ) -> List[Subtask]:
        """Get all subtasks assigned to an engineer"""
        query = db.query(Subtask).filter(Subtask.assigned_to == engineer_id)
        
        if status_filter:
            query = query.filter(Subtask.status == status_filter)
        
        return query.order_by(Subtask.due_date).all()
    
    @staticmethod
    def get_subtask_history(db: Session, subtask_id: int) -> List[SubtaskStatusHistory]:
        """Get status history for a subtask"""
        return db.query(SubtaskStatusHistory)\
            .filter(SubtaskStatusHistory.subtask_id == subtask_id)\
            .order_by(SubtaskStatusHistory.changed_at)\
            .all()
    
    @staticmethod
    def get_postponed_subtasks(db: Session) -> List[Subtask]:
        """Get all postponed subtasks"""
        return db.query(Subtask)\
            .filter(Subtask.status == SubtaskStatus.POSTPONED.value)\
            .filter(Subtask.postponed_until > datetime.utcnow())\
            .order_by(Subtask.postponed_until)\
            .all()
    
    @staticmethod
    def get_overdue_subtasks(db: Session, engineer_id: Optional[int] = None) -> List[Subtask]:
        """Get overdue subtasks"""
        query = db.query(Subtask).filter(
            and_(
                Subtask.due_date < datetime.utcnow(),
                Subtask.status.in_([
                    SubtaskStatus.PENDING.value,
                    SubtaskStatus.IN_PROGRESS.value
                ])
            )
        )
        
        if engineer_id:
            query = query.filter(Subtask.assigned_to == engineer_id)
        
        return query.order_by(Subtask.due_date).all()
    
    @staticmethod
    def delete_subtask(db: Session, subtask_id: int) -> bool:
        """Delete a subtask"""
        try:
            subtask = db.query(Subtask).filter(Subtask.id == subtask_id).first()
            if subtask:
                db.delete(subtask)
                db.commit()
                logger.info(f"Deleted subtask {subtask_id}")
                return True
            return False
        except Exception as e:
            db.rollback()
            logger.error(f"Error deleting subtask: {str(e)}")
            raise

# ============================================================================
# SIGNATURES CRUD
# ============================================================================

class SignaturesCRUD:
    """CRUD operations for Digital Signatures"""
    
    @staticmethod
    def create_signature(
        db: Session,
        work_order_id: int,
        signed_by: int,
        signer_name: str,
        signer_role: str,
        signature_type: str,
        signature_image_url: Optional[str] = None,
        signature_data: Optional[Dict[str, Any]] = None,
        device_info: Optional[Dict[str, Any]] = None,
        location_data: Optional[Dict[str, Any]] = None
    ) -> Signature:
        """Create new signature"""
        try:
            signature = Signature(
                work_order_id=work_order_id,
                signed_by=signed_by,
                signer_name=signer_name,
                signer_role=signer_role,
                signature_type=signature_type,
                signature_image_url=signature_image_url,
                signature_data=signature_data,
                signature_timestamp=datetime.utcnow(),
                device_info=device_info,
                location_data=location_data,
                is_verified=False
            )
            
            db.add(signature)
            db.commit()
            db.refresh(signature)
            
            logger.info(f"Created signature for work order {work_order_id}")
            return signature
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating signature: {str(e)}")
            raise
    
    @staticmethod
    def verify_signature(
        db: Session,
        signature_id: int,
        verification_method: str,
        verified_by: int,
        notes: Optional[str] = None
    ) -> bool:
        """Verify a signature"""
        try:
            signature = db.query(Signature).filter(Signature.id == signature_id).first()
            if not signature:
                raise ValueError(f"Signature {signature_id} not found")
            
            signature.is_verified = True
            signature.verification_method = verification_method
            signature.verified_at = datetime.utcnow()
            signature.verified_by = verified_by
            signature.notes = notes
            
            db.commit()
            
            logger.info(f"Verified signature {signature_id}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error verifying signature: {str(e)}")
            raise
    
    @staticmethod
    def get_signature(db: Session, signature_id: int) -> Optional[Signature]:
        """Get signature by ID"""
        return db.query(Signature).filter(Signature.id == signature_id).first()
    
    @staticmethod
    def get_work_order_signatures(
        db: Session,
        work_order_id: int,
        signature_type: Optional[str] = None
    ) -> List[Signature]:
        """Get all signatures for a work order"""
        query = db.query(Signature).filter(Signature.work_order_id == work_order_id)
        
        if signature_type:
            query = query.filter(Signature.signature_type == signature_type)
        
        return query.order_by(desc(Signature.created_at)).all()
    
    @staticmethod
    def get_verified_signatures(db: Session, work_order_id: int) -> List[Signature]:
        """Get verified signatures for a work order"""
        return db.query(Signature)\
            .filter(
                and_(
                    Signature.work_order_id == work_order_id,
                    Signature.is_verified == True
                )
            )\
            .all()
    
    @staticmethod
    def can_close_work_order(db: Session, work_order_id: int) -> bool:
        """Check if work order can be closed (has all required signatures)"""
        try:
            # Check supervisor/manager signature
            supervisor_sig = db.query(Signature).filter(
                and_(
                    Signature.work_order_id == work_order_id,
                    Signature.signature_type == SignatureType.COMPLETION.value,
                    Signature.is_verified == True
                )
            ).first()
            
            # Check customer signature
            customer_sig = db.query(Signature).filter(
                and_(
                    Signature.work_order_id == work_order_id,
                    Signature.signature_type == SignatureType.CUSTOMER_RECEIPT.value,
                    Signature.is_verified == True
                )
            ).first()
            
            return supervisor_sig is not None and customer_sig is not None
        except Exception as e:
            logger.error(f"Error checking if work order can close: {str(e)}")
            return False

# ============================================================================
# WORK ORDER STATE HISTORY CRUD
# ============================================================================

class WorkOrderStateHistoryCRUD:
    """CRUD operations for Work Order State History"""
    
    @staticmethod
    def record_state_change(
        db: Session,
        work_order_id: int,
        new_state: str,
        changed_by: int,
        previous_state: Optional[str] = None,
        reason: Optional[str] = None,
        updated_fields: Optional[Dict[str, Any]] = None
    ) -> WorkOrderStateHistory:
        """Record a state change in work order history"""
        try:
            history = WorkOrderStateHistory(
                work_order_id=work_order_id,
                previous_state=previous_state,
                new_state=new_state,
                changed_by=changed_by,
                reason=reason,
                updated_fields=updated_fields,
                changed_at=datetime.utcnow()
            )
            
            db.add(history)
            db.commit()
            db.refresh(history)
            
            logger.info(f"Recorded state change for work order {work_order_id}")
            return history
        except Exception as e:
            db.rollback()
            logger.error(f"Error recording state change: {str(e)}")
            raise
    
    @staticmethod
    def get_work_order_history(db: Session, work_order_id: int) -> List[WorkOrderStateHistory]:
        """Get state history for a work order"""
        return db.query(WorkOrderStateHistory)\
            .filter(WorkOrderStateHistory.work_order_id == work_order_id)\
            .order_by(WorkOrderStateHistory.changed_at)\
            .all()

# ============================================================================
# WORK ORDER INSPECTION LINK CRUD
# ============================================================================

class WorkOrderInspectionCRUD:
    """CRUD operations for linking inspections to work orders"""
    
    @staticmethod
    def link_inspection(
        db: Session,
        work_order_id: int,
        inspection_id: int,
        notes: Optional[str] = None
    ) -> WorkOrderInspection:
        """Link an inspection to a work order"""
        try:
            link = WorkOrderInspection(
                work_order_id=work_order_id,
                inspection_id=inspection_id,
                notes=notes
            )
            
            db.add(link)
            db.commit()
            db.refresh(link)
            
            logger.info(f"Linked inspection {inspection_id} to work order {work_order_id}")
            return link
        except Exception as e:
            db.rollback()
            logger.error(f"Error linking inspection: {str(e)}")
            raise
    
    @staticmethod
    def get_work_order_inspections(db: Session, work_order_id: int) -> List[WorkOrderInspection]:
        """Get all inspections linked to a work order"""
        return db.query(WorkOrderInspection)\
            .filter(WorkOrderInspection.work_order_id == work_order_id)\
            .all()
    
    @staticmethod
    def unlink_inspection(db: Session, work_order_id: int, inspection_id: int) -> bool:
        """Unlink an inspection from a work order"""
        try:
            link = db.query(WorkOrderInspection).filter(
                and_(
                    WorkOrderInspection.work_order_id == work_order_id,
                    WorkOrderInspection.inspection_id == inspection_id
                )
            ).first()
            
            if link:
                db.delete(link)
                db.commit()
                logger.info(f"Unlinked inspection {inspection_id} from work order {work_order_id}")
                return True
            return False
        except Exception as e:
            db.rollback()
            logger.error(f"Error unlinking inspection: {str(e)}")
            raise

# ============================================================================
# ANALYTICS FUNCTIONS
# ============================================================================

class WorkOrderAnalytics:
    """Analytics functions for work orders"""
    
    @staticmethod
    def get_work_order_completion_status(db: Session, work_order_id: int) -> Dict[str, Any]:
        """Get completion status for a work order"""
        try:
            subtasks = db.query(Subtask).filter(Subtask.work_order_id == work_order_id).all()
            completed = [s for s in subtasks if s.status == SubtaskStatus.COMPLETED.value]
            postponed = [s for s in subtasks if s.status == SubtaskStatus.POSTPONED.value]
            
            total = len(subtasks)
            completion_pct = (len(completed) / total * 100) if total > 0 else 0
            
            return {
                'total_subtasks': total,
                'completed_subtasks': len(completed),
                'postponed_subtasks': len(postponed),
                'completion_percentage': round(completion_pct, 2),
                'remaining_subtasks': total - len(completed)
            }
        except Exception as e:
            logger.error(f"Error getting completion status: {str(e)}")
            return {}
    
    @staticmethod
    def get_engineer_workload(db: Session, engineer_id: int) -> Dict[str, Any]:
        """Get workload summary for an engineer"""
        try:
            pending = db.query(func.count(Subtask.id))\
                .filter(and_(
                    Subtask.assigned_to == engineer_id,
                    Subtask.status == SubtaskStatus.PENDING.value
                )).scalar() or 0
            
            in_progress = db.query(func.count(Subtask.id))\
                .filter(and_(
                    Subtask.assigned_to == engineer_id,
                    Subtask.status == SubtaskStatus.IN_PROGRESS.value
                )).scalar() or 0
            
            overdue = len(SubtasksCRUD.get_overdue_subtasks(db, engineer_id))
            
            return {
                'engineer_id': engineer_id,
                'pending_tasks': pending,
                'in_progress_tasks': in_progress,
                'overdue_tasks': overdue,
                'total_active_tasks': pending + in_progress
            }
        except Exception as e:
            logger.error(f"Error getting engineer workload: {str(e)}")
            return {}