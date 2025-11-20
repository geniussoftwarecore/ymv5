# CRUD operations for Notifications
from sqlalchemy.orm import Session
from sqlalchemy import and_, desc, func
from typing import List, Optional
from datetime import datetime

from models import (
    Notification, NotificationRecipient, 
    DeliveryStatus, NotificationStatus
)
from schemas import SendNotificationRequest

class NotificationCRUD:
    """CRUD operations for notifications"""
    
    @staticmethod
    def create_notification(
        db: Session,
        title: str,
        content: str,
        channels: str,
        audience_type: str,
        audience_description: Optional[str],
        sent_by: Optional[int],
        email_channel: bool,
        whatsapp_channel: bool,
        sms_channel: bool
    ) -> Notification:
        """Create a new notification record"""
        notification = Notification(
            title=title,
            content=content,
            channels=channels,
            audience_type=audience_type,
            audience_description=audience_description,
            sent_by=sent_by,
            email_channel=email_channel,
            whatsapp_channel=whatsapp_channel,
            sms_channel=sms_channel,
            status=NotificationStatus.PENDING
        )
        db.add(notification)
        db.commit()
        db.refresh(notification)
        return notification
    
    @staticmethod
    def create_notification_recipient(
        db: Session,
        notification_id: int,
        recipient_id: int,
        recipient_email: Optional[str] = None,
        recipient_phone: Optional[str] = None,
        recipient_name: Optional[str] = None
    ) -> NotificationRecipient:
        """Create a notification recipient record"""
        recipient = NotificationRecipient(
            notification_id=notification_id,
            recipient_id=recipient_id,
            recipient_email=recipient_email,
            recipient_phone=recipient_phone,
            recipient_name=recipient_name
        )
        db.add(recipient)
        db.commit()
        db.refresh(recipient)
        return recipient
    
    @staticmethod
    def get_notification(db: Session, notification_id: int) -> Optional[Notification]:
        """Get notification by ID"""
        return db.query(Notification).filter(
            Notification.id == notification_id
        ).first()
    
    @staticmethod
    def get_notifications(
        db: Session,
        skip: int = 0,
        limit: int = 10,
        sent_by: Optional[int] = None
    ) -> tuple[List[Notification], int]:
        """Get paginated notifications"""
        query = db.query(Notification)
        
        if sent_by:
            query = query.filter(Notification.sent_by == sent_by)
        
        total = query.count()
        notifications = query.order_by(
            desc(Notification.sent_at)
        ).offset(skip).limit(limit).all()
        
        return notifications, total
    
    @staticmethod
    def get_notification_recipients(
        db: Session,
        notification_id: int
    ) -> List[NotificationRecipient]:
        """Get all recipients for a notification"""
        return db.query(NotificationRecipient).filter(
            NotificationRecipient.notification_id == notification_id
        ).all()
    
    @staticmethod
    def get_notification_recipient(
        db: Session,
        notification_id: int,
        recipient_id: int
    ) -> Optional[NotificationRecipient]:
        """Get specific recipient record"""
        return db.query(NotificationRecipient).filter(
            and_(
                NotificationRecipient.notification_id == notification_id,
                NotificationRecipient.recipient_id == recipient_id
            )
        ).first()
    
    @staticmethod
    def update_notification_status(
        db: Session,
        notification_id: int,
        status: NotificationStatus,
        error_message: Optional[str] = None
    ) -> Notification:
        """Update notification status"""
        notification = db.query(Notification).filter(
            Notification.id == notification_id
        ).first()
        
        if notification:
            notification.status = status
            notification.error_message = error_message
            notification.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(notification)
        
        return notification
    
    @staticmethod
    def update_notification_stats(
        db: Session,
        notification_id: int
    ) -> Notification:
        """Update notification statistics from recipients"""
        notification = db.query(Notification).filter(
            Notification.id == notification_id
        ).first()
        
        if not notification:
            return None
        
        # Calculate stats from recipients
        recipients = db.query(NotificationRecipient).filter(
            NotificationRecipient.notification_id == notification_id
        ).all()
        
        total = len(recipients)
        email_sent = sum(1 for r in recipients if r.email_status == DeliveryStatus.SENT)
        email_failed = sum(1 for r in recipients if r.email_status == DeliveryStatus.FAILED)
        whatsapp_sent = sum(1 for r in recipients if r.whatsapp_status == DeliveryStatus.SENT)
        whatsapp_failed = sum(1 for r in recipients if r.whatsapp_status == DeliveryStatus.FAILED)
        sms_sent = sum(1 for r in recipients if r.sms_status == DeliveryStatus.SENT)
        sms_failed = sum(1 for r in recipients if r.sms_status == DeliveryStatus.FAILED)
        
        notification.total_recipients = total
        notification.email_sent = email_sent
        notification.email_failed = email_failed
        notification.whatsapp_sent = whatsapp_sent
        notification.whatsapp_failed = whatsapp_failed
        notification.sms_sent = sms_sent
        notification.sms_failed = sms_failed
        notification.updated_at = datetime.utcnow()
        
        db.commit()
        db.refresh(notification)
        
        return notification
    
    @staticmethod
    def get_recipient_by_notification(
        db: Session,
        notification_id: int,
        skip: int = 0,
        limit: int = 100
    ) -> tuple[List[NotificationRecipient], int]:
        """Get paginated recipients for a notification"""
        query = db.query(NotificationRecipient).filter(
            NotificationRecipient.notification_id == notification_id
        )
        
        total = query.count()
        recipients = query.order_by(
            desc(NotificationRecipient.created_at)
        ).offset(skip).limit(limit).all()
        
        return recipients, total