# ============================================================================
# PHASE 16: SUPERVISOR MANAGEMENT CRUD OPERATIONS
# Database operations for supervisor management
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import desc, and_, or_, func
from datetime import datetime, timedelta, date
from typing import List, Optional, Dict, Any
from supervisor_models_phase16 import (
    SupervisorProfile,
    SupervisorAssignment,
    SupervisorTaskAssignment,
    SupervisorPerformanceMetrics,
    SupervisorAuditLog,
    SupervisorQualification,
    SupervisorApproval,
    SupervisorActivityLog,
    SupervisorStatus,
    TaskStatus,
    ApprovalStatus,
    ActivityType,
)

# ============================================================================
# SUPERVISOR PROFILE CRUD
# ============================================================================

class SupervisorProfileCRUD:
    """CRUD operations for supervisor profiles"""
    
    @staticmethod
    def create_supervisor(db: Session, user_id: int, phone: str, department: str = None, **kwargs) -> SupervisorProfile:
        """Create new supervisor profile"""
        supervisor = SupervisorProfile(
            user_id=user_id,
            phone=phone,
            department=department,
            **kwargs
        )
        db.add(supervisor)
        db.commit()
        db.refresh(supervisor)
        return supervisor
    
    @staticmethod
    def get_supervisor(db: Session, supervisor_id: int) -> Optional[SupervisorProfile]:
        """Get supervisor by ID"""
        return db.query(SupervisorProfile).filter(
            SupervisorProfile.id == supervisor_id
        ).first()
    
    @staticmethod
    def get_supervisor_by_user(db: Session, user_id: int) -> Optional[SupervisorProfile]:
        """Get supervisor by user ID"""
        return db.query(SupervisorProfile).filter(
            SupervisorProfile.user_id == user_id
        ).first()
    
    @staticmethod
    def get_all_supervisors(db: Session, skip: int = 0, limit: int = 100, status: str = None) -> List[SupervisorProfile]:
        """Get all supervisors with optional filtering"""
        query = db.query(SupervisorProfile)
        
        if status:
            query = query.filter(SupervisorProfile.status == status)
        
        return query.offset(skip).limit(limit).all()
    
    @staticmethod
    def update_supervisor(db: Session, supervisor_id: int, **kwargs) -> SupervisorProfile:
        """Update supervisor profile"""
        supervisor = db.query(SupervisorProfile).filter(
            SupervisorProfile.id == supervisor_id
        ).first()
        
        if supervisor:
            for key, value in kwargs.items():
                if hasattr(supervisor, key):
                    setattr(supervisor, key, value)
            
            supervisor.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(supervisor)
        
        return supervisor
    
    @staticmethod
    def update_last_activity(db: Session, supervisor_id: int) -> None:
        """Update last activity timestamp"""
        supervisor = db.query(SupervisorProfile).filter(
            SupervisorProfile.id == supervisor_id
        ).first()
        
        if supervisor:
            supervisor.last_activity_at = datetime.utcnow()
            db.commit()
    
    @staticmethod
    def suspend_supervisor(db: Session, supervisor_id: int) -> SupervisorProfile:
        """Suspend supervisor account"""
        return SupervisorProfileCRUD.update_supervisor(
            db, supervisor_id,
            status=SupervisorStatus.suspended
        )
    
    @staticmethod
    def activate_supervisor(db: Session, supervisor_id: int) -> SupervisorProfile:
        """Activate supervisor account"""
        return SupervisorProfileCRUD.update_supervisor(
            db, supervisor_id,
            status=SupervisorStatus.active
        )
    
    @staticmethod
    def delete_supervisor(db: Session, supervisor_id: int) -> bool:
        """Delete supervisor (soft delete)"""
        supervisor = db.query(SupervisorProfile).filter(
            SupervisorProfile.id == supervisor_id
        ).first()
        
        if supervisor:
            supervisor.status = SupervisorStatus.inactive
            supervisor.updated_at = datetime.utcnow()
            db.commit()
            return True
        
        return False


# ============================================================================
# SUPERVISOR ASSIGNMENTS CRUD
# ============================================================================

