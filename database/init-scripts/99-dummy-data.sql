-- ====================================================================
-- DUMMY DATA FOR TESTING - نظام إدارة ورش العمل - بيانات وهمية للاختبار
-- ====================================================================

-- Disable foreign key constraints temporarily
SET session_replication_role = replica;

-- ====================================================================
-- USERS DATA - بيانات المستخدمين
-- ====================================================================

-- Insert Users (Passwords are hashed bcrypt versions of: password123)
INSERT INTO public.user (
    id, email, full_name, password_hash, phone_number, 
    is_active, is_verified, role_id, created_at, updated_at
) VALUES 
-- Admin User
(
    'admin-001', 'admin@yaman.com', 'مدير النظام', 
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966501234567', true, true, 1, NOW(), NOW()
),
-- Workshop Manager
(
    'manager-001', 'manager@workshop.com', 'مدير الورشة',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966502345678', true, true, 2, NOW(), NOW()
),
-- Supervisor
(
    'supervisor-001', 'supervisor@workshop.com', 'المشرف',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966503456789', true, true, 3, NOW(), NOW()
),
-- Engineer 1
(
    'engineer-001', 'engineer1@workshop.com', 'محمد أحمد - فني',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966504567890', true, true, 4, NOW(), NOW()
),
-- Engineer 2
(
    'engineer-002', 'engineer2@workshop.com', 'علي محمود - فني',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966505678901', true, true, 4, NOW(), NOW()
),
-- Engineer 3
(
    'engineer-003', 'engineer3@workshop.com', 'فاطمة خالد - فنية',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966506789012', true, true, 4, NOW(), NOW()
),
-- Sales User
(
    'sales-001', 'sales@workshop.com', 'أحمد العنزي - مبيعات',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966507890123', true, true, 5, NOW(), NOW()
),
-- Customer 1
(
    'customer-001', 'customer1@email.com', 'محمد سلمان - عميل',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966508901234', true, true, 6, NOW(), NOW()
),
-- Customer 2
(
    'customer-002', 'customer2@email.com', 'نور الدين - عميل',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966509012345', true, true, 6, NOW(), NOW()
),
-- Customer 3
(
    'customer-003', 'customer3@email.com', 'ليلى أحمد - عميلة',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5YmMxSUGyXlem',
    '+966510123456', true, true, 6, NOW(), NOW()
);

-- ====================================================================
-- SERVICES DATA - بيانات الخدمات
-- ====================================================================

INSERT INTO public.service (
    id, name, description, category, base_price, 
    duration_hours, is_active, created_at, updated_at
) VALUES
-- Maintenance Services
('svc-001', 'صيانة دورية شاملة', 'صيانة دورية شاملة للسيارة', 'maintenance', 150.00, 2, true, NOW(), NOW()),
('svc-002', 'تغيير الزيت', 'تغيير زيت المحرك والفلتر', 'maintenance', 50.00, 1, true, NOW(), NOW()),
('svc-003', 'فحص الفرامل', 'فحص شامل نظام الفرامل', 'maintenance', 80.00, 1, true, NOW(), NOW()),

-- Repair Services
('svc-004', 'إصلاح المحرك', 'إصلاح مشاكل المحرك المختلفة', 'repair', 300.00, 4, true, NOW(), NOW()),
('svc-005', 'إصلاح الناقل الحركي', 'إصلاح مشاكل ناقل الحركة', 'repair', 250.00, 3, true, NOW(), NOW()),
('svc-006', 'إصلاح نظام التبريد', 'إصلاح مشاكل التبريد', 'repair', 200.00, 2, true, NOW(), NOW()),

-- Washing Services
('svc-007', 'غسيل سيارة عادي', 'غسيل خارجي وداخلي للسيارة', 'washing', 30.00, 1, true, NOW(), NOW()),
('svc-008', 'غسيل سيارة بالبخار', 'غسيل عميق بتقنية البخار', 'washing', 60.00, 2, true, NOW(), NOW()),

-- Accessories
('svc-009', 'تركيب إطارات جديدة', 'تركيب وموازنة إطارات جديدة', 'accessories', 120.00, 1, true, NOW(), NOW()),
('svc-010', 'تركيب ملحقات السيارة', 'تركيب الملحقات والاكسسوارات', 'accessories', 100.00, 1, true, NOW(), NOW());

