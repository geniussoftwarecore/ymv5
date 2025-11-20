-- ============================================================================
-- Phase 19 - Client Events Logging
-- نظام تسجيل أحداث العميل (اختياري)
-- ============================================================================

-- Enable JSON extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- ENUMS
-- ============================================================================

CREATE TYPE client_event_type AS ENUM (
    'connection_lost',      -- فقدان الاتصال
    'connection_restored',  -- استعادة الاتصال
    'api_error',           -- خطأ API
    'timeout',             -- انتهاء المهلة الزمنية
    'offline_action',      -- إجراء بدون إنترنت
    'retry_attempt',       -- محاولة إعادة
    'retry_success',       -- نجاح إعادة المحاولة
    'offline_queue_sync',  -- مزامنة الطلبات المعلقة
    'theme_change',        -- تغيير الثيم
    'setting_change',      -- تغيير الإعدادات
    'performance_metric',  -- مقياس الأداء
    'user_action',         -- إجراء المستخدم
    'error'                -- خطأ عام
);

CREATE TYPE client_error_type AS ENUM (
    'network_error',
    'timeout_error',
    'validation_error',
    'auth_error',
    'permission_error',
    'not_found_error',
    'server_error',
    'unknown_error'
);

-- ============================================================================
-- TABLES
-- ============================================================================

-- جدول أحداث العميل
CREATE TABLE IF NOT EXISTS client_events (
    id BIGSERIAL PRIMARY KEY,
    event_id UUID NOT NULL UNIQUE DEFAULT uuid_generate_v4(),
    user_id INT,
    
    -- Event Details
    event_type client_event_type NOT NULL,
    event_name VARCHAR(255) NOT NULL,
    description TEXT,
    
    -- Connection Info
    connectivity_status VARCHAR(50),          -- 'connected', 'disconnected', 'restoring'
    connectivity_duration_seconds INT,         -- مدة القطع بالثواني
    
    -- Error Info (إذا كان حدث خطأ)
    error_type client_error_type,
    error_message TEXT,
    error_message_ar TEXT,
    error_status_code INT,
    error_details JSONB,                      -- تفاصيل إضافية
    
    -- Request Info
    http_method VARCHAR(10),
    endpoint VARCHAR(500),
    query_params JSONB,
    request_body JSONB,
    response_status_code INT,
    response_body JSONB,
    
    -- Performance Metrics
    duration_ms INT,                          -- مدة الطلب بالميلي ثانية
    memory_usage_mb FLOAT,
    battery_percentage INT,
    
    -- Device & Network Info
    device_type VARCHAR(50),                  -- 'mobile', 'web', 'tablet'
    os_type VARCHAR(50),                      -- 'ios', 'android', 'web'
    app_version VARCHAR(20),
    network_type VARCHAR(50),                 -- 'wifi', 'cellular', 'none'
    signal_strength INT,
    
    -- UI State
    screen_name VARCHAR(255),
    theme_mode VARCHAR(20),                   -- 'light', 'dark', 'system'
    is_offline_mode BOOLEAN DEFAULT FALSE,
    
    -- Metadata
    retry_count INT DEFAULT 0,
    was_successful BOOLEAN,
    session_id VARCHAR(255),
    user_agent TEXT,
    ip_address INET,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT fk_client_events_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(id) 
        ON DELETE SET NULL
);

-- جدول نسخ احتياطية من الطلبات المعلقة
CREATE TABLE IF NOT EXISTS offline_queue (
    id BIGSERIAL PRIMARY KEY,
    queue_id UUID NOT NULL UNIQUE DEFAULT uuid_generate_v4(),
    user_id INT,
    
    -- Request Details
    http_method VARCHAR(10) NOT NULL,
    endpoint VARCHAR(500) NOT NULL,
    request_body JSONB,
    query_params JSONB,
    headers JSONB,
    
    -- Status
    is_processed BOOLEAN DEFAULT FALSE,
    processed_at TIMESTAMP WITH TIME ZONE,
    processing_error TEXT,
    
    -- Retry Info
    retry_count INT DEFAULT 0,
    last_retry_at TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_offline_queue_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(id) 
        ON DELETE CASCADE
);

-- ============================================================================
-- INDEXES
-- ============================================================================

CREATE INDEX idx_client_events_user_id ON client_events(user_id);
CREATE INDEX idx_client_events_event_type ON client_events(event_type);
CREATE INDEX idx_client_events_created_at ON client_events(created_at DESC);
CREATE INDEX idx_client_events_event_id ON client_events(event_id);
CREATE INDEX idx_client_events_session_id ON client_events(session_id);
CREATE INDEX idx_client_events_error_type ON client_events(error_type) WHERE error_type IS NOT NULL;

CREATE INDEX idx_offline_queue_user_id ON offline_queue(user_id);
CREATE INDEX idx_offline_queue_is_processed ON offline_queue(is_processed);
CREATE INDEX idx_offline_queue_created_at ON offline_queue(created_at DESC);

-- ============================================================================
-- VIEWS
-- ============================================================================

-- عرض ملخص الأحداث اليومية
CREATE OR REPLACE VIEW daily_client_events_summary AS
SELECT
    DATE(created_at) as event_date,
    user_id,
    event_type,
    error_type,
    COUNT(*) as event_count,
    COUNT(CASE WHEN was_successful THEN 1 END) as successful_count,
    AVG(CASE WHEN duration_ms IS NOT NULL THEN duration_ms ELSE 0 END) as avg_duration_ms,
    MAX(CASE WHEN error_type IS NOT NULL THEN 1 ELSE 0 END) as has_errors
