-- مرحلة 6: نظام تسليم السيارة للعميل
-- Phase 6: Vehicle Delivery System
-- تاريخ: 14 يناير 2025

-- ================================
-- تحديث جدول أوامر العمل
-- ================================
ALTER TABLE work_orders.work_orders
ADD COLUMN IF NOT EXISTS delivery_status VARCHAR(50) DEFAULT 'pending',
ADD COLUMN IF NOT EXISTS delivered_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS customer_signature_url VARCHAR(500),
ADD COLUMN IF NOT EXISTS signature_captured_at TIMESTAMP WITH TIME ZONE;

-- إنشاء enum للحالات
DO $$ BEGIN
    CREATE TYPE delivery_status_enum AS ENUM ('pending', 'notified', 'signed', 'closed');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- تحديث جدول work_orders مع الـ enum
ALTER TABLE work_orders.work_orders
ALTER COLUMN delivery_status TYPE delivery_status_enum USING delivery_status::delivery_status_enum;

-- ================================
-- جدول سجل الإشعارات
-- Notifications Log Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.notifications_log (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    channel VARCHAR(50) NOT NULL CHECK (channel IN ('email', 'sms', 'whatsapp')),
    recipient_email VARCHAR(255),
    recipient_phone VARCHAR(20),
    message_subject VARCHAR(255),
    message_body TEXT,
    sent_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'failed')),
    error_message TEXT,
    retry_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- جدول قوالب الرسائل
