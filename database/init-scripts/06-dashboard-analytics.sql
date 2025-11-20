-- لوحة التحكم والتحليلات
-- Dashboard & Analytics Tables

-- جدول سجل الإشعارات
CREATE TABLE IF NOT EXISTS analytics.notification_logs (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    user_id INTEGER NOT NULL REFERENCES user_management.users(id),
    recipient_id INTEGER NOT NULL REFERENCES user_management.users(id),
    
    -- نوع الإشعار
    notification_type VARCHAR(50) NOT NULL, -- 'SMS', 'EMAIL', 'WHATSAPP', 'IN_APP'
    subject VARCHAR(255),
    message TEXT NOT NULL,
    
    -- حالة الإرسال
    status VARCHAR(30) DEFAULT 'Pending', -- 'Pending', 'Sent', 'Failed', 'Read'
    sent_at TIMESTAMP WITH TIME ZONE,
    read_at TIMESTAMP WITH TIME ZONE,
    
    -- معلومات إضافية
    related_to VARCHAR(50), -- 'work_order', 'quote', 'payment', 'system'
    related_id INTEGER,
    metadata JSONB,
    
    -- التتبع
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_notification_user (user_id),
    INDEX idx_notification_recipient (recipient_id),
    INDEX idx_notification_status (status),
    INDEX idx_notification_type (notification_type),
    INDEX idx_notification_created (created_at)
);

-- جدول سجل الإيرادات والمدفوعات
CREATE TABLE IF NOT EXISTS analytics.revenue_records (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    -- المرجع
    work_order_id INTEGER REFERENCES work_orders.work_orders(id),
    quote_id INTEGER,
    customer_id INTEGER NOT NULL REFERENCES user_management.users(id),
    
    -- الإيرادات
    service_type VARCHAR(100), -- 'Labor', 'Parts', 'Consultation', 'Maintenance'
    amount DECIMAL(12,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'YER',
    
    -- الحالة
    status VARCHAR(30) DEFAULT 'Pending', -- 'Pending', 'Partial', 'Paid', 'Refunded'
    payment_method VARCHAR(50), -- 'Cash', 'Bank Transfer', 'Card', 'Check'
    
    -- التواريخ
    invoice_date DATE NOT NULL,
    payment_date DATE,
    due_date DATE,
    
    -- تفاصيل إضافية
    notes TEXT,
    tax_amount DECIMAL(12,2) DEFAULT 0.00,
    discount_amount DECIMAL(12,2) DEFAULT 0.00,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_revenue_customer (customer_id),
    INDEX idx_revenue_status (status),
    INDEX idx_revenue_date (invoice_date),
    INDEX idx_revenue_work_order (work_order_id)
);

-- جدول سجل الأعطال الشائعة
CREATE TABLE IF NOT EXISTS analytics.fault_logs (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id),
    fault_name VARCHAR(255) NOT NULL,
    fault_category VARCHAR(100), -- 'Engine', 'Transmission', 'Electrical', 'Suspension', etc.
    fault_description TEXT,
    
    -- التصنيف
    severity VARCHAR(30), -- 'Low', 'Medium', 'High', 'Critical'
    frequency_count INTEGER DEFAULT 1, -- كم مرة تكررت هذه العطلة
    
    -- الحل
    resolution_time INTEGER, -- بالدقائق
    resolved_at TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_fault_category (fault_category),
    INDEX idx_fault_severity (severity),
    INDEX idx_fault_created (created_at)
);

-- جدول أداء الفنيين
CREATE TABLE IF NOT EXISTS analytics.technician_performance (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    technician_id INTEGER NOT NULL REFERENCES user_management.users(id),
    
    -- المقاييس
    total_tasks_assigned INTEGER DEFAULT 0,
    total_tasks_completed INTEGER DEFAULT 0,
    total_tasks_pending INTEGER DEFAULT 0,
    
    completion_rate DECIMAL(5,2) DEFAULT 0.00, -- نسبة الإنجاز
    avg_completion_time INTEGER DEFAULT 0, -- بالدقائق
    avg_rating DECIMAL(3,2) DEFAULT 0.00,
    
    -- الجودة
    work_quality_score DECIMAL(5,2) DEFAULT 0.00,
    customer_satisfaction_score DECIMAL(5,2) DEFAULT 0.00,
    on_time_completion_rate DECIMAL(5,2) DEFAULT 0.00,
    
    -- المالية
    total_revenue_generated DECIMAL(12,2) DEFAULT 0.00,
    total_labor_cost DECIMAL(12,2) DEFAULT 0.00,
    
    -- الفترة الزمنية
    period_start_date DATE NOT NULL,
    period_end_date DATE NOT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_technician (technician_id),
    INDEX idx_performance_period (period_start_date, period_end_date)
);