FROM client_events
GROUP BY DATE(created_at), user_id, event_type, error_type
ORDER BY event_date DESC, user_id;

-- عرض الأخطاء المتكررة
CREATE OR REPLACE VIEW recurring_errors AS
SELECT
    error_type,
    error_message,
    endpoint,
    COUNT(*) as error_count,
    COUNT(DISTINCT user_id) as affected_users,
    MAX(created_at) as latest_occurrence,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM client_events WHERE error_type IS NOT NULL), 2) as error_percentage
FROM client_events
WHERE error_type IS NOT NULL
GROUP BY error_type, error_message, endpoint
ORDER BY error_count DESC;

-- عرض حالة الاتصال المتكررة
CREATE OR REPLACE VIEW connectivity_issues AS
SELECT
    DATE(created_at) as issue_date,
    connectivity_status,
    COUNT(*) as event_count,
    COUNT(DISTINCT user_id) as affected_users,
    AVG(connectivity_duration_seconds) as avg_duration_seconds,
    MAX(connectivity_duration_seconds) as max_duration_seconds
FROM client_events
WHERE connectivity_status IN ('disconnected', 'restoring')
GROUP BY DATE(created_at), connectivity_status
ORDER BY issue_date DESC;

-- عرض ملخص الطلبات المعلقة
CREATE OR REPLACE VIEW offline_queue_summary AS
SELECT
    user_id,
    http_method,
    COUNT(*) as pending_count,
    COUNT(CASE WHEN retry_count > 0 THEN 1 END) as retried_count,
    MAX(created_at) as oldest_pending,
    MIN(created_at) as newest_pending
FROM offline_queue
WHERE is_processed = FALSE
GROUP BY user_id, http_method;

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- دالة لحذف الأحداث القديمة
CREATE OR REPLACE FUNCTION cleanup_old_events()
RETURNS void AS $$
BEGIN
    -- Delete events older than 30 days
    DELETE FROM client_events
    WHERE created_at < NOW() - INTERVAL '30 days';
    
    -- Delete processed offline queue items older than 7 days
    DELETE FROM offline_queue
    WHERE is_processed = TRUE
    AND processed_at < NOW() - INTERVAL '7 days';
    
    RAISE NOTICE 'Old events cleaned up';
END;
$$ LANGUAGE plpgsql;

-- دالة لحساب إحصائيات الأداء
CREATE OR REPLACE FUNCTION get_performance_stats(user_id_param INT, days INT DEFAULT 7)
RETURNS TABLE (
    total_requests BIGINT,
    avg_response_time_ms NUMERIC,
    error_rate NUMERIC,
    successful_requests BIGINT,
    failed_requests BIGINT,
    most_common_error TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(*)::BIGINT as total_requests,
        AVG(duration_ms)::NUMERIC as avg_response_time_ms,
        ROUND(100.0 * COUNT(CASE WHEN error_type IS NOT NULL THEN 1 END) / COUNT(*), 2)::NUMERIC as error_rate,
        COUNT(CASE WHEN was_successful THEN 1 END)::BIGINT as successful_requests,
        COUNT(CASE WHEN was_successful = FALSE THEN 1 END)::BIGINT as failed_requests,
        (SELECT error_type::TEXT FROM client_events 
         WHERE user_id = user_id_param 
         AND created_at >= NOW() - INTERVAL '1 day' * days
         GROUP BY error_type 
         ORDER BY COUNT(*) DESC 
         LIMIT 1) as most_common_error
    FROM client_events
    WHERE user_id = user_id_param
    AND created_at >= NOW() - INTERVAL '1 day' * days;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- تحديث تاريخ التعديل في جدول الطلبات المعلقة
CREATE OR REPLACE FUNCTION update_offline_queue_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER offline_queue_update_timestamp
BEFORE UPDATE ON offline_queue
FOR EACH ROW
EXECUTE FUNCTION update_offline_queue_updated_at();

-- ============================================================================
-- SCHEDULED MAINTENANCE
-- ============================================================================

-- يجب تشغيل هذه الدالة دورياً (مثلاً مرة يومياً):
-- SELECT cleanup_old_events();

-- ============================================================================
-- SAMPLE DATA & DOCUMENTATION
-- ============================================================================

/*
مثال على إضافة حدث:
INSERT INTO client_events (
    user_id, event_type, event_name, connectivity_status,
    error_type, error_message, endpoint, http_method,
    duration_ms, device_type, os_type, was_successful
) VALUES (
    1, 'api_error', 'Failed to fetch guidance', 'connected',
    'timeout_error', 'Request timeout after 15s', '/api/v1/guidance/123',
    'GET', 15000, 'mobile', 'android', FALSE
);

مثال على الاستعلام عن الأخطاء:
SELECT * FROM recurring_errors ORDER BY error_count DESC LIMIT 10;

مثال على الحصول على إحصائيات الأداء:
SELECT * FROM get_performance_stats(user_id := 1, days := 7);

مثال على عرض الطلبات المعلقة:
SELECT * FROM offline_queue_summary WHERE user_id = 1;
*/