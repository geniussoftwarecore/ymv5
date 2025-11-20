# ================================
# عمليات CRUD لخدمة الدردشة
# AI Chatbot Service - CRUD Operations
# ================================

from sqlalchemy.orm import Session
from sqlalchemy import desc, and_
from datetime import datetime, timedelta
from models import (
    ChatLog,
    ChatSession,
    AISystemPrompt,
    ChatNotificationLog,
    AIAnalytics
)


class ChatLogsCRUD:
    """عمليات CRUD لسجلات المحادثات"""

    @staticmethod
    def create_chat_log(
        db: Session,
        user_id: int,
        order_id: int = None,
        role: str = "customer",
        message_text: str = "",
        reply_text: str = None,
        model_used: str = "gpt-3.5-turbo",
        tokens_used: int = 0,
        response_time_ms: int = 0,
        language: str = "ar"
    ) -> ChatLog:
        """إنشاء سجل محادثة جديد"""
        chat_log = ChatLog(
            user_id=user_id,
            order_id=order_id,
            role=role,
            message_text=message_text,
            reply_text=reply_text,
            model_used=model_used,
            tokens_used=tokens_used,
            response_time_ms=response_time_ms,
            language=language
        )
        db.add(chat_log)
        db.commit()
        db.refresh(chat_log)
        return chat_log

    @staticmethod
    def get_chat_log(db: Session, chat_id: int) -> ChatLog:
        """الحصول على سجل محادثة"""
        return db.query(ChatLog).filter(ChatLog.chat_id == chat_id).first()

    @staticmethod
    def update_chat_log_reply(
        db: Session,
        chat_id: int,
        reply_text: str,
        tokens_used: int = 0,
        response_time_ms: int = 0
    ) -> ChatLog:
        """تحديث رد على سجل محادثة"""
        chat_log = db.query(ChatLog).filter(ChatLog.chat_id == chat_id).first()
        if chat_log:
            chat_log.reply_text = reply_text
            chat_log.tokens_used = tokens_used
            chat_log.response_time_ms = response_time_ms
            chat_log.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(chat_log)
        return chat_log

    @staticmethod
    def get_user_chat_history(
        db: Session,
        user_id: int,
        limit: int = 50,
        offset: int = 0
    ) -> list:
        """الحصول على سجل محادثات المستخدم"""
        return (
            db.query(ChatLog)
            .filter(ChatLog.user_id == user_id, ChatLog.deleted_at.is_(None))
            .order_by(desc(ChatLog.created_at))
            .limit(limit)
            .offset(offset)
            .all()
        )

    @staticmethod
    def get_order_chat_history(
        db: Session,
        order_id: int,
        limit: int = 50
    ) -> list:
        """الحصول على محادثات متعلقة بأمر عمل معين"""
        return (
            db.query(ChatLog)
            .filter(ChatLog.order_id == order_id, ChatLog.deleted_at.is_(None))
            .order_by(desc(ChatLog.created_at))
            .limit(limit)
            .all()
        )

    @staticmethod
    def delete_chat_log(db: Session, chat_id: int) -> bool:
        """حذف سجل محادثة (soft delete)"""
        chat_log = db.query(ChatLog).filter(ChatLog.chat_id == chat_id).first()
        if chat_log:
            chat_log.deleted_at = datetime.utcnow()
            db.commit()
            return True
        return False


class ChatSessionsCRUD:
    """عمليات CRUD لجلسات المحادثة"""

    @staticmethod
    def create_session(
        db: Session,
        user_id: int,
        order_id: int = None,
        session_title: str = None
    ) -> ChatSession:
        """إنشاء جلسة محادثة جديدة"""
        session = ChatSession(
            user_id=user_id,
            order_id=order_id,
            session_title=session_title or f"جلسة محادثة - {datetime.utcnow().strftime('%Y-%m-%d %H:%M')}"
        )
        db.add(session)
        db.commit()
        db.refresh(session)
        return session

    @staticmethod
    def get_session(db: Session, session_id: int) -> ChatSession:
        """الحصول على جلسة محادثة"""
        return db.query(ChatSession).filter(ChatSession.session_id == session_id).first()

    @staticmethod
    def get_active_user_sessions(
        db: Session,
        user_id: int,
        limit: int = 10
    ) -> list:
        """الحصول على الجلسات النشطة للمستخدم"""
        return (
            db.query(ChatSession)
            .filter(ChatSession.user_id == user_id, ChatSession.is_active == True)
            .order_by(desc(ChatSession.created_at))
            .limit(limit)
            .all()
        )

    @staticmethod
    def close_session(db: Session, session_id: int) -> ChatSession:
        """إغلاق جلسة محادثة"""
        session = db.query(ChatSession).filter(ChatSession.session_id == session_id).first()
        if session:
            session.is_active = False
            session.closed_at = datetime.utcnow()
            db.commit()
            db.refresh(session)
        return session


