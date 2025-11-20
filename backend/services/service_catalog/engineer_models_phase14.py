# ============================================================================
# PHASE 14: Engineer Management Models
# SQLAlchemy ORM Models for Engineer Profiles and Related Tables
# ============================================================================

from sqlalchemy import (
    Column, Integer, String, Float, Boolean, DateTime, Text, ForeignKey,
    Numeric, Table, Index, CheckConstraint, UniqueConstraint, JSON, Time,
    Date
)
from sqlalchemy.orm import relationship
from sqlalchemy.ext.hybrid import hybrid_property
from datetime import datetime, timedelta
from enum import Enum
import json


# ============================================================================
# ENUMS
# ============================================================================

class ExpertiseLevelEnum(str, Enum):
    """Engineer expertise levels"""
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class ProficiencyLevelEnum(str, Enum):
    """Service proficiency levels"""
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class TaskStatusEnum(str, Enum):
    """Task assignment statuses"""
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class NotificationTypeEnum(str, Enum):
    """Notification types for engineers"""
    NEW_ASSIGNMENT = "new_assignment"
    RATING_RECEIVED = "rating_received"
    PERFORMANCE_ALERT = "performance_alert"
    SYSTEM_MESSAGE = "system_message"
    TASK_UPDATE = "task_update"


class NotificationSeverityEnum(str, Enum):
    """Notification severity levels"""
    INFO = "info"
    WARNING = "warning"
    CRITICAL = "critical"


class ChangeTypeEnum(str, Enum):
    """Change log types"""
    CREATE = "create"
    UPDATE = "update"
    DELETE = "delete"
    STATUS_CHANGE = "status_change"


# ============================================================================
# MODELS
# ============================================================================

class EngineerProfile:
    """
    ORM Model for Engineer Profiles
    Extends user information with engineer-specific data
    """
    __tablename__ = "engineer_profiles"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False, index=True)
    specialization = Column(Text, nullable=False, index=True)
    expertise_level = Column(String(20), default="intermediate", index=True)
    certification_number = Column(String(100), nullable=True)
    certification_expiry = Column(DateTime, nullable=True)
    experience_years = Column(Integer, default=0)
    profile_picture_url = Column(Text, nullable=True)
    profile_picture_base64 = Column(Text, nullable=True)
    bio_ar = Column(Text, nullable=True)
    bio_en = Column(Text, nullable=True)
    rating = Column(Numeric(3, 2), default=0.00)
    total_ratings = Column(Integer, default=0)
    total_tasks_completed = Column(Integer, default=0)
    is_available = Column(Boolean, default=True, index=True)
    availability_hours = Column(JSON, default=lambda: {"from": "08:00", "to": "18:00"})
    languages = Column(JSON, default=lambda: ["ar", "en"])
    certifications = Column(JSON, default=lambda: [])
    performance_score = Column(Numeric(5, 2), default=0.00, index=True)
    is_active = Column(Boolean, default=True, index=True)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    services = relationship("EngineerService", back_populates="engineer", cascade="all, delete-orphan")
    ratings = relationship("EngineerRating", back_populates="engineer", cascade="all, delete-orphan")
    performance = relationship("EngineerPerformance", uselist=False, back_populates="engineer", cascade="all, delete-orphan")
    availability = relationship("EngineerAvailability", back_populates="engineer", cascade="all, delete-orphan")
    task_assignments = relationship("EngineerTaskAssignment", back_populates="engineer", cascade="all, delete-orphan")
    change_logs = relationship("EngineerChangeLog", back_populates="engineer", cascade="all, delete-orphan")
    notifications = relationship("EngineerNotification", back_populates="engineer", cascade="all, delete-orphan")
    certificates = relationship("EngineerCertificate", back_populates="engineer", cascade="all, delete-orphan")

    @hybrid_property
    def is_certified(self):
        """Check if engineer has valid certification"""
        if self.certification_expiry is None:
            return True
        return self.certification_expiry > datetime.utcnow()

    @hybrid_property
    def expertise_level_display_ar(self):
        """Get Arabic display name for expertise level"""
        mapping = {
            "beginner": "مبتدئ",
            "intermediate": "متوسط",
            "expert": "خبير"
        }
        return mapping.get(self.expertise_level, self.expertise_level)

    def __repr__(self):
        return f"<EngineerProfile(id={self.id}, user_id={self.user_id}, specialization={self.specialization})>"


