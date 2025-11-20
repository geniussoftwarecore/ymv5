# ============================================================================
# PHASE 14: Engineer Management CRUD Operations
# Database Operations for Engineer Profiles and Related Data
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, desc, func, select
from datetime import datetime, timedelta
from typing import List, Optional, Dict, Any
from engineer_models_phase14 import (
    EngineerProfile, EngineerService, EngineerRating, EngineerPerformance,
    EngineerAvailability, EngineerTaskAssignment, EngineerChangeLog,
    EngineerNotification, EngineerCertificate
)


class EngineerProfileCRUD:
    """CRUD operations for Engineer Profiles"""

    @staticmethod
    def create(db: Session, user_id: int, specialization: str, **kwargs) -> EngineerProfile:
        """Create new engineer profile"""
        engineer = EngineerProfile(
            user_id=user_id,
            specialization=specialization,
            **kwargs
        )
        db.add(engineer)
        db.commit()
        db.refresh(engineer)
        
        # Create performance record
        performance = EngineerPerformance(engineer_id=engineer.id)
        db.add(performance)
        db.commit()
        
        return engineer

    @staticmethod
    def get_by_id(db: Session, engineer_id: int) -> Optional[EngineerProfile]:
        """Get engineer by ID"""
        return db.query(EngineerProfile).filter(EngineerProfile.id == engineer_id).first()

    @staticmethod
    def get_by_user_id(db: Session, user_id: int) -> Optional[EngineerProfile]:
        """Get engineer by user ID"""
        return db.query(EngineerProfile).filter(EngineerProfile.user_id == user_id).first()

    @staticmethod
    def get_all(db: Session, skip: int = 0, limit: int = 100, is_active: bool = True) -> List[EngineerProfile]:
        """Get all engineers with pagination"""
        query = db.query(EngineerProfile)
        if is_active:
            query = query.filter(EngineerProfile.is_active == True)
        return query.offset(skip).limit(limit).all()

    @staticmethod
    def search(db: Session, specialization: str = None, expertise_level: str = None,
               is_available: bool = None, min_rating: float = None, skip: int = 0, limit: int = 100) -> List[EngineerProfile]:
        """Search engineers with filters"""
        query = db.query(EngineerProfile).filter(EngineerProfile.is_active == True)
        
        if specialization:
            query = query.filter(EngineerProfile.specialization.ilike(f"%{specialization}%"))
        if expertise_level:
            query = query.filter(EngineerProfile.expertise_level == expertise_level)
        if is_available is not None:
            query = query.filter(EngineerProfile.is_available == is_available)
        if min_rating is not None:
            query = query.filter(EngineerProfile.rating >= min_rating)
        
        return query.offset(skip).limit(limit).all()

    @staticmethod
    def update(db: Session, engineer_id: int, update_data: Dict[str, Any]) -> Optional[EngineerProfile]:
        """Update engineer profile"""
        engineer = db.query(EngineerProfile).filter(EngineerProfile.id == engineer_id).first()
        if not engineer:
            return None
        
        for key, value in update_data.items():
            if key not in ['id', 'user_id', 'created_at']:
                setattr(engineer, key, value)
        
        engineer.updated_at = datetime.utcnow()
        db.commit()
        db.refresh(engineer)
        return engineer

    @staticmethod
    def delete(db: Session, engineer_id: int) -> bool:
        """Soft delete engineer profile"""
        engineer = db.query(EngineerProfile).filter(EngineerProfile.id == engineer_id).first()
        if not engineer:
            return False
        
        engineer.is_active = False
        engineer.updated_at = datetime.utcnow()
        db.commit()
        return True

    @staticmethod
    def get_top_engineers(db: Session, limit: int = 10) -> List[EngineerProfile]:
        """Get top performing engineers"""
        return db.query(EngineerProfile)\
            .filter(EngineerProfile.is_active == True)\
            .order_by(desc(EngineerProfile.performance_score))\
            .limit(limit)\
            .all()

    @staticmethod
    def get_available_engineers(db: Session, skip: int = 0, limit: int = 100) -> List[EngineerProfile]:
        """Get available engineers"""
        return db.query(EngineerProfile)\
            .filter(and_(
                EngineerProfile.is_active == True,
                EngineerProfile.is_available == True
            ))\
            .order_by(desc(EngineerProfile.performance_score))\
            .offset(skip)\
            .limit(limit)\
            .all()


