# عمليات قاعدة البيانات - CRUD Operations
# Database Operations for Delivery Service
# 2025-01-14

from sqlalchemy.orm import Session
from sqlalchemy import and_, desc
from datetime import datetime
from typing import List, Optional, Dict, Any
import json
from .models import (
    NotificationsLog,
    MessageTemplate,
    CustomerSignature,
    DeliveryLog,
    CustomerRating
)

class NotificationsCRUD:
    """عمليات الإشعارات - Notifications CRUD Operations"""

    @staticmethod
    def create_notification_log(
        db: Session,
        work_order_id: int,
        channel: str,
        recipient_email: Optional[str] = None,
        recipient_phone: Optional[str] = None,
        message_subject: Optional[str] = None,
        message_body: Optional[str] = None,
        status: str = "pending"
    ) -> NotificationsLog:
        """إنشاء سجل إشعار جديد - Create new notification log"""
        notification = NotificationsLog(
            work_order_id=work_order_id,
            channel=channel,
            recipient_email=recipient_email,
            recipient_phone=recipient_phone,
            message_subject=message_subject,
            message_body=message_body,
            status=status
        )
        db.add(notification)
        db.commit()
        db.refresh(notification)
        return notification

    @staticmethod
    def get_notification_log(db: Session, notification_id: int) -> Optional[NotificationsLog]:
        """الحصول على سجل إشعار - Get notification log"""
        return db.query(NotificationsLog).filter(
            NotificationsLog.id == notification_id
        ).first()

    @staticmethod
    def get_notifications_by_work_order(
        db: Session,
        work_order_id: int
    ) -> List[NotificationsLog]:
        """الحصول على جميع الإشعارات لأمر عمل - Get all notifications for work order"""
        return db.query(NotificationsLog).filter(
            NotificationsLog.work_order_id == work_order_id
        ).order_by(desc(NotificationsLog.sent_at)).all()

    @staticmethod
    def update_notification_status(
        db: Session,
        notification_id: int,
        status: str,
        error_message: Optional[str] = None
    ) -> NotificationsLog:
        """تحديث حالة الإشعار - Update notification status"""
        notification = db.query(NotificationsLog).filter(
            NotificationsLog.id == notification_id
        ).first()
        if notification:
            notification.status = status
            notification.sent_at = datetime.utcnow()
            if error_message:
                notification.error_message = error_message
                notification.retry_count += 1
            db.commit()
            db.refresh(notification)
        return notification

class TemplatesCRUD:
    """عمليات قوالب الرسائل - Message Templates CRUD Operations"""

    @staticmethod
    def get_template_by_name(db: Session, template_name: str) -> Optional[MessageTemplate]:
        """الحصول على قالب برسمه - Get template by name"""
        return db.query(MessageTemplate).filter(
            and_(
                MessageTemplate.template_name == template_name,
                MessageTemplate.is_active == True
            )
        ).first()

    @staticmethod
    def get_templates_by_channel(
        db: Session,
        channel: str
    ) -> List[MessageTemplate]:
        """الحصول على قوالب حسب القناة - Get templates by channel"""
        return db.query(MessageTemplate).filter(
            and_(
                MessageTemplate.channel == channel,
                MessageTemplate.is_active == True
            )
        ).all()

    @staticmethod
    def create_template(
        db: Session,
        template_name: str,
        channel: str,
        body_ar: str,
        body_en: str,
        subject_ar: Optional[str] = None,
        subject_en: Optional[str] = None,
        variables: Optional[Dict] = None
    ) -> MessageTemplate:
        """إنشاء قالب رسالة جديد - Create new message template"""
        template = MessageTemplate(
            template_name=template_name,
            channel=channel,
            body_ar=body_ar,
            body_en=body_en,
            subject_ar=subject_ar,
            subject_en=subject_en,
            variables=json.dumps(variables) if variables else None
        )
        db.add(template)
        db.commit()
        db.refresh(template)
        return template

    @staticmethod
    def update_template(
        db: Session,
        template_id: int,
        **kwargs
    ) -> MessageTemplate:
        """تحديث قالب الرسالة - Update message template"""
        template = db.query(MessageTemplate).filter(
            MessageTemplate.id == template_id
        ).first()
        if template:
            for key, value in kwargs.items():
                if hasattr(template, key):
                    setattr(template, key, value)
            db.commit()
            db.refresh(template)
        return template

