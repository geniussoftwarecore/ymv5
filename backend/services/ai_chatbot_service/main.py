# ================================
# خدمة الدردشة بالذكاء الاصطناعي
# AI Chatbot Service - FastAPI Application
# ================================

import os
import time
from datetime import datetime
from typing import List, Optional

from fastapi import FastAPI, Depends, HTTPException, BackgroundTasks
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from database import get_db, init_db, health_check
from crud import (
    ChatLogsCRUD,
    ChatSessionsCRUD,
    AISystemPromptsCRUD,
    ChatNotificationsCRUD,
    AIAnalyticsCRUD
)
from openai_handler import ChatGPTHandler
from notification_handler import NotificationService

# ================================
# تهيئة التطبيق
# ================================

app = FastAPI(
    title="AI Chatbot Service - خدمة الدردشة الذكية",
    version="1.0.0",
    description="خدمة تكامل ChatGPT مع القدرة على الإشعارات متعددة القنوات"
)

# تهيئة الخدمات
chatgpt_handler = ChatGPTHandler()
notification_service = NotificationService()


# ================================
# نماذج Pydantic للتحقق من البيانات
# ================================

class ChatMessageRequest(BaseModel):
    """طلب رسالة محادثة"""
    user_id: int
    order_id: Optional[int] = None
    message_text: str = Field(..., min_length=1, max_length=2000)
    session_id: Optional[int] = None
    language: str = Field(default="ar", pattern="^(ar|en)$")
    role: str = Field(default="customer")


class SendNotificationRequest(BaseModel):
    """طلب إرسال إشعار"""
    chat_id: int
    recipient_email: Optional[str] = None
    recipient_phone: Optional[str] = None
    message_subject: Optional[str] = None
    channels: List[str] = Field(default=["email", "whatsapp"])


class ChatResponseModel(BaseModel):
    """نموذج رد المحادثة"""
    chat_id: int
    message_text: str
    reply_text: str
    model_used: str
    tokens_used: int
    response_time_ms: int
    language: str
    created_at: str


class SessionListRequest(BaseModel):
    """طلب قائمة الجلسات"""
    user_id: int
    limit: int = Field(default=10, ge=1, le=100)


# ================================
# نقاط النهاية - Endpoints
# ================================

@app.get("/health")
async def health_check_endpoint():
    """فحص صحة الخدمة"""
    db_health = health_check()
    api_health = ChatGPTHandler.validate_api_key()
    
    return {
        "status": "healthy" if (db_health and api_health) else "degraded",
        "database": "ok" if db_health else "error",
        "openai_api": "ok" if api_health else "error",
        "timestamp": datetime.utcnow().isoformat()
    }