class EngineerServiceCRUD:
    """CRUD operations for Engineer Services assignments"""

    @staticmethod
    def assign_service(db: Session, engineer_id: int, service_id: int, **kwargs) -> Optional[EngineerService]:
        """Assign service to engineer"""
        existing = db.query(EngineerService).filter(
            and_(
                EngineerService.engineer_id == engineer_id,
                EngineerService.service_id == service_id
            )
        ).first()
        
        if existing:
            for key, value in kwargs.items():
                setattr(existing, key, value)
            db.commit()
            db.refresh(existing)
            return existing
        
        assignment = EngineerService(
            engineer_id=engineer_id,
            service_id=service_id,
            **kwargs
        )
        db.add(assignment)
        db.commit()
        db.refresh(assignment)
        return assignment

    @staticmethod
    def remove_service(db: Session, engineer_id: int, service_id: int) -> bool:
        """Remove service assignment"""
        assignment = db.query(EngineerService).filter(
            and_(
                EngineerService.engineer_id == engineer_id,
                EngineerService.service_id == service_id
            )
        ).first()
        
        if not assignment:
            return False
        
        db.delete(assignment)
        db.commit()
        return True

    @staticmethod
    def get_engineer_services(db: Session, engineer_id: int) -> List[EngineerService]:
        """Get all services assigned to engineer"""
        return db.query(EngineerService)\
            .filter(and_(
                EngineerService.engineer_id == engineer_id,
                EngineerService.is_active == True
            ))\
            .all()

    @staticmethod
    def get_service_engineers(db: Session, service_id: int) -> List[EngineerService]:
        """Get all engineers assigned to service"""
        return db.query(EngineerService)\
            .filter(and_(
                EngineerService.service_id == service_id,
                EngineerService.is_active == True
            ))\
            .all()

    @staticmethod
    def update_proficiency(db: Session, engineer_id: int, service_id: int,
                          proficiency_level: str, **kwargs) -> Optional[EngineerService]:
        """Update engineer's proficiency for service"""
        assignment = db.query(EngineerService).filter(
            and_(
                EngineerService.engineer_id == engineer_id,
                EngineerService.service_id == service_id
            )
        ).first()
        
        if not assignment:
            return None
        
        assignment.proficiency_level = proficiency_level
        for key, value in kwargs.items():
            if key not in ['id', 'engineer_id', 'service_id']:
                setattr(assignment, key, value)
        
        db.commit()
        db.refresh(assignment)
        return assignment


class EngineerRatingCRUD:
    """CRUD operations for Engineer Ratings"""

    @staticmethod
    def add_rating(db: Session, engineer_id: int, customer_id: int,
                   rating: float, **kwargs) -> EngineerRating:
        """Add rating for engineer"""
        rating_obj = EngineerRating(
            engineer_id=engineer_id,
            customer_id=customer_id,
            rating=rating,
            **kwargs
        )
        db.add(rating_obj)
        db.commit()
        db.refresh(rating_obj)
        
        # Update engineer rating
        EngineerRatingCRUD._update_engineer_rating(db, engineer_id)
        
        return rating_obj

    @staticmethod
    def get_engineer_ratings(db: Session, engineer_id: int, skip: int = 0, limit: int = 50) -> List[EngineerRating]:
        """Get all ratings for engineer"""
        return db.query(EngineerRating)\
            .filter(EngineerRating.engineer_id == engineer_id)\
            .order_by(desc(EngineerRating.created_at))\
            .offset(skip)\
            .limit(limit)\
            .all()

    @staticmethod
    def get_average_rating(db: Session, engineer_id: int) -> float:
        """Get average rating for engineer"""
        result = db.query(func.avg(EngineerRating.rating))\
            .filter(EngineerRating.engineer_id == engineer_id)\
            .scalar()
        return float(result) if result else 0.0

    @staticmethod
    def _update_engineer_rating(db: Session, engineer_id: int):
        """Update engineer's average rating"""
        engineer = db.query(EngineerProfile).filter(EngineerProfile.id == engineer_id).first()
        if not engineer:
            return
        
        avg_rating = EngineerRatingCRUD.get_average_rating(db, engineer_id)
        rating_count = db.query(EngineerRating).filter(EngineerRating.engineer_id == engineer_id).count()
        
        engineer.rating = avg_rating
        engineer.total_ratings = rating_count
        db.commit()