class SignaturesCRUD:
    """عمليات التوقيعات - Signatures CRUD Operations"""

    @staticmethod
    def create_signature(
        db: Session,
        work_order_id: int,
        customer_id: int,
        signature_data: bytes,
        device_type: Optional[str] = None,
        ip_address: Optional[str] = None
    ) -> CustomerSignature:
        """إنشاء توقيع عميل جديد - Create new customer signature"""
        signature = CustomerSignature(
            work_order_id=work_order_id,
            customer_id=customer_id,
            signature_data=signature_data,
            device_type=device_type,
            ip_address=ip_address
        )
        db.add(signature)
        db.commit()
        db.refresh(signature)
        return signature

    @staticmethod
    def get_signature_by_work_order(
        db: Session,
        work_order_id: int
    ) -> Optional[CustomerSignature]:
        """الحصول على توقيع أمر عمل - Get signature by work order"""
        return db.query(CustomerSignature).filter(
            CustomerSignature.work_order_id == work_order_id
        ).first()

    @staticmethod
    def update_signature(
        db: Session,
        signature_id: int,
        signature_url: str,
        is_verified: bool = False
    ) -> CustomerSignature:
        """تحديث بيانات التوقيع - Update signature data"""
        signature = db.query(CustomerSignature).filter(
            CustomerSignature.id == signature_id
        ).first()
        if signature:
            signature.signature_url = signature_url
            signature.is_verified = is_verified
            if is_verified:
                signature.verification_timestamp = datetime.utcnow()
            db.commit()
            db.refresh(signature)
        return signature

    @staticmethod
    def verify_signature(db: Session, signature_id: int) -> CustomerSignature:
        """التحقق من التوقيع - Verify signature"""
        signature = db.query(CustomerSignature).filter(
            CustomerSignature.id == signature_id
        ).first()
        if signature:
            signature.is_verified = True
            signature.verification_timestamp = datetime.utcnow()
            db.commit()
            db.refresh(signature)
        return signature

