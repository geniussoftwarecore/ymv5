# نموذج خدمة التسليم - Data Models
# Delivery Service - Models
# 2025-01-14

from sqlalchemy import Column, Integer, String, DateTime, Text, Boolean, DECIMAL, Enum, ForeignKey, LargeBinary
from sqlalchemy.dialects.postgresql import UUID, BYTEA
from sqlalchemy.ext.declarative import declarative_base
from datetime import datetime
import uuid

Base = declarative_base()

class NotificationsLog(Base):
    """جدول سجل الإشعارات - Notifications Log Table"""
    __tablename__ = "notifications_log"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True, default=uuid.uuid4)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    channel = Column(String(50), nullable=False)  # email, sms, whatsapp
    recipient_email = Column(String(255))
    recipient_phone = Column(String(20))
    message_subject = Column(String(255))
    message_body = Column(Text)
    sent_at = Column(DateTime, default=datetime.utcnow)
    status = Column(String(20), default="pending")  # pending, sent, failed
    error_message = Column(Text)
    retry_count = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class MessageTemplate(Base):
    """جدول قوالب الرسائل - Message Templates Table"""
    __tablename__ = "message_templates"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True, default=uuid.uuid4)
    template_name = Column(String(100), unique=True, nullable=False)
    channel = Column(String(50), nullable=False)  # email, sms, whatsapp
    subject_ar = Column(String(255))
    subject_en = Column(String(255))
    body_ar = Column(Text, nullable=False)
    body_en = Column(Text, nullable=False)
    is_active = Column(Boolean, default=True)
    variables = Column(Text)  # JSON
    created_by = Column(Integer, ForeignKey("user_management.users.id"))
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class CustomerSignature(Base):
    """جدول توقيعات العملاء - Customer Signatures Table"""
    __tablename__ = "customer_signatures"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True, default=uuid.uuid4)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), unique=True, nullable=False)
    customer_id = Column(Integer, ForeignKey("user_management.users.id"), nullable=False)
    signature_data = Column(BYTEA)  # Binary data
    signature_url = Column(String(500))
    signature_format = Column(String(20), default="png")  # png, jpeg, svg
    signed_at = Column(DateTime, default=datetime.utcnow)
    device_type = Column(String(50))  # mobile, tablet, web
    ip_address = Column(String(50))
    is_verified = Column(Boolean, default=False)
    verification_timestamp = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class DeliveryLog(Base):
    """جدول سجل التسليم - Delivery Log Table"""
    __tablename__ = "delivery_logs"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True, default=uuid.uuid4)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), nullable=False)
    notification_sent_at = Column(DateTime)
    signature_received_at = Column(DateTime)
    delivery_confirmed_at = Column(DateTime)
    delivery_person_id = Column(Integer, ForeignKey("user_management.users.id"))
    delivery_notes = Column(Text)
    customer_feedback = Column(Text)
    status = Column(String(50), default="pending")
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class CustomerRating(Base):
    """جدول تقييمات العملاء - Customer Ratings Table"""
    __tablename__ = "customer_ratings"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True, default=uuid.uuid4)
    work_order_id = Column(Integer, ForeignKey("work_orders.work_orders.id"), unique=True, nullable=False)
    customer_id = Column(Integer, ForeignKey("user_management.users.id"), nullable=False)
    
    # التقييم الأساسي (1-5)
    overall_rating = Column(Integer, nullable=False)
    rating_level = Column(String(20))  # very_poor, poor, fair, good, excellent
    
    # تقييمات تفصيلية
    service_quality_rating = Column(Integer)
    staff_behavior_rating = Column(Integer)
    time_efficiency_rating = Column(Integer)
    price_value_rating = Column(Integer)
    
    # تعليقات
    comments = Column(Text)
    
    # حالة التقييم
    is_verified = Column(Boolean, default=False)
    verification_timestamp = Column(DateTime)
    
    # معلومات إضافية
    rating_source = Column(String(50))  # mobile_app, web, in_person, survey
    device_type = Column(String(50))
    ip_address = Column(String(50))
    
    # التدقيق
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class WorkOrder(Base):
    """جدول أوامر العمل (مرجعي) - Work Orders Table (Reference)"""
    __tablename__ = "work_orders"
    __table_args__ = {"schema": "work_orders"}

    id = Column(Integer, primary_key=True)
    uuid = Column(UUID(as_uuid=True), unique=True)
    order_number = Column(String(50), unique=True)
    customer_id = Column(Integer, ForeignKey("user_management.users.id"))
    delivery_status = Column(String(50), default="pending")
    delivered_at = Column(DateTime)
    customer_signature_url = Column(String(500))
    signature_captured_at = Column(DateTime)
    total_amount = Column(DECIMAL(12, 2))
    vehicle_make = Column(String(100))
    vehicle_model = Column(String(100))
    vehicle_license_plate = Column(String(20))
    status = Column(String(50))
    completed_at = Column(DateTime)