-- جدول قياس الأداء اليومي
CREATE TABLE IF NOT EXISTS analytics.daily_metrics (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    metric_date DATE NOT NULL UNIQUE,
    
    -- أوامر العمل
    new_work_orders_count INTEGER DEFAULT 0,
    completed_work_orders_count INTEGER DEFAULT 0,
    pending_work_orders_count INTEGER DEFAULT 0,
    
    -- الفحوصات
    inspections_completed INTEGER DEFAULT 0,
    inspections_pending INTEGER DEFAULT 0,
    
    -- الإيرادات
    daily_revenue DECIMAL(12,2) DEFAULT 0.00,
    daily_expenses DECIMAL(12,2) DEFAULT 0.00,
    
    -- النشاط
    active_technicians INTEGER DEFAULT 0,
    active_customers INTEGER DEFAULT 0,
    
    -- الرسائل
    sms_sent_count INTEGER DEFAULT 0,
    email_sent_count INTEGER DEFAULT 0,
    whatsapp_sent_count INTEGER DEFAULT 0,
    
    -- المركبات
    vehicles_delivered_count INTEGER DEFAULT 0,
    vehicles_pending_count INTEGER DEFAULT 0,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_daily_metrics_date (metric_date)
);

-- جدول الأنشطة الحديثة
CREATE TABLE IF NOT EXISTS analytics.activity_logs (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    user_id INTEGER NOT NULL REFERENCES user_management.users(id),
    activity_type VARCHAR(100) NOT NULL, -- 'work_order_created', 'payment_received', 'inspection_completed', etc.
    activity_title VARCHAR(255) NOT NULL,
    activity_description TEXT,
    
    -- المرجع
    related_entity_type VARCHAR(50), -- 'work_order', 'user', 'payment', etc.
    related_entity_id INTEGER,
    
    -- المستويات
    severity VARCHAR(30) DEFAULT 'Info', -- 'Info', 'Warning', 'Error', 'Success'
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_activity_user (user_id),
    INDEX idx_activity_type (activity_type),
    INDEX idx_activity_created (created_at)
);

-- جدول توزيع النشاط حسب أيام الأسبوع (Heatmap)
CREATE TABLE IF NOT EXISTS analytics.weekly_heatmap (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    
    day_of_week INTEGER NOT NULL, -- 0-6 (الأحد-السبت)
    hour_of_day INTEGER NOT NULL, -- 0-23
    
    -- النشاط
    work_orders_count INTEGER DEFAULT 0,
    inspections_count INTEGER DEFAULT 0,
    transactions_count INTEGER DEFAULT 0,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_heatmap_day_hour (day_of_week, hour_of_day)
);

-- Indexes for better performance
CREATE INDEX idx_work_orders_created_at ON work_orders.work_orders(created_at DESC);
CREATE INDEX idx_work_orders_status ON work_orders.work_orders(status);
CREATE INDEX idx_work_orders_assigned_to ON work_orders.work_orders(assigned_to);
CREATE INDEX idx_users_created_at ON user_management.users(created_at DESC);
CREATE INDEX idx_users_role ON user_management.users(role);
CREATE INDEX idx_users_status ON user_management.users(status);

-- إنشاء Views للتقارير الشائعة

-- عدد أوامر العمل حسب الحالة
CREATE OR REPLACE VIEW analytics.work_orders_by_status AS
SELECT 
    status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM work_orders.work_orders), 2) as percentage
FROM work_orders.work_orders
GROUP BY status;

-- أكثر الأعطال شيوعًا
CREATE OR REPLACE VIEW analytics.top_faults AS
SELECT 
    fault_name,
    fault_category,
    COUNT(*) as frequency,
    AVG(CAST(resolution_time AS DECIMAL)) as avg_resolution_time
FROM analytics.fault_logs
GROUP BY fault_name, fault_category
ORDER BY frequency DESC
LIMIT 10;

-- أداء الفنيين
CREATE OR REPLACE VIEW analytics.technician_rankings AS
SELECT 
    u.id,
    u.full_name,
    u.email,
    tp.total_tasks_completed,
    tp.completion_rate,
    tp.avg_rating,
    tp.customer_satisfaction_score,
    RANK() OVER (ORDER BY tp.completion_rate DESC) as rank_by_completion,
    RANK() OVER (ORDER BY tp.avg_rating DESC) as rank_by_rating
FROM analytics.technician_performance tp
JOIN user_management.users u ON u.id = tp.technician_id
WHERE u.role = 'Engineer'
ORDER BY tp.completion_rate DESC;

-- الإيرادات اليومية
CREATE OR REPLACE VIEW analytics.daily_revenue AS
SELECT 
    DATE(invoice_date) as date,
    COUNT(*) as transaction_count,
    SUM(amount) as total_revenue,
    AVG(amount) as avg_transaction,
    SUM(CASE WHEN status = 'Paid' THEN amount ELSE 0 END) as paid_amount,
    SUM(CASE WHEN status = 'Pending' THEN amount ELSE 0 END) as pending_amount
FROM analytics.revenue_records
GROUP BY DATE(invoice_date)
ORDER BY date DESC;

COMMIT;