class EngineerPerformanceCRUD:
    """CRUD operations for Engineer Performance Metrics"""

    @staticmethod
    def get_performance(db: Session, engineer_id: int) -> Optional[EngineerPerformance]:
        """Get performance metrics"""
        return db.query(EngineerPerformance)\
            .filter(EngineerPerformance.engineer_id == engineer_id)\
            .first()

    @staticmethod
    def update_performance(db: Session, engineer_id: int, metrics: Dict[str, Any]) -> Optional[EngineerPerformance]:
        """Update performance metrics"""
        performance = db.query(EngineerPerformance)\
            .filter(EngineerPerformance.engineer_id == engineer_id)\
            .first()
        
        if not performance:
            performance = EngineerPerformance(engineer_id=engineer_id)
            db.add(performance)
        
        for key, value in metrics.items():
            if key not in ['id', 'engineer_id']:
                setattr(performance, key, value)
        
        performance.last_updated = datetime.utcnow()
        db.commit()
        db.refresh(performance)
        return performance

    @staticmethod
    def calculate_performance_score(db: Session, engineer_id: int) -> float:
        """Calculate overall performance score"""
        performance = db.query(EngineerPerformance)\
            .filter(EngineerPerformance.engineer_id == engineer_id)\
            .first()
        
        if not performance:
            return 0.0
        
        # Score calculation: 40% completion + 30% rating + 20% on-time + 10% quality
        completion_rate = (performance.completed_tasks / (performance.total_tasks or 1)) * 100
        rating_score = (float(performance.average_rating) / 5) * 100 if performance.average_rating else 0
        on_time_score = float(performance.on_time_completion_rate or 0)
        quality_score = float(performance.quality_score or 0)
        
        score = (
            (completion_rate * 0.4) +
            (rating_score * 0.3) +
            (on_time_score * 0.2) +
            (quality_score * 0.1)
        )
        
        return min(max(score, 0), 100)


class EngineerAvailabilityCRUD:
    """CRUD operations for Engineer Availability"""

    @staticmethod
    def set_availability(db: Session, engineer_id: int, day_of_week: str,
                        start_time, end_time, is_available: bool = True) -> EngineerAvailability:
        """Set availability for day"""
        availability = db.query(EngineerAvailability).filter(
            and_(
                EngineerAvailability.engineer_id == engineer_id,
                EngineerAvailability.day_of_week == day_of_week
            )
        ).first()
        
        if availability:
            availability.start_time = start_time
            availability.end_time = end_time
            availability.is_available = is_available
        else:
            availability = EngineerAvailability(
                engineer_id=engineer_id,
                day_of_week=day_of_week,
                start_time=start_time,
                end_time=end_time,
                is_available=is_available
            )
            db.add(availability)
        
        db.commit()
        db.refresh(availability)
        return availability

    @staticmethod
    def get_availability_schedule(db: Session, engineer_id: int) -> List[EngineerAvailability]:
        """Get full week availability schedule"""
        return db.query(EngineerAvailability)\
            .filter(EngineerAvailability.engineer_id == engineer_id)\
            .all()

    @staticmethod
    def is_available_on_day(db: Session, engineer_id: int, day_of_week: str) -> bool:
        """Check if engineer is available on specific day"""
        availability = db.query(EngineerAvailability).filter(
            and_(
                EngineerAvailability.engineer_id == engineer_id,
                EngineerAvailability.day_of_week == day_of_week
            )
        ).first()
        
        return availability.is_available if availability else False


class EngineerTaskAssignmentCRUD:
    """CRUD operations for Engineer Task Assignments"""

    @staticmethod
    def assign_task(db: Session, engineer_id: int, work_order_id: int) -> EngineerTaskAssignment:
        """Assign work order to engineer"""
        assignment = EngineerTaskAssignment(
            engineer_id=engineer_id,
            work_order_id=work_order_id
        )
        db.add(assignment)
        db.commit()
        db.refresh(assignment)
        return assignment

    @staticmethod
    def get_engineer_tasks(db: Session, engineer_id: int, status: str = None,
                          skip: int = 0, limit: int = 100) -> List[EngineerTaskAssignment]:
        """Get tasks assigned to engineer"""
        query = db.query(EngineerTaskAssignment)\
            .filter(EngineerTaskAssignment.engineer_id == engineer_id)
        
        if status:
            query = query.filter(EngineerTaskAssignment.status == status)
        
        return query.order_by(desc(EngineerTaskAssignment.assigned_at))\
            .offset(skip)\
            .limit(limit)\
            .all()

    @staticmethod
    def update_task_status(db: Session, assignment_id: int, status: str,
                          **kwargs) -> Optional[EngineerTaskAssignment]:
        """Update task assignment status"""
        assignment = db.query(EngineerTaskAssignment)\
            .filter(EngineerTaskAssignment.id == assignment_id)\
            .first()
        
        if not assignment:
            return None
        
        assignment.status = status
        
        if status == "in_progress" and not assignment.started_at:
            assignment.started_at = datetime.utcnow()
        elif status == "completed" and not assignment.completed_at:
            assignment.completed_at = datetime.utcnow()
        
        for key, value in kwargs.items():
            if key not in ['id', 'engineer_id', 'work_order_id']:
                setattr(assignment, key, value)
        
        db.commit()
        db.refresh(assignment)
        return assignment

    @staticmethod
    def get_pending_tasks(db: Session, engineer_id: int) -> List[EngineerTaskAssignment]:
        """Get pending tasks for engineer"""
        return db.query(EngineerTaskAssignment)\
            .filter(and_(
                EngineerTaskAssignment.engineer_id == engineer_id,
                EngineerTaskAssignment.status == "pending"
            ))\
            .all()

    @staticmethod
    def get_completed_tasks_count(db: Session, engineer_id: int,
                                  days: int = 30) -> int:
        """Get completed tasks count in last N days"""
        start_date = datetime.utcnow() - timedelta(days=days)
        return db.query(EngineerTaskAssignment)\
            .filter(and_(
                EngineerTaskAssignment.engineer_id == engineer_id,
                EngineerTaskAssignment.status == "completed",
                EngineerTaskAssignment.completed_at >= start_date
            ))\
            .count()