class SupervisorAssignmentCRUD:
    """CRUD operations for supervisor assignments"""
    
    @staticmethod
    def create_assignment(
        db: Session,
        supervisor_id: int,
        engineer_id: int,
        assignment_type: str,
        description: str = None,
        assigned_by: int = None
    ) -> SupervisorAssignment:
        """Create new supervisor assignment"""
        assignment = SupervisorAssignment(
            supervisor_id=supervisor_id,
            engineer_id=engineer_id,
            assignment_type=assignment_type,
            description=description,
            assigned_by=assigned_by
        )
        db.add(assignment)
        db.commit()
        db.refresh(assignment)
        return assignment
    
    @staticmethod
    def get_supervisor_team(db: Session, supervisor_id: int) -> List[SupervisorAssignment]:
        """Get all engineers assigned to supervisor"""
        return db.query(SupervisorAssignment).filter(
            and_(
                SupervisorAssignment.supervisor_id == supervisor_id,
                SupervisorAssignment.is_active == True
            )
        ).all()
    
    @staticmethod
    def get_engineer_supervisors(db: Session, engineer_id: int) -> List[SupervisorAssignment]:
        """Get all supervisors for an engineer"""
        return db.query(SupervisorAssignment).filter(
            and_(
                SupervisorAssignment.engineer_id == engineer_id,
                SupervisorAssignment.is_active == True
            )
        ).all()
    
    @staticmethod
    def end_assignment(db: Session, assignment_id: int) -> SupervisorAssignment:
        """End supervisor assignment"""
        assignment = db.query(SupervisorAssignment).filter(
            SupervisorAssignment.id == assignment_id
        ).first()
        
        if assignment:
            assignment.is_active = False
            assignment.ended_at = datetime.utcnow()
            db.commit()
            db.refresh(assignment)
        
        return assignment
    
    @staticmethod
    def get_team_size(db: Session, supervisor_id: int) -> int:
        """Get team size for supervisor"""
        return db.query(func.count(SupervisorAssignment.id)).filter(
            and_(
                SupervisorAssignment.supervisor_id == supervisor_id,
                SupervisorAssignment.is_active == True
            )
        ).scalar() or 0


# ============================================================================
# SUPERVISOR TASK ASSIGNMENTS CRUD
# ============================================================================

class SupervisorTaskAssignmentCRUD:
    """CRUD operations for supervisor task assignments"""
    
    @staticmethod
    def create_task_assignment(
        db: Session,
        supervisor_id: int,
        work_order_id: int,
        task_type: str,
        inspection_id: int = None,
        notes: str = None
    ) -> SupervisorTaskAssignment:
        """Create new task assignment"""
        task = SupervisorTaskAssignment(
            supervisor_id=supervisor_id,
            work_order_id=work_order_id,
            inspection_id=inspection_id,
            task_type=task_type,
            notes=notes
        )
        db.add(task)
        db.commit()
        db.refresh(task)
        return task
    
    @staticmethod
    def get_supervisor_tasks(
        db: Session,
        supervisor_id: int,
        status: str = None,
        task_type: str = None
    ) -> List[SupervisorTaskAssignment]:
        """Get supervisor tasks"""
        query = db.query(SupervisorTaskAssignment).filter(
            SupervisorTaskAssignment.supervisor_id == supervisor_id
        )
        
        if status:
            query = query.filter(SupervisorTaskAssignment.status == status)
        
        if task_type:
            query = query.filter(SupervisorTaskAssignment.task_type == task_type)
        
        return query.order_by(desc(SupervisorTaskAssignment.created_at)).all()
    
    @staticmethod
    def get_pending_tasks(db: Session, supervisor_id: int) -> List[SupervisorTaskAssignment]:
        """Get pending tasks for supervisor"""
        return db.query(SupervisorTaskAssignment).filter(
            and_(
                SupervisorTaskAssignment.supervisor_id == supervisor_id,
                SupervisorTaskAssignment.status.in_([TaskStatus.pending, TaskStatus.in_progress])
            )
        ).order_by(desc(SupervisorTaskAssignment.created_at)).all()
    
    @staticmethod
    def update_task_status(
        db: Session,
        task_id: int,
        status: str,
        completed_by: int = None,
        rejection_reason: str = None,
        signature: str = None
    ) -> SupervisorTaskAssignment:
        """Update task status"""
        task = db.query(SupervisorTaskAssignment).filter(
            SupervisorTaskAssignment.id == task_id
        ).first()
        
        if task:
            task.status = status
            if status == TaskStatus.completed:
                task.completed_at = datetime.utcnow()
                task.completed_by = completed_by
            if rejection_reason:
                task.rejection_reason = rejection_reason
            if signature:
                task.signature_base64 = signature
                task.signed_at = datetime.utcnow()
            
            task.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(task)
        
        return task
    
    @staticmethod
    def get_task_count(db: Session, supervisor_id: int, status: str = None) -> int:
        """Get task count"""
        query = db.query(func.count(SupervisorTaskAssignment.id)).filter(
            SupervisorTaskAssignment.supervisor_id == supervisor_id
        )
        
        if status:
            query = query.filter(SupervisorTaskAssignment.status == status)
        
        return query.scalar() or 0