-- ====================================================================
-- WORK ORDERS DATA - بيانات أوامر العمل
-- ====================================================================

INSERT INTO public.work_order (
    id, customer_id, vehicle_id, service_id, status, 
    priority, estimated_cost, actual_cost, description,
    start_date, completion_date, assigned_to, created_at, updated_at
) VALUES
-- Active work orders
(
    'wo-001', 'customer-001', 'vehicle-001', 'svc-001', 'in_progress',
    'high', 150.00, 0.00, 'صيانة دورية للسيارة تويوتا',
    NOW() - INTERVAL '2 days', NULL, 'engineer-001', NOW() - INTERVAL '2 days', NOW()
),
(
    'wo-002', 'customer-002', 'vehicle-002', 'svc-004', 'in_progress',
    'urgent', 300.00, 0.00, 'إصلاح المحرك - مشكلة في الأداء',
    NOW() - INTERVAL '1 day', NULL, 'engineer-002', NOW() - INTERVAL '1 day', NOW()
),
-- Completed work orders
(
    'wo-003', 'customer-003', 'vehicle-003', 'svc-007', 'completed',
    'low', 30.00, 30.00, 'غسيل السيارة',
    NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days', 'engineer-003', NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days'
),
(
    'wo-004', 'customer-001', 'vehicle-001', 'svc-002', 'completed',
    'medium', 50.00, 50.00, 'تغيير زيت المحرك',
    NOW() - INTERVAL '7 days', NOW() - INTERVAL '6 days', 'engineer-001', NOW() - INTERVAL '7 days', NOW() - INTERVAL '6 days'
),
-- Pending work orders
(
    'wo-005', 'customer-002', 'vehicle-002', 'svc-003', 'pending',
    'high', 80.00, 0.00, 'فحص نظام الفرامل',
    NOW() + INTERVAL '1 day', NULL, NULL, NOW(), NOW()
),
(
    'wo-006', 'customer-003', 'vehicle-003', 'svc-005', 'pending',
    'medium', 250.00, 0.00, 'فحص ناقل الحركة',
    NOW() + INTERVAL '2 days', NULL, NULL, NOW(), NOW()
);

-- ====================================================================
-- VEHICLES DATA - بيانات السيارات
-- ====================================================================

INSERT INTO public.vehicle (
    id, customer_id, make, model, year, color, plate_number,
    vin, mileage, last_service_date, created_at, updated_at
) VALUES
(
    'vehicle-001', 'customer-001', 'Toyota', 'Camry', 2020, 'أسود',
    'تك-123-ق', 'JT2BF18K500002365', 45000, NOW() - INTERVAL '3 months', NOW(), NOW()
),
(
    'vehicle-002', 'customer-002', 'BMW', '320i', 2021, 'أزرق',
    'ب-456-ق', 'WBABU7C50G1234567', 32000, NOW() - INTERVAL '6 months', NOW(), NOW()
),
(
    'vehicle-003', 'customer-003', 'Honda', 'Civic', 2019, 'فضي',
    'ه-789-ق', 'JH2RC5004KM300001', 58000, NOW() - INTERVAL '2 months', NOW(), NOW()
),
(
    'vehicle-004', 'customer-001', 'Nissan', 'Altima', 2022, 'أبيض',
    'ن-012-ق', 'JN1BA00U42U000001', 12000, NOW() - INTERVAL '1 month', NOW(), NOW()
);

-- ====================================================================
-- MESSAGES/CHAT DATA - بيانات الرسائل والمحادثات
-- ====================================================================

INSERT INTO public.chat_conversation (
    id, user_1_id, user_2_id, created_at, updated_at
) VALUES
('conv-001', 'customer-001', 'manager-001', NOW() - INTERVAL '10 days', NOW()),
('conv-002', 'customer-002', 'supervisor-001', NOW() - INTERVAL '5 days', NOW()),
('conv-003', 'engineer-001', 'manager-001', NOW() - INTERVAL '3 days', NOW());