@app.post("/api/v1/chat/send")
async def send_chat_message(
    request: ChatMessageRequest,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    """
    إرسال رسالة محادثة وتلقي رد من ChatGPT
    
    POST /api/v1/chat/send
    {
        "user_id": 1,
        "message_text": "مرحبا، كم تكلفة صيانة السيارة؟",
        "language": "ar",
        "role": "customer"
    }
    """
    try:
        # الحصول على قالب النظام
        system_prompt_obj = AISystemPromptsCRUD.get_active_prompt(
            db,
            language=request.language,
            tone="professional"
        )
        
        if not system_prompt_obj:
            raise HTTPException(
                status_code=400,
                detail=f"لا يوجد قالب نظام نشط للغة {request.language}"
            )
        
        system_prompt = system_prompt_obj.system_prompt
        
        # إنشاء سجل المحادثة الأولي
        chat_log = ChatLogsCRUD.create_chat_log(
            db,
            user_id=request.user_id,
            order_id=request.order_id,
            role=request.role,
            message_text=request.message_text,
            language=request.language
        )
        
        # توليد رد من ChatGPT
        start_time = time.time()
        reply_text, tokens_used, response_time_ms = chatgpt_handler.generate_response(
            user_message=request.message_text,
            system_prompt=system_prompt,
            language=request.language
        )
        
        # تحديث سجل المحادثة برد ChatGPT
        chat_log = ChatLogsCRUD.update_chat_log_reply(
            db,
            chat_log.chat_id,
            reply_text,
            tokens_used,
            response_time_ms
        )
        
        # إرسال الإشعارات في الخلفية إذا تم توفير بيانات المراسلة
        if request.order_id:
            background_tasks.add_task(
                send_notifications_background,
                chat_log.chat_id,
                reply_text,
                request.user_id
            )
        
        return {
            "success": True,
            "chat_id": chat_log.chat_id,
            "message_text": request.message_text,
            "reply_text": reply_text,
            "model_used": chatgpt_handler.model,
            "tokens_used": tokens_used,
            "response_time_ms": response_time_ms,
            "language": request.language,
            "created_at": chat_log.created_at.isoformat()
        }
        
    except HTTPException as e:
        raise e
    except Exception as e:
        print(f"❌ خطأ في إرسال الرسالة: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=f"خطأ في معالجة الرسالة: {str(e)}"
        )


@app.post("/api/v1/chat/notify")
async def send_chat_notification(
    request: SendNotificationRequest,
    db: Session = Depends(get_db)
):
    """
    إرسال إشعار بالرد عبر قنوات متعددة
    
    POST /api/v1/chat/notify
    {
        "chat_id": 1,
        "recipient_email": "customer@example.com",
        "recipient_phone": "+967123456789",
        "channels": ["email", "whatsapp"]
    }
    """
    try:
        # الحصول على سجل المحادثة
        chat_log = ChatLogsCRUD.get_chat_log(db, request.chat_id)
        if not chat_log:
            raise HTTPException(
                status_code=404,
                detail="سجل المحادثة غير موجود"
            )
        
        if not chat_log.reply_text:
            raise HTTPException(
                status_code=400,
                detail="لا يوجد رد لإرساله"
            )
        
        # إرسال الإشعارات
        results = await notification_service.send_multi_channel_notification(
            recipient_email=request.recipient_email,
            recipient_phone=request.recipient_phone,
            message_subject=request.message_subject or "رد من مركز الصيانة",
            message_body=chat_log.reply_text,
            channels=request.channels
        )
        
        # تسجيل الإشعارات في قاعدة البيانات
        for channel, result in results.items():
            if channel != "error":
                ChatNotificationsCRUD.create_notification(
                    db,
                    chat_id=request.chat_id,
                    channel=channel,
                    message_body=chat_log.reply_text,
                    recipient_email=request.recipient_email if channel == "email" else None,
                    recipient_phone=request.recipient_phone if channel in ["whatsapp", "sms"] else None,
                    message_subject=request.message_subject
                )
        
        return {
            "success": True,
            "chat_id": request.chat_id,
            "notification_results": results,
            "timestamp": datetime.utcnow().isoformat()
        }
        
    except HTTPException as e:
        raise e
    except Exception as e:
        print(f"❌ خطأ في إرسال الإشعارات: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=f"خطأ في إرسال الإشعارات: {str(e)}"
        )


@app.get("/api/v1/chat/{chat_id}")
async def get_chat_message(
    chat_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على سجل محادثة محدد"""
    try:
        chat_log = ChatLogsCRUD.get_chat_log(db, chat_id)
        if not chat_log:
            raise HTTPException(status_code=404, detail="سجل المحادثة غير موجود")
        
        return chat_log.to_dict()
        
    except HTTPException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/v1/chat/user/{user_id}/history")
async def get_user_chat_history(
    user_id: int,
    limit: int = 50,
    offset: int = 0,
    db: Session = Depends(get_db)
):
    """الحصول على سجل محادثات المستخدم"""
    try:
        chats = ChatLogsCRUD.get_user_chat_history(
            db,
            user_id,
            limit=limit,
            offset=offset
        )
        
        return {
            "user_id": user_id,
            "total": len(chats),
            "chats": [chat.to_dict() for chat in chats]
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/v1/chat/order/{order_id}/history")
async def get_order_chat_history(
    order_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على محادثات متعلقة بأمر عمل"""
    try:
        chats = ChatLogsCRUD.get_order_chat_history(db, order_id)
        
        return {
            "order_id": order_id,
            "total": len(chats),
            "chats": [chat.to_dict() for chat in chats]
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/v1/sessions/{user_id}")
async def get_user_sessions(
    user_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على جلسات المستخدم"""
    try:
        sessions = ChatSessionsCRUD.get_active_user_sessions(db, user_id)
        
        return {
            "user_id": user_id,
            "total": len(sessions),
            "sessions": [session.to_dict() for session in sessions]
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/v1/sessions")
async def create_session(
    request: SessionListRequest,
    db: Session = Depends(get_db)
):
    """إنشاء جلسة محادثة جديدة"""
    try:
        session = ChatSessionsCRUD.create_session(
            db,
            user_id=request.user_id,
            session_title=f"جلسة - {datetime.utcnow().strftime('%Y-%m-%d %H:%M')}"
        )
        
        return {
            "success": True,
            "session": session.to_dict()
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/v1/analytics/daily")
async def get_daily_analytics(
    days: int = 7,
    db: Session = Depends(get_db)
):
    """الحصول على تحليلات يومية"""
    try:
        analytics = AIAnalyticsCRUD.get_daily_analytics(db, days)
        
        return {
            "period_days": days,
            "analytics": analytics,
            "timestamp": datetime.utcnow().isoformat()
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ================================
# مهام الخلفية
# ================================

async def send_notifications_background(
    chat_id: int,
    message_body: str,
    user_id: int
):
    """إرسال الإشعارات في الخلفية"""
    try:
        # يمكن إضافة منطق إرسال الإشعارات هنا
        print(f"✅ إرسال الإشعارات للمحادثة {chat_id}")
    except Exception as e:
        print(f"❌ خطأ في إرسال الإشعارات: {str(e)}")


# ================================
# حدث البدء
# ================================

@app.on_event("startup")
async def startup_event():
    """عند بدء التطبيق"""
    try:
        print("🚀 بدء خدمة الدردشة الذكية...")
        init_db()
        
        # التحقق من مفتاح OpenAI API
        if not ChatGPTHandler.validate_api_key():
            print("⚠️ تحذير: مفتاح OpenAI API غير صحيح")
        else:
            print("✅ تم التحقق من مفتاح OpenAI API بنجاح")
        
        print("✅ خدمة الدردشة الذكية جاهزة!")
    except Exception as e:
        print(f"❌ خطأ في بدء التطبيق: {str(e)}")


@app.on_event("shutdown")
async def shutdown_event():
    """عند إيقاف التطبيق"""
    print("👋 إيقاف خدمة الدردشة الذكية...")


# ================================
# معالج الأخطاء العام
# ================================

@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    """معالج أخطاء HTTP"""
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": True,
            "message": exc.detail,
            "timestamp": datetime.utcnow().isoformat()
        }
    )


@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    """معالج الأخطاء العامة"""
    print(f"❌ خطأ غير متوقع: {str(exc)}")
    return JSONResponse(
        status_code=500,
        content={
            "error": True,
            "message": "حدث خطأ داخلي في الخادم",
            "timestamp": datetime.utcnow().isoformat()
        }
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8009,
        log_level="info"
    )