class EngineerService:
    """
    ORM Model for Many-to-Many relationship between Engineers and Services
    """
    __tablename__ = "engineer_services"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    service_id = Column(Integer, ForeignKey("services.id", ondelete="CASCADE"), nullable=False, index=True)
    proficiency_level = Column(String(20), default="intermediate")
    years_of_experience = Column(Integer, default=0)
    total_completed = Column(Integer, default=0)
    success_rate = Column(Numeric(5, 2), default=100.00)
    assigned_at = Column(DateTime, default=datetime.utcnow)
    is_active = Column(Boolean, default=True)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="services")
    service = relationship("Service", backref="engineer_assignments")

    __table_args__ = (
        UniqueConstraint('engineer_id', 'service_id', name='uq_engineer_service'),
    )

    def __repr__(self):
        return f"<EngineerService(engineer_id={self.engineer_id}, service_id={self.service_id})>"


class EngineerRating:
    """
    ORM Model for Engineer Ratings and Reviews from Customers
    """
    __tablename__ = "engineer_ratings"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    customer_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    task_id = Column(Integer, nullable=True)
    rating = Column(Numeric(3, 2), nullable=False)
    review_ar = Column(Text, nullable=True)
    review_en = Column(Text, nullable=True)
    review_categories = Column(JSON, default=lambda: {
        "professionalism": 5,
        "punctuality": 5,
        "quality": 5
    })
    is_verified = Column(Boolean, default=False)
    verified_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="ratings")
    customer = relationship("User", foreign_keys=[customer_id])

    def __repr__(self):
        return f"<EngineerRating(engineer_id={self.engineer_id}, rating={self.rating})>"


class EngineerPerformance:
    """
    ORM Model for Engineer Performance Metrics and Statistics
    """
    __tablename__ = "engineer_performance"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), unique=True, nullable=False)
    total_tasks = Column(Integer, default=0)
    completed_tasks = Column(Integer, default=0)
    failed_tasks = Column(Integer, default=0)
    average_rating = Column(Numeric(3, 2), default=0.00)
    completion_time_avg = Column(Integer, default=0)
    customer_satisfaction = Column(Numeric(5, 2), default=0.00)
    on_time_completion_rate = Column(Numeric(5, 2), default=0.00)
    quality_score = Column(Numeric(5, 2), default=0.00)
    efficiency_score = Column(Numeric(5, 2), default=0.00)
    total_performance_score = Column(Numeric(5, 2), default=0.00)
    monthly_target_achievement = Column(Numeric(5, 2), default=0.00)
    badges = Column(JSON, default=lambda: [])
    achievements = Column(JSON, default=lambda: [])
    last_updated = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="performance", uselist=False)

    @hybrid_property
    def performance_status(self):
        """Get performance status based on score"""
        score = float(self.total_performance_score or 0)
        if score >= 80:
            return "excellent"
        elif score >= 60:
            return "good"
        elif score >= 40:
            return "average"
        else:
            return "needs_improvement"

    def __repr__(self):
        return f"<EngineerPerformance(engineer_id={self.engineer_id}, score={self.total_performance_score})>"


class EngineerAvailability:
    """
    ORM Model for Engineer Availability Schedule
    """
    __tablename__ = "engineer_availability"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    day_of_week = Column(String(10), nullable=False)
    start_time = Column(Time, nullable=False)
    end_time = Column(Time, nullable=False)
    is_available = Column(Boolean, default=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="availability")

    __table_args__ = (
        UniqueConstraint('engineer_id', 'day_of_week', name='uq_engineer_day'),
    )

    def __repr__(self):
        return f"<EngineerAvailability(engineer_id={self.engineer_id}, day={self.day_of_week})>"