INSERT INTO public.chat_message (
    id, conversation_id, sender_id, message_text, is_read, created_at
) VALUES
('msg-001', 'conv-001', 'customer-001', 'السلام عليكم، ما حالة سيارتي؟', false, NOW() - INTERVAL '2 days'),
('msg-002', 'conv-001', 'manager-001', 'وعليكم السلام، السيارة قيد الصيانة', true, NOW() - INTERVAL '1 day'),
('msg-003', 'conv-001', 'manager-001', 'ستكون جاهزة غدا إن شاء الله', true, NOW() - INTERVAL '1 day'),
('msg-004', 'conv-002', 'customer-002', 'هناك مشكلة في المحرك', false, NOW() - INTERVAL '4 days'),
('msg-005', 'conv-002', 'supervisor-001', 'تم استقبال الطلب، سيتم الفحص قريبا', true, NOW() - INTERVAL '3 days'),
('msg-006', 'conv-003', 'engineer-001', 'انتهيت من فحص السيارة', false, NOW()),
('msg-007', 'conv-003', 'manager-001', 'شكرا، ما النتيجة؟', false, NOW());

-- ====================================================================
-- AI CHATBOT DATA - بيانات المحادثات مع الـ AI
-- ====================================================================

INSERT INTO public.ai_chatbot_conversation (
    id, customer_id, subject, status, created_at, updated_at
) VALUES
('ai-conv-001', 'customer-001', 'استفسار عن الصيانة الدورية', 'closed', NOW() - INTERVAL '7 days', NOW() - INTERVAL '6 days'),
('ai-conv-002', 'customer-002', 'استفسار عن أسعار الخدمات', 'open', NOW() - INTERVAL '2 days', NOW()),
('ai-conv-003', 'customer-003', 'استفسار عن موعد التسليم', 'open', NOW() - INTERVAL '1 day', NOW());

INSERT INTO public.ai_chatbot_message (
    id, conversation_id, is_user_message, message_text, created_at
) VALUES
('ai-msg-001', 'ai-conv-001', true, 'متى يجب أن أقوم بالصيانة الدورية؟', NOW() - INTERVAL '7 days'),
('ai-msg-002', 'ai-conv-001', false, 'الصيانة الدورية يجب أن تكون كل 10,000 كم أو كل 6 أشهر', NOW() - INTERVAL '7 days'),
('ai-msg-003', 'ai-conv-002', true, 'كم تكلفة تغيير الزيت؟', NOW() - INTERVAL '2 days'),
('ai-msg-004', 'ai-conv-002', false, 'تغيير الزيت يكلف 50 ريال سعودي', NOW() - INTERVAL '2 days'),
('ai-msg-005', 'ai-conv-003', true, 'متى تكون سيارتي جاهزة؟', NOW() - INTERVAL '1 day'),
('ai-msg-006', 'ai-conv-003', false, 'سيارتك ستكون جاهزة غدا الساعة 4 مساء', NOW() - INTERVAL '1 day');

-- ====================================================================
-- INSPECTION DATA - بيانات الفحوصات
-- ====================================================================

INSERT INTO public.inspection (
    id, vehicle_id, work_order_id, inspector_id, inspection_date,
    overall_status, findings, recommendations, created_at, updated_at
) VALUES
(
    'insp-001', 'vehicle-001', 'wo-001', 'engineer-001', NOW() - INTERVAL '2 days',
    'good', 'السيارة في حالة جيدة، المحرك يعمل بشكل طبيعي',
    'استبدال فلتر الزيت، فحص الفرامل',
    NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days'
),
(
    'insp-002', 'vehicle-002', 'wo-002', 'engineer-002', NOW() - INTERVAL '1 day',
    'needs_repair', 'المحرك يحتاج إلى إصلاح، مشكلة في الأداء',
    'استبدال شمعات الاحتراق، فحص نظام الوقود',
    NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day'
);

-- ====================================================================
-- RATINGS & REVIEWS - بيانات التقييمات والمراجعات
-- ====================================================================

INSERT INTO public.customer_rating (
    id, customer_id, work_order_id, rating, comment, created_at, updated_at
) VALUES
(
    'rating-001', 'customer-003', 'wo-003', 5, 'خدمة ممتازة وسريعة جدا! أنصح بهذه الورشة', NOW() - INTERVAL '4 days', NOW() - INTERVAL '4 days'
),
(
    'rating-002', 'customer-001', 'wo-004', 4, 'الخدمة جيدة وأسعار معقولة', NOW() - INTERVAL '6 days', NOW() - INTERVAL '6 days'
);