# ============================================================================
# SUPERVISOR PERFORMANCE METRICS CRUD
# ============================================================================

class SupervisorPerformanceMetricsCRUD:
    """CRUD operations for performance metrics"""
    
    @staticmethod
    def get_daily_metrics(db: Session, supervisor_id: int, metric_date: date = None) -> Optional[SupervisorPerformanceMetrics]:
        """Get daily metrics"""
        if not metric_date:
            metric_date = date.today()
        
        return db.query(SupervisorPerformanceMetrics).filter(
            and_(
                SupervisorPerformanceMetrics.supervisor_id == supervisor_id,
                SupervisorPerformanceMetrics.metric_date == metric_date
            )
        ).first()
    
    @staticmethod
    def get_monthly_metrics(
        db: Session,
        supervisor_id: int,
        year: int,
        month: int
    ) -> List[SupervisorPerformanceMetrics]:
        """Get monthly metrics"""
        return db.query(SupervisorPerformanceMetrics).filter(
            and_(
                SupervisorPerformanceMetrics.supervisor_id == supervisor_id,
                func.extract('year', SupervisorPerformanceMetrics.metric_date) == year,
                func.extract('month', SupervisorPerformanceMetrics.metric_date) == month
            )
        ).order_by(SupervisorPerformanceMetrics.metric_date).all()
    
    @staticmethod
    def update_metrics(
        db: Session,
        supervisor_id: int,
        metric_date: date = None,
        **kwargs
    ) -> SupervisorPerformanceMetrics:
        """Update or create metrics"""
        if not metric_date:
            metric_date = date.today()
        
        metrics = db.query(SupervisorPerformanceMetrics).filter(
            and_(
                SupervisorPerformanceMetrics.supervisor_id == supervisor_id,
                SupervisorPerformanceMetrics.metric_date == metric_date
            )
        ).first()
        
        if not metrics:
            metrics = SupervisorPerformanceMetrics(
                supervisor_id=supervisor_id,
                metric_date=metric_date
            )
            db.add(metrics)
        
        for key, value in kwargs.items():
            if hasattr(metrics, key):
                setattr(metrics, key, value)
        
        metrics.updated_at = datetime.utcnow()
        db.commit()
        db.refresh(metrics)
        return metrics


# ============================================================================
# SUPERVISOR AUDIT LOG CRUD
# ============================================================================

