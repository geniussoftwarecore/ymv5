-- ================================
-- مرحلة سابعة: تكامل الذكاء الاصطناعي (ChatGPT)
-- Phase 7: AI ChatGPT Integration - Complete Schema
-- ================================

-- ================================
-- جدول سجلات المحادثات
-- Chat Logs Table
-- ================================
CREATE TABLE IF NOT EXISTS chat_logs (
    chat_id BIGSERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    order_id INTEGER REFERENCES work_orders(id) ON DELETE SET NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'customer',
    -- دور المستخدم: customer, sales_agent, support_agent, admin
    message_text TEXT NOT NULL,
    -- محتوى الرسالة من المستخدم
    reply_text TEXT,
    -- محتوى الرد من ChatGPT
    model_used VARCHAR(50) DEFAULT 'gpt-3.5-turbo',
    -- النموذج المستخدم
    tokens_used INTEGER DEFAULT 0,
    -- عدد التوكنات المستخدمة
    response_time_ms INTEGER DEFAULT 0,
    -- وقت الاستجابة بالميلي ثانية
    language VARCHAR(10) DEFAULT 'ar',
    -- اللغة المستخدمة
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_order_id (order_id),
    INDEX idx_role (role),
    INDEX idx_created_at (created_at),
    INDEX idx_language (language)
);

-- ================================
-- جدول حوارات المستخدمين
-- Chat Sessions Table
-- ================================
CREATE TABLE IF NOT EXISTS chat_sessions (
    session_id BIGSERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    order_id INTEGER REFERENCES work_orders(id) ON DELETE SET NULL,
    session_title VARCHAR(255),
    -- عنوان الجلسة (مثل: استفسار عن السيارة)
    total_messages INTEGER DEFAULT 0,
    total_replies INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    closed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_order_id (order_id),
    INDEX idx_is_active (is_active),
    INDEX idx_created_at (created_at)
);

-- ================================
-- جدول قوالب نظام الذكاء الاصطناعي
-- AI System Prompts Table
-- ================================
CREATE TABLE IF NOT EXISTS ai_system_prompts (
    prompt_id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    -- اسم القالب
    description TEXT,
    system_prompt TEXT NOT NULL,
    -- رسالة النظام (System Message)
    tone VARCHAR(50) DEFAULT 'professional',
    -- النبرة: professional, friendly, formal
    language VARCHAR(10) DEFAULT 'ar',
    is_active BOOLEAN DEFAULT TRUE,
    version INTEGER DEFAULT 1,
    created_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_is_active (is_active),
    INDEX idx_language (language)
);