class AISystemPromptsCRUD:
    """عمليات CRUD لقوالب النظام"""

    @staticmethod
    def get_active_prompt(
        db: Session,
        language: str = "ar",
        tone: str = "professional"
    ) -> AISystemPrompt:
        """الحصول على قالب نظام نشط"""
        return (
            db.query(AISystemPrompt)
            .filter(
                AISystemPrompt.is_active == True,
                AISystemPrompt.language == language,
                AISystemPrompt.tone == tone
            )
            .order_by(desc(AISystemPrompt.version))
            .first()
        )

    @staticmethod
    def get_prompt_by_name(
        db: Session,
        name: str
    ) -> AISystemPrompt:
        """الحصول على قالب حسب الاسم"""
        return db.query(AISystemPrompt).filter(AISystemPrompt.name == name).first()

    @staticmethod
    def list_all_prompts(
        db: Session,
        language: str = None
    ) -> list:
        """قائمة بجميع القوالب"""
        query = db.query(AISystemPrompt)
        if language:
            query = query.filter(AISystemPrompt.language == language)
        return query.order_by(AISystemPrompt.name).all()


class ChatNotificationsCRUD:
    """عمليات CRUD لإشعارات المحادثة"""

    @staticmethod
    def create_notification(
        db: Session,
        chat_id: int,
        channel: str,
        message_body: str,
        recipient_email: str = None,
        recipient_phone: str = None,
        message_subject: str = None
    ) -> ChatNotificationLog:
        """إنشاء تسجيل إشعار جديد"""
        notification = ChatNotificationLog(
            chat_id=chat_id,
            channel=channel,
            recipient_email=recipient_email,
            recipient_phone=recipient_phone,
            message_subject=message_subject,
            message_body=message_body,
            status="pending"
        )
        db.add(notification)
        db.commit()
        db.refresh(notification)
        return notification

    @staticmethod
    def update_notification_status(
        db: Session,
        notification_id: int,
        status: str,
        error_message: str = None
    ) -> ChatNotificationLog:
        """تحديث حالة الإشعار"""
        notification = (
            db.query(ChatNotificationLog)
            .filter(ChatNotificationLog.notification_id == notification_id)
            .first()
        )
        if notification:
            notification.status = status
            if status == "sent":
                notification.sent_at = datetime.utcnow()
            if error_message:
                notification.error_message = error_message
            notification.attempt_count += 1
            db.commit()
            db.refresh(notification)
        return notification

    @staticmethod
    def get_failed_notifications(
        db: Session,
        limit: int = 100
    ) -> list:
        """الحصول على الإشعارات الفاشلة"""
        return (
            db.query(ChatNotificationLog)
            .filter(
                ChatNotificationLog.status == "failed",
                ChatNotificationLog.attempt_count < ChatNotificationLog.max_attempts
            )
            .order_by(ChatNotificationLog.created_at)
            .limit(limit)
            .all()
        )

    @staticmethod
    def get_chat_notifications(
        db: Session,
        chat_id: int
    ) -> list:
        """الحصول على إشعارات محادثة معينة"""
        return (
            db.query(ChatNotificationLog)
            .filter(ChatNotificationLog.chat_id == chat_id)
            .order_by(desc(ChatNotificationLog.created_at))
            .all()
        )


class AIAnalyticsCRUD:
    """عمليات CRUD لتحليلات الأداء"""

    @staticmethod
    def create_analytics(
        db: Session,
        chat_session_id: int,
        user_satisfaction_score: int = None,
        average_response_time_ms: int = None,
        total_interactions: int = 0,
        model_used: str = None,
        notes: str = None
    ) -> AIAnalytics:
        """إنشاء سجل تحليلي جديد"""
        analytics = AIAnalytics(
            chat_session_id=chat_session_id,
            user_satisfaction_score=user_satisfaction_score,
            average_response_time_ms=average_response_time_ms,
            total_interactions=total_interactions,
            model_used=model_used,
            notes=notes
        )
        db.add(analytics)
        db.commit()
        db.refresh(analytics)
        return analytics

    @staticmethod
    def get_daily_analytics(
        db: Session,
        days: int = 7
    ) -> dict:
        """الحصول على تحليلات اليومية"""
        start_date = datetime.utcnow() - timedelta(days=days)
        
        analytics = (
            db.query(AIAnalytics)
            .filter(AIAnalytics.created_at >= start_date)
            .all()
        )
        
        if not analytics:
            return {
                "total_sessions": 0,
                "avg_satisfaction": 0,
                "avg_response_time": 0,
                "total_interactions": 0
            }
        
        return {
            "total_sessions": len(analytics),
            "avg_satisfaction": sum([a.user_satisfaction_score for a in analytics if a.user_satisfaction_score]) / len([a for a in analytics if a.user_satisfaction_score]) if any([a.user_satisfaction_score for a in analytics]) else 0,
            "avg_response_time": sum([a.average_response_time_ms for a in analytics if a.average_response_time_ms]) / len([a for a in analytics if a.average_response_time_ms]) if any([a.average_response_time_ms for a in analytics]) else 0,
            "total_interactions": sum([a.total_interactions for a in analytics])
        }