class EngineerTaskAssignment:
    """
    ORM Model for Engineer Task Assignments and Work Orders
    """
    __tablename__ = "engineer_task_assignments"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    work_order_id = Column(Integer, ForeignKey("work_orders.id", ondelete="CASCADE"), nullable=False, index=True)
    assigned_at = Column(DateTime, default=datetime.utcnow, index=True)
    started_at = Column(DateTime, nullable=True)
    completed_at = Column(DateTime, nullable=True)
    status = Column(String(20), default="pending", index=True)
    notes = Column(Text, nullable=True)
    time_spent_minutes = Column(Integer, nullable=True)
    quality_feedback = Column(Text, nullable=True)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="task_assignments")
    work_order = relationship("WorkOrder")

    @hybrid_property
    def duration(self):
        """Calculate task duration"""
        if self.started_at and self.completed_at:
            return (self.completed_at - self.started_at).total_seconds() / 60
        return None

    def __repr__(self):
        return f"<EngineerTaskAssignment(engineer_id={self.engineer_id}, status={self.status})>"


class EngineerChangeLog:
    """
    ORM Model for Engineer Profile Change Audit Log
    """
    __tablename__ = "engineer_change_logs"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    changed_by = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    change_type = Column(String(20), nullable=False)
    field_name = Column(String(100), nullable=True)
    old_value = Column(Text, nullable=True)
    new_value = Column(Text, nullable=True)
    change_reason = Column(Text, nullable=True)
    metadata = Column(JSON, default=lambda: {})
    created_at = Column(DateTime, default=datetime.utcnow, index=True)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="change_logs")
    changed_by_user = relationship("User", foreign_keys=[changed_by])

    def __repr__(self):
        return f"<EngineerChangeLog(engineer_id={self.engineer_id}, type={self.change_type})>"


class EngineerNotification:
    """
    ORM Model for Engineer Notifications
    """
    __tablename__ = "engineer_notifications"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    notification_type = Column(String(50), nullable=False)
    title_ar = Column(String(255), nullable=False)
    title_en = Column(String(255), nullable=False)
    message_ar = Column(Text, nullable=False)
    message_en = Column(Text, nullable=False)
    severity = Column(String(20), default="info")
    related_task_id = Column(Integer, nullable=True)
    is_read = Column(Boolean, default=False, index=True)
    read_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="notifications")

    def __repr__(self):
        return f"<EngineerNotification(engineer_id={self.engineer_id}, type={self.notification_type})>"


class EngineerCertificate:
    """
    ORM Model for Engineer Certificates and Credentials
    """
    __tablename__ = "engineer_certificates"

    id = Column(Integer, primary_key=True, index=True)
    engineer_id = Column(Integer, ForeignKey("engineer_profiles.id", ondelete="CASCADE"), nullable=False, index=True)
    certificate_name_ar = Column(String(255), nullable=False)
    certificate_name_en = Column(String(255), nullable=False)
    issuing_authority = Column(String(255), nullable=True)
    issue_date = Column(Date, nullable=False)
    expiry_date = Column(Date, nullable=True)
    certificate_number = Column(String(100), nullable=True)
    certificate_url = Column(Text, nullable=True)
    is_verified = Column(Boolean, default=False)
    verified_by = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    verified_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    engineer = relationship("EngineerProfile", back_populates="certificates")
    verified_by_user = relationship("User", foreign_keys=[verified_by])

    @hybrid_property
    def is_valid(self):
        """Check if certificate is still valid"""
        if self.expiry_date is None:
            return True
        return self.expiry_date > datetime.utcnow().date()

    def __repr__(self):
        return f"<EngineerCertificate(engineer_id={self.engineer_id}, name={self.certificate_name_en})>"


# ============================================================================
# End of Phase 14: Engineer Management Models
# ============================================================================