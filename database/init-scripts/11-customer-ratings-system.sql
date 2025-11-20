-- المرحلة 8: نظام تقييم العملاء
-- Phase 8: Customer Ratings System
-- تاريخ: 2025-01-14
-- Purpose: إضافة نظام تقييم العملاء عند استلام السيارة

-- ================================
-- تعريف النوع للتقييمات
-- ================================
DO $$ BEGIN
    CREATE TYPE rating_level AS ENUM (
        'very_poor',      -- 1: ضعيف جداً
        'poor',           -- 2: ضعيف
        'fair',           -- 3: متوسط
        'good',           -- 4: جيد
        'excellent'       -- 5: ممتاز
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- ================================
-- جدول تقييمات العملاء الرئيسي
-- Customer Ratings Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.customer_ratings (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL UNIQUE REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    customer_id INTEGER NOT NULL REFERENCES user_management.users(id) ON DELETE CASCADE,
    
    -- التقييم الأساسي
    overall_rating INTEGER NOT NULL CHECK (overall_rating >= 1 AND overall_rating <= 5),
    rating_level rating_level NOT NULL,
    
    -- تقييمات تفصيلية (اختياري)
    service_quality_rating INTEGER CHECK (service_quality_rating >= 1 AND service_quality_rating <= 5),
    staff_behavior_rating INTEGER CHECK (staff_behavior_rating >= 1 AND staff_behavior_rating <= 5),
    time_efficiency_rating INTEGER CHECK (time_efficiency_rating >= 1 AND time_efficiency_rating <= 5),
    price_value_rating INTEGER CHECK (price_value_rating >= 1 AND price_value_rating <= 5),
    
    -- تعليقات العميل
    comments TEXT,
    
    -- حالة التقييم
    is_verified BOOLEAN DEFAULT FALSE,
    verification_timestamp TIMESTAMP WITH TIME ZONE,
    
    -- معلومات إضافية
    rating_source VARCHAR(50), -- 'mobile_app', 'web', 'in_person', 'survey'
    device_type VARCHAR(50),
    ip_address VARCHAR(50),
    
    -- التدقيق
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- جدول فئات التقييمات (للتجميع)
-- Rating Categories Table
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.rating_categories (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_ar VARCHAR(100) NOT NULL,
    category_en VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ================================
-- جدول ربط التقييمات بالفئات (Many-to-Many)
-- Rating Category Mapping
-- ================================
CREATE TABLE IF NOT EXISTS work_orders.rating_category_mapping (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    rating_id INTEGER NOT NULL REFERENCES work_orders.customer_ratings(id) ON DELETE CASCADE,
    category_id INTEGER NOT NULL REFERENCES work_orders.rating_categories(id) ON DELETE CASCADE,
    category_rating INTEGER CHECK (category_rating >= 1 AND category_rating <= 5),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(rating_id, category_id)
);

-- ================================
-- الفهارس (Indexes)
-- ================================
CREATE INDEX IF NOT EXISTS idx_ratings_work_order ON work_orders.customer_ratings(work_order_id);
CREATE INDEX IF NOT EXISTS idx_ratings_customer ON work_orders.customer_ratings(customer_id);
CREATE INDEX IF NOT EXISTS idx_ratings_overall_rating ON work_orders.customer_ratings(overall_rating);
CREATE INDEX IF NOT EXISTS idx_ratings_rating_level ON work_orders.customer_ratings(rating_level);
CREATE INDEX IF NOT EXISTS idx_ratings_created_at ON work_orders.customer_ratings(created_at);
CREATE INDEX IF NOT EXISTS idx_ratings_source ON work_orders.customer_ratings(rating_source);

CREATE INDEX IF NOT EXISTS idx_category_mapping_rating ON work_orders.rating_category_mapping(rating_id);
CREATE INDEX IF NOT EXISTS idx_category_mapping_category ON work_orders.rating_category_mapping(category_id);

-- ================================
-- Triggers تلقائية
-- ================================
CREATE OR REPLACE FUNCTION update_customer_ratings_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_customer_ratings_updated
BEFORE UPDATE ON work_orders.customer_ratings
FOR EACH ROW
EXECUTE FUNCTION update_customer_ratings_timestamp();

CREATE OR REPLACE FUNCTION update_rating_categories_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_rating_categories_updated
BEFORE UPDATE ON work_orders.rating_categories
FOR EACH ROW
EXECUTE FUNCTION update_rating_categories_timestamp();

-- ================================
-- وظائف مساعدة
-- Helper Functions
-- ================================

-- دالة لحساب متوسط التقييمات حسب الفترة
CREATE OR REPLACE FUNCTION get_average_rating(
    p_start_date TIMESTAMP WITH TIME ZONE DEFAULT (CURRENT_TIMESTAMP - INTERVAL '30 days'),
    p_end_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
)
RETURNS TABLE(
    average_rating NUMERIC,
    total_ratings BIGINT,
    excellent_count BIGINT,
    good_count BIGINT,
    fair_count BIGINT,
    poor_count BIGINT,
    very_poor_count BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        ROUND(AVG(cr.overall_rating)::NUMERIC, 2) AS average_rating,
        COUNT(*) AS total_ratings,
        COUNT(CASE WHEN cr.rating_level = 'excellent' THEN 1 END) AS excellent_count,
        COUNT(CASE WHEN cr.rating_level = 'good' THEN 1 END) AS good_count,
        COUNT(CASE WHEN cr.rating_level = 'fair' THEN 1 END) AS fair_count,
        COUNT(CASE WHEN cr.rating_level = 'poor' THEN 1 END) AS poor_count,
        COUNT(CASE WHEN cr.rating_level = 'very_poor' THEN 1 END) AS very_poor_count
    FROM work_orders.customer_ratings cr
    WHERE cr.created_at BETWEEN p_start_date AND p_end_date
        AND cr.is_verified = TRUE;
END;
$$ LANGUAGE plpgsql;

-- ================================
-- العروض (Views)
-- ================================

-- عرض شامل لتقييمات العملاء
CREATE OR REPLACE VIEW work_orders.customer_ratings_detailed AS
SELECT 
    cr.id,
    cr.uuid,
    cr.work_order_id,
    wo.order_number,
    cr.customer_id,
    u.name AS customer_name,
    u.email AS customer_email,
    u.phone AS customer_phone,
    wo.vehicle_make,
    wo.vehicle_model,
    wo.vehicle_license_plate,
    wo.total_amount,
    cr.overall_rating,
    cr.rating_level,
    cr.service_quality_rating,
    cr.staff_behavior_rating,
    cr.time_efficiency_rating,
    cr.price_value_rating,
    cr.comments,
    cr.rating_source,
    cr.is_verified,
    cr.created_at,
    cr.updated_at
FROM work_orders.customer_ratings cr
LEFT JOIN work_orders.work_orders wo ON cr.work_order_id = wo.id
LEFT JOIN user_management.users u ON cr.customer_id = u.id
WHERE cr.is_verified = TRUE
ORDER BY cr.created_at DESC;

-- عرض إحصائيات التقييمات اليومية
CREATE OR REPLACE VIEW work_orders.daily_ratings_statistics AS
SELECT 
    DATE(cr.created_at) AS rating_date,
    COUNT(*) AS total_ratings,
    ROUND(AVG(cr.overall_rating)::NUMERIC, 2) AS average_rating,
    COUNT(CASE WHEN cr.rating_level = 'excellent' THEN 1 END) AS excellent_count,
    COUNT(CASE WHEN cr.rating_level = 'good' THEN 1 END) AS good_count,
    COUNT(CASE WHEN cr.rating_level = 'fair' THEN 1 END) AS fair_count,
    COUNT(CASE WHEN cr.rating_level = 'poor' THEN 1 END) AS poor_count,
    COUNT(CASE WHEN cr.rating_level = 'very_poor' THEN 1 END) AS very_poor_count
FROM work_orders.customer_ratings cr
WHERE cr.is_verified = TRUE
GROUP BY DATE(cr.created_at)
ORDER BY rating_date DESC;

-- عرض إحصائيات التقييمات الشهرية
CREATE OR REPLACE VIEW work_orders.monthly_ratings_statistics AS
SELECT 
    DATE_TRUNC('month', cr.created_at) AS rating_month,
    COUNT(*) AS total_ratings,
    ROUND(AVG(cr.overall_rating)::NUMERIC, 2) AS average_rating,
    COUNT(CASE WHEN cr.rating_level = 'excellent' THEN 1 END) AS excellent_count,
    COUNT(CASE WHEN cr.rating_level = 'good' THEN 1 END) AS good_count,
    COUNT(CASE WHEN cr.rating_level = 'fair' THEN 1 END) AS fair_count,
    COUNT(CASE WHEN cr.rating_level = 'poor' THEN 1 END) AS poor_count,
    COUNT(CASE WHEN cr.rating_level = 'very_poor' THEN 1 END) AS very_poor_count
FROM work_orders.customer_ratings cr
WHERE cr.is_verified = TRUE
GROUP BY DATE_TRUNC('month', cr.created_at)
ORDER BY rating_month DESC;

-- ================================
-- بيانات أولية
-- Initial Data
-- ================================

-- إدراج فئات التقييم الافتراضية
INSERT INTO work_orders.rating_categories (category_name, category_ar, category_en, is_active)
VALUES 
    ('service_quality', 'جودة الخدمة', 'Service Quality', TRUE),
    ('staff_behavior', 'سلوك الموظفين', 'Staff Behavior', TRUE),
    ('time_efficiency', 'كفاءة الوقت', 'Time Efficiency', TRUE),
    ('price_value', 'القيمة مقابل السعر', 'Price-Value', TRUE),
    ('cleanliness', 'النظافة', 'Cleanliness', TRUE),
    ('communication', 'التواصل', 'Communication', TRUE),
    ('professionalism', 'الاحترافية', 'Professionalism', TRUE)
ON CONFLICT (category_name) DO NOTHING;

COMMIT;