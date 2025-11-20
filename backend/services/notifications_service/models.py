# Database models for Notifications Service
from sqlalchemy import (
    Column, Integer, String, Text, Boolean, DateTime, ForeignKey, 
    Index, Enum as SQLEnum
)
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
import enum

Base = declarative_base()

class NotificationStatus(str, enum.Enum):
    """Status of notification"""
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    FAILED = "failed"

class DeliveryStatus(str, enum.Enum):
    """Status of individual channel delivery"""
    PENDING = "pending"
    SENT = "sent"
    FAILED = "failed"

class Notification(Base):
    """Master record for notifications"""
    __tablename__ = "notifications"
    
    id = Column(Integer, primary_key=True, index=True)
    
    # Content
    title = Column(String(255), nullable=False)  # For email subject
    content = Column(Text, nullable=False)
    
    # Channels (comma-separated: "Email,WhatsApp,SMS")
    channels = Column(String(100), nullable=False)
    email_channel = Column(Boolean, default=False)
    whatsapp_channel = Column(Boolean, default=False)
    sms_channel = Column(Boolean, default=False)
    
    # Audience
    audience_type = Column(String(50), default="all")  # all, role_based, specific_users
    audience_description = Column(String(255), nullable=True)
    
    # Statistics
    total_recipients = Column(Integer, default=0)
    email_sent = Column(Integer, default=0)
    email_failed = Column(Integer, default=0)
    whatsapp_sent = Column(Integer, default=0)
    whatsapp_failed = Column(Integer, default=0)
    sms_sent = Column(Integer, default=0)
    sms_failed = Column(Integer, default=0)
    
    # Metadata
    sent_by = Column(Integer, nullable=True)  # User ID
    sent_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    updated_at = Column(DateTime, nullable=False, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Status
    status = Column(SQLEnum(NotificationStatus), default=NotificationStatus.COMPLETED)
    error_message = Column(Text, nullable=True)
    
    # Relationships
    recipients = relationship("NotificationRecipient", back_populates="notification", cascade="all, delete-orphan")
    
    # Indexes
    __table_args__ = (
        Index('idx_notifications_sent_at', 'sent_at'),
        Index('idx_notifications_sent_by', 'sent_by'),
        Index('idx_notifications_status', 'status'),
    )

class NotificationRecipient(Base):
    """Individual recipient delivery tracking"""
    __tablename__ = "notification_recipients"
    
    id = Column(Integer, primary_key=True, index=True)
    
    # References
    notification_id = Column(Integer, ForeignKey("notifications.id", ondelete="CASCADE"), nullable=False)
    recipient_id = Column(Integer, nullable=False)
    
    # Recipient contact info (cached for audit trail)
    recipient_email = Column(String(255), nullable=True)
    recipient_phone = Column(String(20), nullable=True)
    recipient_name = Column(String(255), nullable=True)
    
    # Channel delivery status
    email_status = Column(SQLEnum(DeliveryStatus), default=DeliveryStatus.PENDING)
    email_error = Column(String(255), nullable=True)
    
    whatsapp_status = Column(SQLEnum(DeliveryStatus), default=DeliveryStatus.PENDING)
    whatsapp_error = Column(String(255), nullable=True)
    
    sms_status = Column(SQLEnum(DeliveryStatus), default=DeliveryStatus.PENDING)
    sms_error = Column(String(255), nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    email_sent_at = Column(DateTime, nullable=True)
    whatsapp_sent_at = Column(DateTime, nullable=True)
    sms_sent_at = Column(DateTime, nullable=True)
    
    # External tracking IDs
    email_provider_id = Column(String(255), nullable=True)
    whatsapp_provider_id = Column(String(255), nullable=True)
    sms_provider_id = Column(String(255), nullable=True)
    
    # Relationships
    notification = relationship("Notification", back_populates="recipients")
    
    # Indexes
    __table_args__ = (
        Index('idx_notification_recipients_notification', 'notification_id'),
        Index('idx_notification_recipients_recipient', 'recipient_id'),
        Index('idx_notification_recipients_email_status', 'email_status'),
        Index('idx_notification_recipients_whatsapp_status', 'whatsapp_status'),
        Index('idx_notification_recipients_sms_status', 'sms_status'),
    )