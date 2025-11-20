# ============================================================================
# PHASE 18: Digital Guidance - CRUD Operations
# Database operations organized by domain (Instructions, Sessions, Executions, etc.)
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, func, desc, asc
from datetime import datetime, timedelta
from typing import List, Optional, Dict, Any
import json
import hashlib
from .guidance_models_phase18 import (
    GuidanceInstruction, GuidanceStep, GuidanceMedia, GuidanceSession,
    GuidanceStepExecution, GuidanceDigitalSignature, GuidanceAuditLog,
    GuidanceNotification, GuidanceAIRecommendation,
    GuidanceSessionStatus, GuidanceStepStatus, GuidanceNotificationEvent
)


# ============================================================================
# GUIDANCE INSTRUCTION CRUD
# ============================================================================

class GuidanceInstructionCRUD:
    """CRUD operations for guidance instructions"""
    
    @staticmethod
    def create(db: Session, data: Dict[str, Any]) -> GuidanceInstruction:
        """Create new guidance instruction"""
        instruction = GuidanceInstruction(**data)
        db.add(instruction)
        db.commit()
        db.refresh(instruction)
        return instruction
    
    @staticmethod
    def get_by_id(db: Session, instruction_id: int) -> Optional[GuidanceInstruction]:
        """Get instruction by ID with all relationships"""
        return db.query(GuidanceInstruction).filter(
            GuidanceInstruction.id == instruction_id
        ).first()
    
    @staticmethod
    def get_by_work_order(db: Session, work_order_id: int, skip: int = 0, limit: int = 10) -> List[GuidanceInstruction]:
        """Get all guidance for a work order"""
        return db.query(GuidanceInstruction).filter(
            and_(
                GuidanceInstruction.work_order_id == work_order_id,
                GuidanceInstruction.is_active == True
            )
        ).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_by_inspection(db: Session, inspection_id: int, skip: int = 0, limit: int = 10) -> List[GuidanceInstruction]:
        """Get all guidance for an inspection"""
        return db.query(GuidanceInstruction).filter(
            and_(
                GuidanceInstruction.inspection_id == inspection_id,
                GuidanceInstruction.is_active == True
            )
        ).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_by_priority(db: Session, priority: str, skip: int = 0, limit: int = 20) -> List[GuidanceInstruction]:
        """Get guidance by priority level"""
        return db.query(GuidanceInstruction).filter(
            and_(
                GuidanceInstruction.priority == priority,
                GuidanceInstruction.is_active == True
            )
        ).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_ai_generated(db: Session, skip: int = 0, limit: int = 20) -> List[GuidanceInstruction]:
        """Get AI-generated guidance"""
        return db.query(GuidanceInstruction).filter(
            GuidanceInstruction.instruction_type == "ai_generated"
        ).order_by(desc(GuidanceInstruction.ai_confidence)).offset(skip).limit(limit).all()
    
    @staticmethod
    def update(db: Session, instruction_id: int, data: Dict[str, Any]) -> Optional[GuidanceInstruction]:
        """Update guidance instruction"""
        instruction = db.query(GuidanceInstruction).filter(
            GuidanceInstruction.id == instruction_id
        ).first()
        if instruction:
            for key, value in data.items():
                setattr(instruction, key, value)
            instruction.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(instruction)
        return instruction
    
    @staticmethod
    def archive(db: Session, instruction_id: int) -> Optional[GuidanceInstruction]:
        """Archive guidance instruction"""
        instruction = db.query(GuidanceInstruction).filter(
            GuidanceInstruction.id == instruction_id
        ).first()
        if instruction:
            instruction.archived_at = datetime.utcnow()
            instruction.is_active = False
            db.commit()
            db.refresh(instruction)
        return instruction
    
    @staticmethod
    def search(db: Session, query: str, skip: int = 0, limit: int = 20) -> List[GuidanceInstruction]:
        """Search guidance by title or description"""
        return db.query(GuidanceInstruction).filter(
            and_(
                or_(
                    GuidanceInstruction.title.ilike(f"%{query}%"),
                    GuidanceInstruction.description.ilike(f"%{query}%")
                ),
                GuidanceInstruction.is_active == True
            )
        ).offset(skip).limit(limit).all()


# ============================================================================
# GUIDANCE SESSION CRUD
# ============================================================================

