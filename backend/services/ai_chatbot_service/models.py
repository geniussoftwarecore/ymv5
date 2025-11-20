# ================================
# مراحل نماذج قاعدة البيانات
# AI Chatbot Service - SQLAlchemy Models
# ================================

from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey, Enum, Float
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime

Base = declarative_base()


class ChatLog(Base):
    """
    جدول سجل المحادثات
    Chat Logs Table - Stores all user messages and AI responses
    """
    __tablename__ = "chat_logs"

    chat_id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    order_id = Column(Integer, ForeignKey("work_orders.id"), nullable=True, index=True)
    role = Column(String(50), default="customer", nullable=False, index=True)
    # دور المستخدم: customer, sales_agent, support_agent, admin
    
    message_text = Column(Text, nullable=False)
    # محتوى الرسالة من المستخدم
    
    reply_text = Column(Text, nullable=True)
    # محتوى الرد من ChatGPT
    
    model_used = Column(String(50), default="gpt-3.5-turbo")
    tokens_used = Column(Integer, default=0)
    response_time_ms = Column(Integer, default=0)
    language = Column(String(10), default="ar", index=True)
    
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime, nullable=True)

    def to_dict(self):
        return {
            "chat_id": self.chat_id,
            "user_id": self.user_id,
            "order_id": self.order_id,
            "role": self.role,
            "message_text": self.message_text,
            "reply_text": self.reply_text,
            "model_used": self.model_used,
            "tokens_used": self.tokens_used,
            "response_time_ms": self.response_time_ms,
            "language": self.language,
            "created_at": self.created_at.isoformat() if self.created_at else None,
        }


class ChatSession(Base):
    """
    جدول جلسات المحادثة
    Chat Sessions Table - Groups related messages
    """
    __tablename__ = "chat_sessions"

    session_id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    order_id = Column(Integer, ForeignKey("work_orders.id"), nullable=True, index=True)
    
    session_title = Column(String(255), nullable=True)
    # عنوان الجلسة (مثل: استفسار عن السيارة)
    
    total_messages = Column(Integer, default=0)
    total_replies = Column(Integer, default=0)
    is_active = Column(Boolean, default=True, index=True)
    
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    closed_at = Column(DateTime, nullable=True)

    def to_dict(self):
        return {
            "session_id": self.session_id,
            "user_id": self.user_id,
            "order_id": self.order_id,
            "session_title": self.session_title,
            "total_messages": self.total_messages,
            "total_replies": self.total_replies,
            "is_active": self.is_active,
            "created_at": self.created_at.isoformat() if self.created_at else None,
            "closed_at": self.closed_at.isoformat() if self.closed_at else None,
        }


class AISystemPrompt(Base):
    """
    قوالب رسائل النظام
    AI System Prompts Table - Stores system prompts for different contexts
    """
    __tablename__ = "ai_system_prompts"

    prompt_id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(100), unique=True, nullable=False, index=True)
    description = Column(Text, nullable=True)
    system_prompt = Column(Text, nullable=False)
    # رسالة النظام (System Message)
    
    tone = Column(String(50), default="professional")
    # النبرة: professional, friendly, formal
    
    language = Column(String(10), default="ar", index=True)
    is_active = Column(Boolean, default=True, index=True)
    version = Column(Integer, default=1)
    created_by = Column(Integer, nullable=True)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def to_dict(self):
        return {
            "prompt_id": self.prompt_id,
            "name": self.name,
            "description": self.description,
            "system_prompt": self.system_prompt,
            "tone": self.tone,
            "language": self.language,
            "is_active": self.is_active,
            "version": self.version,
        }


class ChatNotificationLog(Base):
    """
    جدول سجل الإشعارات المرتبطة بالمحادثات
    Chat Notification Log - Tracks notifications sent from chat replies
    """
    __tablename__ = "chat_notifications_log"

    notification_id = Column(Integer, primary_key=True, autoincrement=True)
    chat_id = Column(Integer, ForeignKey("chat_logs.chat_id"), nullable=False, index=True)
    
    channel = Column(String(50), nullable=False, index=True)
    # القناة: email, whatsapp, sms
    
    recipient_email = Column(String(255), nullable=True)
    recipient_phone = Column(String(20), nullable=True)
    
    message_subject = Column(String(255), nullable=True)
    message_body = Column(Text, nullable=False)
    
    status = Column(String(50), default="pending", index=True)
    # الحالة: pending, sent, failed
    
    attempt_count = Column(Integer, default=0)
    max_attempts = Column(Integer, default=3)
    error_message = Column(Text, nullable=True)
    
    sent_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def to_dict(self):
        return {
            "notification_id": self.notification_id,
            "chat_id": self.chat_id,
            "channel": self.channel,
            "recipient_email": self.recipient_email,
            "recipient_phone": self.recipient_phone,
            "status": self.status,
            "attempt_count": self.attempt_count,
            "sent_at": self.sent_at.isoformat() if self.sent_at else None,
        }


class AIAnalytics(Base):
    """
    جدول تحليلات الأداء
    AI Performance Analytics - Track system performance metrics
    """
    __tablename__ = "ai_analytics"

    analytics_id = Column(Integer, primary_key=True, autoincrement=True)
    chat_session_id = Column(Integer, ForeignKey("chat_sessions.session_id"), nullable=True)
    
    user_satisfaction_score = Column(Integer, nullable=True)
    # درجة رضا العميل من 1-5
    
    average_response_time_ms = Column(Integer, nullable=True)
    total_interactions = Column(Integer, default=0)
    model_used = Column(String(50), nullable=True)
    
    date_recorded = Column(DateTime, default=datetime.utcnow, index=True)
    notes = Column(Text, nullable=True)
    
    created_at = Column(DateTime, default=datetime.utcnow)

    def to_dict(self):
        return {
            "analytics_id": self.analytics_id,
            "chat_session_id": self.chat_session_id,
            "user_satisfaction_score": self.user_satisfaction_score,
            "average_response_time_ms": self.average_response_time_ms,
            "total_interactions": self.total_interactions,
            "model_used": self.model_used,
        }