-- Message Templates Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.message_templates (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    template_name VARCHAR(100) NOT NULL UNIQUE,
    channel VARCHAR(50) NOT NULL CHECK (channel IN ('email', 'sms', 'whatsapp')),
    
    -- نصوص القالب
    subject_ar VARCHAR(255),
    subject_en VARCHAR(255),
    body_ar TEXT NOT NULL,
    body_en TEXT NOT NULL,
    
    -- معلومات إضافية
    is_active BOOLEAN DEFAULT TRUE,
    variables TEXT, -- JSON array للمتغيرات مثل {customer_name}, {order_number}
    
    -- التدقيق
    created_by INTEGER REFERENCES user_management.users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- جدول توقيعات العملاء
-- Customer Signatures Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.customer_signatures (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL UNIQUE REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    customer_id INTEGER NOT NULL REFERENCES user_management.users(id),
    
    -- بيانات التوقيع
    signature_data BYTEA, -- binary data للتوقيع
    signature_url VARCHAR(500),
    signature_format VARCHAR(20) DEFAULT 'png', -- png, jpeg, svg
    
    -- معلومات التوقيع
    signed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    device_type VARCHAR(50), -- mobile, tablet, web
    ip_address VARCHAR(50),
    
    -- التحقق
    is_verified BOOLEAN DEFAULT FALSE,
    verification_timestamp TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- جدول سجل التسليم
-- Delivery Log Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.delivery_logs (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    
    -- مراحل التسليم
    notification_sent_at TIMESTAMP WITH TIME ZONE,
    signature_received_at TIMESTAMP WITH TIME ZONE,
    delivery_confirmed_at TIMESTAMP WITH TIME ZONE,
    
    -- معلومات التسليم
    delivery_person_id INTEGER REFERENCES user_management.users(id),
    delivery_notes TEXT,
    customer_feedback TEXT,
    
    -- الحالة
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- الفهارس (Indexes)
-- ================================
CREATE INDEX IF NOT EXISTS idx_notifications_work_order ON work_orders.notifications_log(work_order_id);
CREATE INDEX IF NOT EXISTS idx_notifications_channel ON work_orders.notifications_log(channel);
CREATE INDEX IF NOT EXISTS idx_notifications_status ON work_orders.notifications_log(status);
CREATE INDEX IF NOT EXISTS idx_notifications_sent_at ON work_orders.notifications_log(sent_at);

CREATE INDEX IF NOT EXISTS idx_signatures_work_order ON work_orders.customer_signatures(work_order_id);
CREATE INDEX IF NOT EXISTS idx_signatures_customer ON work_orders.customer_signatures(customer_id);
CREATE INDEX IF NOT EXISTS idx_signatures_verified ON work_orders.customer_signatures(is_verified);

CREATE INDEX IF NOT EXISTS idx_delivery_logs_work_order ON work_orders.delivery_logs(work_order_id);
CREATE INDEX IF NOT EXISTS idx_delivery_logs_status ON work_orders.delivery_logs(status);

CREATE INDEX IF NOT EXISTS idx_work_orders_delivery_status ON work_orders.work_orders(delivery_status);
CREATE INDEX IF NOT EXISTS idx_work_orders_delivered_at ON work_orders.work_orders(delivered_at);

-- ================================
-- Triggers تلقائية للتحديث
-- ================================
CREATE OR REPLACE FUNCTION update_notifications_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_notifications_log_updated
BEFORE UPDATE ON work_orders.notifications_log
FOR EACH ROW
EXECUTE FUNCTION update_notifications_timestamp();

CREATE OR REPLACE FUNCTION update_signatures_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_signatures_updated
BEFORE UPDATE ON work_orders.customer_signatures
FOR EACH ROW
EXECUTE FUNCTION update_signatures_timestamp();

CREATE OR REPLACE FUNCTION update_delivery_logs_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_delivery_logs_updated
BEFORE UPDATE ON work_orders.delivery_logs
FOR EACH ROW
EXECUTE FUNCTION update_delivery_logs_timestamp();

-- ================================
-- بيانات أولية
-- Initial Data
-- ================================

-- قوالب الرسائل - البريد الإلكتروني
INSERT INTO work_orders.message_templates 
(template_name, channel, subject_ar, subject_en, body_ar, body_en, is_active)
VALUES (
    'delivery_notification_email',
    'email',
    'إشعار تسليم سيارتك - يمن هايبرد',
    'Your Vehicle Delivery Notification - Yemen Hybrid',
    'السلام عليكم ورحمة الله وبركاته،

نود إعلامك بأن سيارتك جاهزة للتسليم!

بيانات أمر العمل:
رقم الطلب: {order_number}
ماركة السيارة: {vehicle_make}
موديل السيارة: {vehicle_model}
رقم اللوحة: {vehicle_license_plate}

الخدمات المنجزة:
{services_list}

الإجمالي المستحق: {total_amount} ريال يمني

يرجى التوجه إلى مركزنا لاستلام سيارتك والتوقيع على وثائق التسليم.

مركز صيانة يمن هايبرد
هاتف: +967-1-234567
البريد الإلكتروني: delivery@yaman-hybrid.com',
    'Dear {customer_name},

We are pleased to inform you that your vehicle is ready for delivery!

Work Order Details:
Order Number: {order_number}
Vehicle Make: {vehicle_make}
Vehicle Model: {vehicle_model}
License Plate: {vehicle_license_plate}

Services Completed:
{services_list}

Total Amount Due: {total_amount} YER

Please visit our center to collect your vehicle and sign the delivery documents.

Yemen Hybrid Workshop Center
Phone: +967-1-234567
Email: delivery@yaman-hybrid.com',
    TRUE
) ON CONFLICT (template_name) DO NOTHING;

-- قوالب الرسائل - SMS
INSERT INTO work_orders.message_templates 
(template_name, channel, body_ar, body_en, is_active)
VALUES (
    'delivery_notification_sms',
    'sms',
    '',
    'Hello {customer_name}! Your vehicle (Plate: {vehicle_license_plate}) is ready for collection. Order: {order_number}. Total: {total_amount} YER. Please visit Yemen Hybrid Workshop.',
    'مرحباً {customer_name}! سيارتك ({vehicle_license_plate}) جاهزة للاستلام. الطلب: {order_number}. الإجمالي: {total_amount} ريال. تفضل بزيارة مركز يمن هايبرد.',
    TRUE
) ON CONFLICT (template_name) DO NOTHING;

-- قوالب الرسائل - WhatsApp
INSERT INTO work_orders.message_templates 
(template_name, channel, body_ar, body_en, is_active)
VALUES (
    'delivery_notification_whatsapp',
    'whatsapp',
    '',
    'Hello {customer_name}! 👋\n\n✅ Your vehicle is ready!\n\n📋 Order: {order_number}\n🚗 Vehicle: {vehicle_make} {vehicle_model}\n🔢 Plate: {vehicle_license_plate}\n💰 Total: {total_amount} YER\n\nPlease visit us to collect and sign. 🏢\n\nYemen Hybrid Workshop',
    'مرحباً {customer_name}! 👋\n\n✅ سيارتك جاهزة!\n\n📋 الطلب: {order_number}\n🚗 السيارة: {vehicle_make} {vehicle_model}\n🔢 اللوحة: {vehicle_license_plate}\n💰 الإجمالي: {total_amount} ريال\n\nتفضل بزيارتنا لاستلام السيارة والتوقيع. 🏢\n\nمركز يمن هايبرد',
    TRUE
) ON CONFLICT (template_name) DO NOTHING;

-- ================================
-- تحديث جدول work_orders بـ triggers
-- ================================
CREATE OR REPLACE FUNCTION update_work_order_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إنشاء trigger إذا لم يكن موجوداً
DROP TRIGGER IF EXISTS trigger_work_orders_updated ON work_orders.work_orders;
CREATE TRIGGER trigger_work_orders_updated
BEFORE UPDATE ON work_orders.work_orders
FOR EACH ROW
EXECUTE FUNCTION update_work_order_timestamp();

-- ================================
-- عرض (Views) للتقارير
-- ================================

-- عرض لحالة التسليم
CREATE OR REPLACE VIEW work_orders.delivery_status_view AS
SELECT 
    wo.id,
    wo.order_number,
    wo.customer_id,
    u.name AS customer_name,
    u.email AS customer_email,
    u.phone AS customer_phone,
    wo.vehicle_make,
    wo.vehicle_model,
    wo.vehicle_license_plate,
    wo.delivery_status,
    wo.completed_at,
    wo.delivered_at,
    wo.customer_signature_url,
    COALESCE(cs.is_verified, FALSE) AS signature_verified,
    COUNT(DISTINCT nl.id) FILTER (WHERE nl.status = 'sent') AS notifications_sent,
    MAX(nl.sent_at) FILTER (WHERE nl.status = 'sent') AS last_notification_sent,
    wo.total_amount
FROM work_orders.work_orders wo
LEFT JOIN user_management.users u ON wo.customer_id = u.id
LEFT JOIN work_orders.customer_signatures cs ON wo.id = cs.work_order_id
LEFT JOIN work_orders.notifications_log nl ON wo.id = nl.work_order_id
WHERE wo.status = 'Completed'
GROUP BY wo.id, u.id, cs.id;

-- عرض لسجل الإشعارات
CREATE OR REPLACE VIEW work_orders.notifications_summary_view AS
SELECT 
    wo.order_number,
    u.name AS customer_name,
    nl.channel,
    COUNT(*) AS total_attempts,
    SUM(CASE WHEN nl.status = 'sent' THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN nl.status = 'failed' THEN 1 ELSE 0 END) AS failed,
    MAX(nl.sent_at) AS last_attempt
FROM work_orders.notifications_log nl
LEFT JOIN work_orders.work_orders wo ON nl.work_order_id = wo.id
LEFT JOIN user_management.users u ON wo.customer_id = u.id
GROUP BY wo.id, u.id, nl.channel;

COMMIT;