-- ================================
-- جدول سجل الإشعارات المرتبطة بالمحادثات
-- Chat Notification Log Table
-- ================================
CREATE TABLE IF NOT EXISTS chat_notifications_log (
    notification_id BIGSERIAL PRIMARY KEY,
    chat_id BIGINT NOT NULL REFERENCES chat_logs(chat_id) ON DELETE CASCADE,
    channel VARCHAR(50) NOT NULL,
    -- القناة: email, whatsapp, sms
    recipient_email VARCHAR(255),
    recipient_phone VARCHAR(20),
    message_subject VARCHAR(255),
    message_body TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    -- الحالة: pending, sent, failed
    attempt_count INTEGER DEFAULT 0,
    max_attempts INTEGER DEFAULT 3,
    error_message TEXT,
    sent_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_chat_id (chat_id),
    INDEX idx_channel (channel),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- ================================
-- جدول مراقبة الأداء والتحليلات
-- AI Performance Analytics Table
-- ================================
CREATE TABLE IF NOT EXISTS ai_analytics (
    analytics_id BIGSERIAL PRIMARY KEY,
    chat_session_id BIGINT REFERENCES chat_sessions(session_id) ON DELETE SET NULL,
    user_satisfaction_score INTEGER,
    -- درجة رضا العميل من 1-5
    average_response_time_ms INTEGER,
    total_interactions INTEGER,
    model_used VARCHAR(50),
    date_recorded DATE DEFAULT CURRENT_DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_chat_session_id (chat_session_id),
    INDEX idx_date_recorded (date_recorded)
);

-- ================================
-- Trigger لتحديث updated_at في chat_logs
-- Update Trigger for chat_logs
-- ================================
CREATE OR REPLACE FUNCTION update_chat_logs_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_chat_logs_timestamp ON chat_logs;
CREATE TRIGGER trigger_update_chat_logs_timestamp
BEFORE UPDATE ON chat_logs
FOR EACH ROW
EXECUTE FUNCTION update_chat_logs_timestamp();

-- ================================
-- Trigger لتحديث updated_at في chat_sessions
-- Update Trigger for chat_sessions
-- ================================
CREATE OR REPLACE FUNCTION update_chat_sessions_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_chat_sessions_timestamp ON chat_sessions;
CREATE TRIGGER trigger_update_chat_sessions_timestamp
BEFORE UPDATE ON chat_sessions
FOR EACH ROW
EXECUTE FUNCTION update_chat_sessions_timestamp();

-- ================================
-- Trigger لتحديث updated_at في ai_system_prompts
-- Update Trigger for ai_system_prompts
-- ================================
CREATE OR REPLACE FUNCTION update_ai_system_prompts_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_ai_system_prompts_timestamp ON ai_system_prompts;
CREATE TRIGGER trigger_update_ai_system_prompts_timestamp
BEFORE UPDATE ON ai_system_prompts
FOR EACH ROW
EXECUTE FUNCTION update_ai_system_prompts_timestamp();

-- ================================
-- Trigger لتحديث عدد الرسائل في جلسة المحادثة
-- Message Counter Trigger
-- ================================
CREATE OR REPLACE FUNCTION update_session_message_count()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE chat_sessions
    SET total_messages = (
        SELECT COUNT(*) FROM chat_logs
        WHERE session_id = NEW.session_id
    ),
    total_replies = (
        SELECT COUNT(*) FROM chat_logs
        WHERE session_id = NEW.session_id AND reply_text IS NOT NULL
    )
    WHERE session_id = NEW.session_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_session_message_count ON chat_logs;
CREATE TRIGGER trigger_update_session_message_count
AFTER INSERT OR UPDATE ON chat_logs
FOR EACH ROW
EXECUTE FUNCTION update_session_message_count();

-- ================================
-- Views للتحليلات والتقارير
-- Analytics and Reporting Views
-- ================================

-- العرض: ملخص جلسات المحادثة
-- View: Chat Sessions Summary
CREATE OR REPLACE VIEW chat_sessions_summary AS
SELECT
    cs.session_id,
    cs.user_id,
    u.full_name as user_name,
    cs.order_id,
    cs.session_title,
    cs.total_messages,
    cs.total_replies,
    cs.is_active,
    cs.created_at,
    cs.closed_at,
    (SELECT COUNT(*) FROM chat_notifications_log cnl
     JOIN chat_logs cl ON cnl.chat_id = cl.chat_id
     WHERE cl.session_id = cs.session_id) as notifications_sent,
    (SELECT AVG(tokens_used) FROM chat_logs
     WHERE session_id = cs.session_id) as avg_tokens_per_message
FROM chat_sessions cs
JOIN users u ON cs.user_id = u.id
ORDER BY cs.created_at DESC;

-- العرض: تحليل كفاءة النماذج
-- View: Model Performance Analysis
CREATE OR REPLACE VIEW model_performance_analysis AS
SELECT
    cl.model_used,
    cl.language,
    COUNT(*) as total_interactions,
    AVG(cl.response_time_ms) as avg_response_time,
    AVG(cl.tokens_used) as avg_tokens_used,
    MIN(cl.response_time_ms) as min_response_time,
    MAX(cl.response_time_ms) as max_response_time,
    COUNT(CASE WHEN cl.reply_text IS NOT NULL THEN 1 END) as successful_replies
FROM chat_logs cl
GROUP BY cl.model_used, cl.language
ORDER BY total_interactions DESC;

-- العرض: حالة الإشعارات المرسلة
-- View: Notification Delivery Status
CREATE OR REPLACE VIEW notification_delivery_status AS
SELECT
    cnl.chat_id,
    cnl.channel,
    cnl.status,
    COUNT(*) as count,
    AVG(EXTRACT(EPOCH FROM (cnl.sent_at - cnl.created_at))) as avg_delivery_time_sec
FROM chat_notifications_log cnl
WHERE cnl.created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY cnl.chat_id, cnl.channel, cnl.status
ORDER BY cnl.created_at DESC;

-- ================================
-- بيانات أولية: قوالب النظام الافتراضية
-- Sample Data: Default System Prompts
-- ================================

INSERT INTO ai_system_prompts (name, description, system_prompt, tone, language, is_active)
VALUES
(
    'customer_support_ar',
    'قالب دعم العملاء - العربية',
    'أنت وكيل خدمة عملاء محترف في مركز صيانة السيارات الهجين يمن. تتحدث باللغة العربية بشكل احترافي ومهذب. ركز على حل مشاكل العملاء وتقديم معلومات دقيقة عن الخدمات والصيانة. كن ودياً وفعالاً في تقديم المساعدة. تجنب المعلومات الحساسة والشخصية.',
    'professional',
    'ar',
    TRUE
),
(
    'sales_support_ar',
    'قالب دعم المبيعات - العربية',
    'أنت مستشار مبيعات خبير في مركز صيانة السيارات. تتحدث باللغة العربية بطلاقة. ركز على تقديم عروض خاصة وشرح الخدمات المتاحة وحل استفسارات العملاء عن الأسعار والباقات. كن ايجابياً وركز على قيمة الخدمة.',
    'friendly',
    'ar',
    TRUE
),
(
    'technical_support_ar',
    'قالب الدعم التقني - العربية',
    'أنت متخصص دعم تقني في مركز الصيانة. تتحدث باللغة العربية بدقة تقنية. ركز على شرح المشاكل التقنية للسيارات وحلولها. استخدم مصطلحات تقنية مناسبة وكن واضحاً وصريحاً. قدم خطوات عملية للحل.',
    'formal',
    'ar',
    TRUE
),
(
    'customer_support_en',
    'Customer Support - English',
    'You are a professional customer service agent at Yemen Hybrid Vehicle Maintenance Center. Speak English professionally and courteously. Focus on solving customer problems and providing accurate information about services and maintenance. Be friendly and efficient in providing assistance. Avoid sensitive personal information.',
    'professional',
    'en',
    TRUE
);

-- ================================
-- بيانات أولية: جلسات اختبار
-- Sample Data: Test Chat Sessions
-- ================================

-- INSERT INTO chat_sessions (user_id, session_title, is_active)
-- SELECT id, 'جلسة اختبار - Test Session', TRUE
-- FROM users LIMIT 1;

-- ================================
-- الصلاحيات والفهارس الإضافية
-- Additional Indexes for Performance
-- ================================

CREATE INDEX IF NOT EXISTS idx_chat_logs_user_order ON chat_logs(user_id, order_id);
CREATE INDEX IF NOT EXISTS idx_chat_logs_model_language ON chat_logs(model_used, language);
CREATE INDEX IF NOT EXISTS idx_chat_sessions_user ON chat_sessions(user_id, is_active);
CREATE INDEX IF NOT EXISTS idx_chat_notifications_status ON chat_notifications_log(status, created_at);

-- ================================
-- تم الانتهاء من المرحلة السابعة
-- Phase 7 Schema Initialization Complete
-- ================================