class SupervisorAuditLogCRUD:
    """CRUD operations for audit logs"""
    
    @staticmethod
    def log_action(
        db: Session,
        supervisor_id: int,
        action_type: str,
        resource_type: str,
        resource_id: int = None,
        old_values: Dict = None,
        new_values: Dict = None,
        performed_by: int = None,
        ip_address: str = None
    ) -> SupervisorAuditLog:
        """Log supervisor action"""
        log = SupervisorAuditLog(
            supervisor_id=supervisor_id,
            action_type=action_type,
            resource_type=resource_type,
            resource_id=resource_id,
            old_values=old_values,
            new_values=new_values,
            performed_by=performed_by,
            ip_address=ip_address
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return log
    
    @staticmethod
    def get_audit_logs(
        db: Session,
        supervisor_id: int,
        action_type: str = None,
        days: int = 30
    ) -> List[SupervisorAuditLog]:
        """Get audit logs for supervisor"""
        start_date = datetime.utcnow() - timedelta(days=days)
        
        query = db.query(SupervisorAuditLog).filter(
            and_(
                SupervisorAuditLog.supervisor_id == supervisor_id,
                SupervisorAuditLog.created_at >= start_date
            )
        )
        
        if action_type:
            query = query.filter(SupervisorAuditLog.action_type == action_type)
        
        return query.order_by(desc(SupervisorAuditLog.created_at)).all()


# ============================================================================
# SUPERVISOR APPROVALS CRUD
# ============================================================================

class SupervisorApprovalsCRUD:
    """CRUD operations for supervisor approvals"""
    
    @staticmethod
    def create_approval(
        db: Session,
        supervisor_id: int,
        approval_type: str,
        work_order_id: int = None,
        inspection_id: int = None,
        comments: str = None
    ) -> SupervisorApproval:
        """Create new approval request"""
        approval = SupervisorApproval(
            supervisor_id=supervisor_id,
            approval_type=approval_type,
            work_order_id=work_order_id,
            inspection_id=inspection_id,
            comments=comments
        )
        db.add(approval)
        db.commit()
        db.refresh(approval)
        return approval
    
    @staticmethod
    def get_pending_approvals(db: Session, supervisor_id: int) -> List[SupervisorApproval]:
        """Get pending approvals"""
        return db.query(SupervisorApproval).filter(
            and_(
                SupervisorApproval.supervisor_id == supervisor_id,
                SupervisorApproval.status == ApprovalStatus.pending
            )
        ).order_by(desc(SupervisorApproval.created_at)).all()
    
    @staticmethod
    def approve_request(
        db: Session,
        approval_id: int,
        signature: str = None,
        comments: str = None
    ) -> SupervisorApproval:
        """Approve request"""
        approval = db.query(SupervisorApproval).filter(
            SupervisorApproval.id == approval_id
        ).first()
        
        if approval:
            approval.status = ApprovalStatus.approved
            approval.approved_at = datetime.utcnow()
            if signature:
                approval.signature_base64 = signature
                approval.signature_timestamp = datetime.utcnow()
            if comments:
                approval.comments = comments
            
            db.commit()
            db.refresh(approval)
        
        return approval
    
    @staticmethod
    def reject_request(
        db: Session,
        approval_id: int,
        rejection_reason: str = None
    ) -> SupervisorApproval:
        """Reject request"""
        approval = db.query(SupervisorApproval).filter(
            SupervisorApproval.id == approval_id
        ).first()
        
        if approval:
            approval.status = ApprovalStatus.rejected
            if rejection_reason:
                approval.rejection_reason = rejection_reason
            
            db.commit()
            db.refresh(approval)
        
        return approval


# ============================================================================
# SUPERVISOR ACTIVITY LOG CRUD
# ============================================================================

class SupervisorActivityLogCRUD:
    """CRUD operations for activity logs"""
    
    @staticmethod
    def log_activity(
        db: Session,
        supervisor_id: int,
        activity_type: str,
        description: str = None,
        related_user_id: int = None,
        related_work_order_id: int = None,
        related_inspection_id: int = None,
        ip_address: str = None
    ) -> SupervisorActivityLog:
        """Log activity"""
        activity = SupervisorActivityLog(
            supervisor_id=supervisor_id,
            activity_type=activity_type,
            activity_description=description,
            related_user_id=related_user_id,
            related_work_order_id=related_work_order_id,
            related_inspection_id=related_inspection_id,
            ip_address=ip_address
        )
        db.add(activity)
        db.commit()
        db.refresh(activity)
        return activity
    
    @staticmethod
    def get_recent_activities(
        db: Session,
        supervisor_id: int,
        limit: int = 20
    ) -> List[SupervisorActivityLog]:
        """Get recent activities"""
        return db.query(SupervisorActivityLog).filter(
            SupervisorActivityLog.supervisor_id == supervisor_id
        ).order_by(desc(SupervisorActivityLog.created_at)).limit(limit).all()