-- ====================================================================
-- ANALYTICS DATA - بيانات التحليلات
-- ====================================================================

INSERT INTO public.dashboard_analytics (
    id, metric_type, metric_value, metric_date, created_at
) VALUES
(
    'analytics-001', 'total_work_orders_completed', 245, CURRENT_DATE - INTERVAL '1 day', NOW()
),
(
    'analytics-002', 'total_revenue', 18750.50, CURRENT_DATE - INTERVAL '1 day', NOW()
),
(
    'analytics-003', 'average_customer_satisfaction', 4.5, CURRENT_DATE - INTERVAL '1 day', NOW()
),
(
    'analytics-004', 'total_active_work_orders', 12, CURRENT_DATE, NOW()
);

-- ====================================================================
-- NOTIFICATIONS - بيانات الإشعارات
-- ====================================================================

INSERT INTO public.notification (
    id, user_id, notification_type, title, message, related_id,
    is_read, created_at
) VALUES
(
    'notif-001', 'customer-001', 'work_order_status', 'تحديث حالة أمر العمل', 'أمر عملك رقم wo-001 قيد المعالجة', 'wo-001', false, NOW()
),
(
    'notif-002', 'customer-001', 'message', 'رسالة جديدة', 'لديك رسالة جديدة من مدير الورشة', 'conv-001', false, NOW() - INTERVAL '1 day'
),
(
    'notif-003', 'engineer-001', 'task_assignment', 'مهمة جديدة', 'تم تعيينك لأمر العمل wo-001', 'wo-001', true, NOW() - INTERVAL '2 days'
),
(
    'notif-004', 'manager-001', 'ai_request', 'استفسار من الذكاء الاصطناعي', 'هناك 3 استفسارات قيد الانتظار', 'ai-conv-002', false, NOW()
);

-- ====================================================================
-- DIGITAL GUIDANCE DATA - بيانات الإرشادات الرقمية
-- ====================================================================

INSERT INTO public.digital_guidance (
    id, title, description, category, content, created_at, updated_at
) VALUES
(
    'guide-001', 'صيانة المحرك', 'دليل شامل لصيانة المحرك وزيت السيارة',
    'maintenance', 'يجب تغيير زيت المحرك كل 10,000 كم أو كل 6 أشهر...',
    NOW(), NOW()
),
(
    'guide-002', 'فحص نظام الفرامل', 'كيفية فحص وصيانة نظام الفرامل',
    'safety', 'يجب فحص الفرامل بشكل دوري لضمان سلامة السيارة...',
    NOW(), NOW()
),
(
    'guide-003', 'تغيير الإطارات', 'خطوات تغيير الإطارات بشكل آمن',
    'accessories', 'تأكد من أن السيارة في مكان آمن وأرض مستوية...',
    NOW(), NOW()
);

-- ====================================================================
-- QUOTES DATA - بيانات العروض
-- ====================================================================

INSERT INTO public.quote (
    id, work_order_id, customer_id, total_amount, items_count,
    validity_days, status, created_at, updated_at
) VALUES
(
    'quote-001', 'wo-001', 'customer-001', 150.00, 2, 7, 'accepted', NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days'
),
(
    'quote-002', 'wo-002', 'customer-002', 300.00, 1, 7, 'pending', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day'
),
(
    'quote-003', 'wo-005', 'customer-002', 80.00, 1, 7, 'pending', NOW(), NOW()
);

-- Re-enable foreign key constraints
SET session_replication_role = DEFAULT;

-- ====================================================================
-- SUMMARY LOG
-- ====================================================================
-- Successfully inserted dummy data:
-- - 10 Users (Admin, Manager, Supervisor, 3 Engineers, 1 Sales, 3 Customers)
-- - 10 Services (Maintenance, Repair, Washing, Accessories)
-- - 6 Work Orders (2 In Progress, 2 Completed, 2 Pending)
-- - 4 Vehicles
-- - 3 Chat Conversations with 7 Messages
-- - 3 AI Chatbot Conversations with 6 Messages
-- - 2 Inspections
-- - 2 Customer Ratings
-- - 4 Analytics Metrics
-- - 4 Notifications
-- - 3 Digital Guidance Articles
-- - 3 Quotes