class DeliveryLogsCRUD:
    """عمليات سجل التسليم - Delivery Logs CRUD Operations"""

    @staticmethod
    def create_delivery_log(
        db: Session,
        work_order_id: int,
        status: str = "pending"
    ) -> DeliveryLog:
        """إنشاء سجل تسليم جديد - Create new delivery log"""
        log = DeliveryLog(
            work_order_id=work_order_id,
            status=status
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return log

    @staticmethod
    def get_delivery_log_by_work_order(
        db: Session,
        work_order_id: int
    ) -> Optional[DeliveryLog]:
        """الحصول على سجل التسليم - Get delivery log"""
        return db.query(DeliveryLog).filter(
            DeliveryLog.work_order_id == work_order_id
        ).first()

    @staticmethod
    def update_delivery_log(
        db: Session,
        log_id: int,
        **kwargs
    ) -> DeliveryLog:
        """تحديث سجل التسليم - Update delivery log"""
        log = db.query(DeliveryLog).filter(DeliveryLog.id == log_id).first()
        if log:
            for key, value in kwargs.items():
                if hasattr(log, key):
                    setattr(log, key, value)
            db.commit()
            db.refresh(log)
        return log

    @staticmethod
    def mark_notification_sent(db: Session, log_id: int) -> DeliveryLog:
        """تحديد أن الإشعار تم إرساله - Mark notification as sent"""
        return DeliveryLogsCRUD.update_delivery_log(
            db,
            log_id,
            notification_sent_at=datetime.utcnow()
        )

    @staticmethod
    def mark_signature_received(db: Session, log_id: int) -> DeliveryLog:
        """تحديد أن التوقيع تم استلامه - Mark signature as received"""
        return DeliveryLogsCRUD.update_delivery_log(
            db,
            log_id,
            signature_received_at=datetime.utcnow()
        )

    @staticmethod
    def mark_delivery_confirmed(db: Session, log_id: int) -> DeliveryLog:
        """تحديد أن التسليم تم تأكيده - Mark delivery as confirmed"""
        return DeliveryLogsCRUD.update_delivery_log(
            db,
            log_id,
            delivery_confirmed_at=datetime.utcnow(),
            status="completed"
        )

class RatingsCRUD:
    """عمليات تقييمات العملاء - Customer Ratings CRUD Operations"""

    @staticmethod
    def create_rating(
        db: Session,
        work_order_id: int,
        customer_id: int,
        overall_rating: int,
        rating_level: str,
        service_quality_rating: Optional[int] = None,
        staff_behavior_rating: Optional[int] = None,
        time_efficiency_rating: Optional[int] = None,
        price_value_rating: Optional[int] = None,
        comments: Optional[str] = None,
        rating_source: str = "mobile_app",
        device_type: Optional[str] = None,
        ip_address: Optional[str] = None,
        is_verified: bool = True
    ) -> CustomerRating:
        """إنشاء تقييم عميل جديد - Create new customer rating"""
        rating = CustomerRating(
            work_order_id=work_order_id,
            customer_id=customer_id,
            overall_rating=overall_rating,
            rating_level=rating_level,
            service_quality_rating=service_quality_rating,
            staff_behavior_rating=staff_behavior_rating,
            time_efficiency_rating=time_efficiency_rating,
            price_value_rating=price_value_rating,
            comments=comments,
            rating_source=rating_source,
            device_type=device_type,
            ip_address=ip_address,
            is_verified=is_verified,
            verification_timestamp=datetime.utcnow() if is_verified else None
        )
        db.add(rating)
        db.commit()
        db.refresh(rating)
        return rating

    @staticmethod
    def get_rating_by_work_order(
        db: Session,
        work_order_id: int
    ) -> Optional[CustomerRating]:
        """الحصول على تقييم أمر عمل - Get rating by work order"""
        return db.query(CustomerRating).filter(
            CustomerRating.work_order_id == work_order_id
        ).first()

    @staticmethod
    def get_rating_by_id(
        db: Session,
        rating_id: int
    ) -> Optional[CustomerRating]:
        """الحصول على تقييم بـ ID - Get rating by ID"""
        return db.query(CustomerRating).filter(
            CustomerRating.id == rating_id
        ).first()

    @staticmethod
    def get_customer_ratings(
        db: Session,
        customer_id: int,
        limit: int = 10,
        offset: int = 0
    ) -> List[CustomerRating]:
        """الحصول على تقييمات العميل - Get customer ratings"""
        return db.query(CustomerRating).filter(
            CustomerRating.customer_id == customer_id
        ).order_by(desc(CustomerRating.created_at)).offset(offset).limit(limit).all()

    @staticmethod
    def update_rating(
        db: Session,
        rating_id: int,
        **kwargs
    ) -> CustomerRating:
        """تحديث التقييم - Update rating"""
        rating = db.query(CustomerRating).filter(
            CustomerRating.id == rating_id
        ).first()
        if rating:
            for key, value in kwargs.items():
                if hasattr(rating, key):
                    setattr(rating, key, value)
            db.commit()
            db.refresh(rating)
        return rating

    @staticmethod
    def delete_rating(db: Session, rating_id: int) -> bool:
        """حذف التقييم - Delete rating"""
        rating = db.query(CustomerRating).filter(
            CustomerRating.id == rating_id
        ).first()
        if rating:
            db.delete(rating)
            db.commit()
            return True
        return False

    @staticmethod
    def get_ratings_by_date_range(
        db: Session,
        start_date: datetime,
        end_date: datetime,
        limit: int = 100,
        offset: int = 0
    ) -> List[CustomerRating]:
        """الحصول على التقييمات حسب الفترة الزمنية - Get ratings by date range"""
        return db.query(CustomerRating).filter(
            and_(
                CustomerRating.created_at >= start_date,
                CustomerRating.created_at <= end_date,
                CustomerRating.is_verified == True
            )
        ).order_by(desc(CustomerRating.created_at)).offset(offset).limit(limit).all()

    @staticmethod
    def get_ratings_statistics(
        db: Session,
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None
    ) -> Dict[str, Any]:
        """الحصول على إحصائيات التقييمات - Get ratings statistics"""
        query = db.query(CustomerRating).filter(CustomerRating.is_verified == True)
        
        if start_date:
            query = query.filter(CustomerRating.created_at >= start_date)
        if end_date:
            query = query.filter(CustomerRating.created_at <= end_date)
        
        ratings = query.all()
        
        if not ratings:
            return {
                "total_ratings": 0,
                "average_rating": 0,
                "excellent": 0,
                "good": 0,
                "fair": 0,
                "poor": 0,
                "very_poor": 0
            }
        
        total = len(ratings)
        avg_rating = sum(r.overall_rating for r in ratings) / total if total > 0 else 0
        
        return {
            "total_ratings": total,
            "average_rating": round(avg_rating, 2),
            "excellent": len([r for r in ratings if r.rating_level == "excellent"]),
            "good": len([r for r in ratings if r.rating_level == "good"]),
            "fair": len([r for r in ratings if r.rating_level == "fair"]),
            "poor": len([r for r in ratings if r.rating_level == "poor"]),
            "very_poor": len([r for r in ratings if r.rating_level == "very_poor"]),
            "average_service_quality": round(sum(r.service_quality_rating or 0 for r in ratings) / total, 2) if total > 0 else 0,
            "average_staff_behavior": round(sum(r.staff_behavior_rating or 0 for r in ratings) / total, 2) if total > 0 else 0,
            "average_time_efficiency": round(sum(r.time_efficiency_rating or 0 for r in ratings) / total, 2) if total > 0 else 0,
            "average_price_value": round(sum(r.price_value_rating or 0 for r in ratings) / total, 2) if total > 0 else 0,
        }