class GuidanceSessionCRUD:
    """CRUD operations for guidance sessions"""
    
    @staticmethod
    def create(db: Session, guidance_id: int, assigned_to_id: int, assigned_by_id: int,
               work_order_id: Optional[int] = None, inspection_id: Optional[int] = None) -> GuidanceSession:
        """Create new guidance session"""
        # Count total steps
        total_steps = db.query(func.count(GuidanceStep.id)).filter(
            GuidanceStep.guidance_id == guidance_id
        ).scalar()
        
        session = GuidanceSession(
            guidance_id=guidance_id,
            assigned_to_id=assigned_to_id,
            assigned_by_id=assigned_by_id,
            work_order_id=work_order_id,
            inspection_id=inspection_id,
            total_steps=total_steps
        )
        db.add(session)
        db.commit()
        db.refresh(session)
        return session
    
    @staticmethod
    def get_by_id(db: Session, session_id: int) -> Optional[GuidanceSession]:
        """Get session by ID"""
        return db.query(GuidanceSession).filter(
            GuidanceSession.id == session_id
        ).first()
    
    @staticmethod
    def get_by_user(db: Session, user_id: int, status: Optional[str] = None, skip: int = 0, limit: int = 20) -> List[GuidanceSession]:
        """Get all sessions assigned to user"""
        query = db.query(GuidanceSession).filter(
            GuidanceSession.assigned_to_id == user_id
        )
        if status:
            query = query.filter(GuidanceSession.session_status == status)
        return query.order_by(desc(GuidanceSession.created_at)).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_active_sessions(db: Session, user_id: int, skip: int = 0, limit: int = 20) -> List[GuidanceSession]:
        """Get active sessions for user"""
        return db.query(GuidanceSession).filter(
            and_(
                GuidanceSession.assigned_to_id == user_id,
                GuidanceSession.session_status == GuidanceSessionStatus.ACTIVE
            )
        ).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_overdue_sessions(db: Session, skip: int = 0, limit: int = 20) -> List[GuidanceSession]:
        """Get overdue sessions"""
        return db.query(GuidanceSession).filter(
            and_(
                GuidanceSession.is_overdue == True,
                GuidanceSession.session_status == GuidanceSessionStatus.ACTIVE
            )
        ).offset(skip).limit(limit).all()
    
    @staticmethod
    def update_progress(db: Session, session_id: int) -> Optional[GuidanceSession]:
        """Update session progress automatically"""
        session = db.query(GuidanceSession).filter(
            GuidanceSession.id == session_id
        ).first()
        
        if session:
            # Count step statuses
            completed = db.query(func.count(GuidanceStepExecution.id)).filter(
                and_(
                    GuidanceStepExecution.session_id == session_id,
                    GuidanceStepExecution.execution_status == GuidanceStepStatus.COMPLETED
                )
            ).scalar()
            
            skipped = db.query(func.count(GuidanceStepExecution.id)).filter(
                and_(
                    GuidanceStepExecution.session_id == session_id,
                    GuidanceStepExecution.execution_status == GuidanceStepStatus.SKIPPED
                )
            ).scalar()
            
            failed = db.query(func.count(GuidanceStepExecution.id)).filter(
                and_(
                    GuidanceStepExecution.session_id == session_id,
                    GuidanceStepExecution.execution_status == GuidanceStepStatus.FAILED
                )
            ).scalar()
            
            session.completed_steps = completed
            session.skipped_steps = skipped
            session.failed_steps = failed
            
            if session.total_steps > 0:
                session.completion_percentage = int((completed / session.total_steps) * 100)
            
            # Check if session is complete
            if session.completed_steps + session.skipped_steps == session.total_steps:
                session.session_status = GuidanceSessionStatus.COMPLETED
                session.completed_at = datetime.utcnow()
            
            session.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(session)
        
        return session
    
    @staticmethod
    def mark_overdue(db: Session, session_id: int) -> Optional[GuidanceSession]:
        """Mark session as overdue"""
        session = db.query(GuidanceSession).filter(
            GuidanceSession.id == session_id
        ).first()
        if session:
            session.is_overdue = True
            db.commit()
            db.refresh(session)
        return session
    
    @staticmethod
    def complete(db: Session, session_id: int) -> Optional[GuidanceSession]:
        """Complete guidance session"""
        session = db.query(GuidanceSession).filter(
            GuidanceSession.id == session_id
        ).first()
        if session:
            session.session_status = GuidanceSessionStatus.COMPLETED
            session.completed_at = datetime.utcnow()
            db.commit()
            db.refresh(session)
        return session


# ============================================================================
# GUIDANCE STEP EXECUTION CRUD
# ============================================================================