class EngineerChangeLogCRUD:
    """CRUD operations for Engineer Change Logs"""

    @staticmethod
    def log_change(db: Session, engineer_id: int, changed_by: int,
                   change_type: str, **kwargs) -> EngineerChangeLog:
        """Log engineer change"""
        log = EngineerChangeLog(
            engineer_id=engineer_id,
            changed_by=changed_by,
            change_type=change_type,
            **kwargs
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return log

    @staticmethod
    def get_change_history(db: Session, engineer_id: int, skip: int = 0, limit: int = 50) -> List[EngineerChangeLog]:
        """Get change history for engineer"""
        return db.query(EngineerChangeLog)\
            .filter(EngineerChangeLog.engineer_id == engineer_id)\
            .order_by(desc(EngineerChangeLog.created_at))\
            .offset(skip)\
            .limit(limit)\
            .all()


class EngineerNotificationCRUD:
    """CRUD operations for Engineer Notifications"""

    @staticmethod
    def create_notification(db: Session, engineer_id: int,
                           notification_type: str, title_ar: str, title_en: str,
                           message_ar: str, message_en: str, **kwargs) -> EngineerNotification:
        """Create notification"""
        notification = EngineerNotification(
            engineer_id=engineer_id,
            notification_type=notification_type,
            title_ar=title_ar,
            title_en=title_en,
            message_ar=message_ar,
            message_en=message_en,
            **kwargs
        )
        db.add(notification)
        db.commit()
        db.refresh(notification)
        return notification

    @staticmethod
    def get_unread_notifications(db: Session, engineer_id: int) -> List[EngineerNotification]:
        """Get unread notifications"""
        return db.query(EngineerNotification)\
            .filter(and_(
                EngineerNotification.engineer_id == engineer_id,
                EngineerNotification.is_read == False
            ))\
            .order_by(desc(EngineerNotification.created_at))\
            .all()

    @staticmethod
    def mark_as_read(db: Session, notification_id: int) -> Optional[EngineerNotification]:
        """Mark notification as read"""
        notification = db.query(EngineerNotification)\
            .filter(EngineerNotification.id == notification_id)\
            .first()
        
        if not notification:
            return None
        
        notification.is_read = True
        notification.read_at = datetime.utcnow()
        db.commit()
        db.refresh(notification)
        return notification


class EngineerCertificateCRUD:
    """CRUD operations for Engineer Certificates"""

    @staticmethod
    def add_certificate(db: Session, engineer_id: int,
                       certificate_name_ar: str, certificate_name_en: str,
                       issue_date, **kwargs) -> EngineerCertificate:
        """Add certificate to engineer"""
        certificate = EngineerCertificate(
            engineer_id=engineer_id,
            certificate_name_ar=certificate_name_ar,
            certificate_name_en=certificate_name_en,
            issue_date=issue_date,
            **kwargs
        )
        db.add(certificate)
        db.commit()
        db.refresh(certificate)
        return certificate

    @staticmethod
    def get_engineer_certificates(db: Session, engineer_id: int) -> List[EngineerCertificate]:
        """Get all certificates for engineer"""
        return db.query(EngineerCertificate)\
            .filter(EngineerCertificate.engineer_id == engineer_id)\
            .all()

    @staticmethod
    def verify_certificate(db: Session, certificate_id: int, verified_by: int) -> Optional[EngineerCertificate]:
        """Verify certificate"""
        certificate = db.query(EngineerCertificate)\
            .filter(EngineerCertificate.id == certificate_id)\
            .first()
        
        if not certificate:
            return None
        
        certificate.is_verified = True
        certificate.verified_by = verified_by
        certificate.verified_at = datetime.utcnow()
        db.commit()
        db.refresh(certificate)
        return certificate


# ============================================================================
# End of Phase 14: Engineer Management CRUD
# ============================================================================