class GuidanceStepExecutionCRUD:
    """CRUD operations for step executions"""
    
    @staticmethod
    def create(db: Session, session_id: int, step_id: int) -> GuidanceStepExecution:
        """Create step execution"""
        execution = GuidanceStepExecution(
            session_id=session_id,
            step_id=step_id,
            execution_status=GuidanceStepStatus.PENDING
        )
        db.add(execution)
        db.commit()
        db.refresh(execution)
        return execution
    
    @staticmethod
    def get_by_session(db: Session, session_id: int) -> List[GuidanceStepExecution]:
        """Get all step executions in session"""
        return db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.session_id == session_id
        ).order_by(GuidanceStepExecution.id).all()
    
    @staticmethod
    def start_step(db: Session, execution_id: int, user_id: int) -> Optional[GuidanceStepExecution]:
        """Start executing a step"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.execution_status = GuidanceStepStatus.IN_PROGRESS
            execution.started_at = datetime.utcnow()
            execution.executed_by_id = user_id
            execution.execution_attempt_count += 1
            db.commit()
            db.refresh(execution)
        
        return execution
    
    @staticmethod
    def complete_step(db: Session, execution_id: int, comment: Optional[str] = None,
                     evidence_photo: Optional[str] = None, evidence_video: Optional[str] = None) -> Optional[GuidanceStepExecution]:
        """Complete a step execution"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.execution_status = GuidanceStepStatus.COMPLETED
            execution.completed_at = datetime.utcnow()
            execution.user_comment = comment
            execution.evidence_photo_url = evidence_photo
            execution.evidence_video_url = evidence_video
            
            if execution.started_at:
                duration = (execution.completed_at - execution.started_at).total_seconds() / 60
                execution.actual_duration_minutes = int(duration)
            
            db.commit()
            db.refresh(execution)
        
        return execution
    
    @staticmethod
    def fail_step(db: Session, execution_id: int, reason: str) -> Optional[GuidanceStepExecution]:
        """Mark step as failed"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.execution_status = GuidanceStepStatus.FAILED
            execution.completed_at = datetime.utcnow()
            execution.user_comment = f"Failed: {reason}"
            db.commit()
            db.refresh(execution)
        
        return execution
    
    @staticmethod
    def skip_step(db: Session, execution_id: int, reason: str) -> Optional[GuidanceStepExecution]:
        """Skip a step"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.execution_status = GuidanceStepStatus.SKIPPED
            execution.completed_at = datetime.utcnow()
            execution.user_comment = f"Skipped: {reason}"
            db.commit()
            db.refresh(execution)
        
        return execution
    
    @staticmethod
    def validate_step(db: Session, execution_id: int, validator_id: int, validation_notes: str) -> Optional[GuidanceStepExecution]:
        """Validate step completion (by supervisor)"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.validated_by_id = validator_id
            execution.validation_notes = validation_notes
            execution.validation_timestamp = datetime.utcnow()
            db.commit()
            db.refresh(execution)
        
        return execution
    
    @staticmethod
    def mark_overdue(db: Session, execution_id: int) -> Optional[GuidanceStepExecution]:
        """Mark step execution as overdue"""
        execution = db.query(GuidanceStepExecution).filter(
            GuidanceStepExecution.id == execution_id
        ).first()
        
        if execution:
            execution.is_overdue = True
            execution.overdue_since = datetime.utcnow()
            db.commit()
            db.refresh(execution)
        
        return execution


# ============================================================================
# GUIDANCE MEDIA CRUD
# ============================================================================

class GuidanceMediaCRUD:
    """CRUD operations for guidance media"""
    
    @staticmethod
    def create(db: Session, data: Dict[str, Any]) -> GuidanceMedia:
        """Add media to guidance"""
        media = GuidanceMedia(**data)
        db.add(media)
        db.commit()
        db.refresh(media)
        return media
    
    @staticmethod
    def get_by_guidance(db: Session, guidance_id: int) -> List[GuidanceMedia]:
        """Get all media for guidance"""
        return db.query(GuidanceMedia).filter(
            GuidanceMedia.guidance_id == guidance_id
        ).order_by(GuidanceMedia.display_order).all()
    
    @staticmethod
    def get_by_step(db: Session, step_id: int) -> List[GuidanceMedia]:
        """Get all media for step"""
        return db.query(GuidanceMedia).filter(
            GuidanceMedia.step_id == step_id
        ).order_by(GuidanceMedia.display_order).all()
    
    @staticmethod
    def delete(db: Session, media_id: int) -> bool:
        """Delete media"""
        media = db.query(GuidanceMedia).filter(
            GuidanceMedia.id == media_id
        ).first()
        if media:
            db.delete(media)
            db.commit()
            return True
        return False


# ============================================================================
# DIGITAL SIGNATURE CRUD
# ============================================================================

class GuidanceSignatureCRUD:
    """CRUD operations for digital signatures"""
    
    @staticmethod
    def create_signature(db: Session, session_id: int, step_execution_id: Optional[int],
                        signer_id: int, signer_name: str, signer_role: str, signer_email: str,
                        signature_hash: str, signed_content_hash: str) -> GuidanceDigitalSignature:
        """Create digital signature"""
        signature = GuidanceDigitalSignature(
            session_id=session_id,
            step_execution_id=step_execution_id,
            signer_id=signer_id,
            signer_name=signer_name,
            signer_role=signer_role,
            signer_email=signer_email,
            signature_type="token_based",
            signature_hash=signature_hash,
            signed_content_hash=signed_content_hash,
            is_verified=True,
            verification_timestamp=datetime.utcnow()
        )
        db.add(signature)
        db.commit()
        db.refresh(signature)
        return signature
    
    @staticmethod
    def get_session_signatures(db: Session, session_id: int) -> List[GuidanceDigitalSignature]:
        """Get all signatures for session"""
        return db.query(GuidanceDigitalSignature).filter(
            GuidanceDigitalSignature.session_id == session_id
        ).all()


# ============================================================================
# AUDIT LOG CRUD
# ============================================================================

class GuidanceAuditLogCRUD:
    """CRUD operations for audit logs"""
    
    @staticmethod
    def log_event(db: Session, session_id: Optional[int], step_execution_id: Optional[int],
                 guidance_id: Optional[int], user_id: int, user_name: str, user_role: str,
                 event_type: str, event_action: str, old_value: Optional[Dict],
                 new_value: Optional[Dict], endpoint: Optional[str] = None) -> GuidanceAuditLog:
        """Log an event"""
        change_summary = ""
        if old_value and new_value:
            changes = []
            for key in new_value:
                if old_value.get(key) != new_value.get(key):
                    changes.append(f"{key}: {old_value.get(key)} → {new_value.get(key)}")
            change_summary = "; ".join(changes)
        
        log_entry = GuidanceAuditLog(
            session_id=session_id,
            step_execution_id=step_execution_id,
            guidance_id=guidance_id,
            user_id=user_id,
            user_name=user_name,
            user_role=user_role,
            event_type=event_type,
            event_action=event_action,
            old_value=old_value,
            new_value=new_value,
            change_summary=change_summary,
            endpoint=endpoint
        )
        db.add(log_entry)
        db.commit()
        db.refresh(log_entry)
        return log_entry
    
    @staticmethod
    def get_session_logs(db: Session, session_id: int, skip: int = 0, limit: int = 50) -> List[GuidanceAuditLog]:
        """Get audit logs for session"""
        return db.query(GuidanceAuditLog).filter(
            GuidanceAuditLog.session_id == session_id
        ).order_by(desc(GuidanceAuditLog.created_at)).offset(skip).limit(limit).all()


# ============================================================================
# NOTIFICATION CRUD
# ============================================================================

class GuidanceNotificationCRUD:
    """CRUD operations for notifications"""
    
    @staticmethod
    def create(db: Session, recipient_id: int, notifier_id: Optional[int],
              event_type: GuidanceNotificationEvent, title: str, message: str,
              title_ar: str, message_ar: str, session_id: Optional[int] = None,
              guidance_id: Optional[int] = None, step_execution_id: Optional[int] = None,
              action_url: Optional[str] = None) -> GuidanceNotification:
        """Create notification"""
        notification = GuidanceNotification(
            recipient_id=recipient_id,
            notifier_id=notifier_id,
            event_type=event_type,
            title=title,
            message=message,
            title_ar=title_ar,
            message_ar=message_ar,
            session_id=session_id,
            guidance_id=guidance_id,
            step_execution_id=step_execution_id,
            action_url=action_url,
            delivery_method="in_app",
            delivery_status="sent"
        )
        db.add(notification)
        db.commit()
        db.refresh(notification)
        return notification
    
    @staticmethod
    def get_unread(db: Session, user_id: int, skip: int = 0, limit: int = 20) -> List[GuidanceNotification]:
        """Get unread notifications"""
        return db.query(GuidanceNotification).filter(
            and_(
                GuidanceNotification.recipient_id == user_id,
                GuidanceNotification.is_read == False
            )
        ).order_by(desc(GuidanceNotification.created_at)).offset(skip).limit(limit).all()
    
    @staticmethod
    def mark_as_read(db: Session, notification_id: int) -> Optional[GuidanceNotification]:
        """Mark notification as read"""
        notification = db.query(GuidanceNotification).filter(
            GuidanceNotification.id == notification_id
        ).first()
        if notification:
            notification.is_read = True
            notification.read_at = datetime.utcnow()
            db.commit()
            db.refresh(notification)
        return notification


# ============================================================================
# END OF CRUD OPERATIONS
# ============================================================================