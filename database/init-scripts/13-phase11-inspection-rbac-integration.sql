-- ===================================================================
-- المرحلة الحادية عشرة - نظام الفحص المتكامل مع RBAC
-- Phase 11: Complete Inspection System with RBAC Integration
-- ===================================================================

-- ===================================================================
-- 1. جداول أنواع الفحص (Inspection Types) - ديناميكية
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_types (
    id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    icon VARCHAR(255),
    color_code VARCHAR(10),
    is_dynamic BOOLEAN DEFAULT FALSE,           -- TRUE للأنواع المستخدمة، FALSE للافتراضية
    is_active BOOLEAN DEFAULT TRUE,
    created_by_id INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- البيانات الافتراضية لأنواع الفحص
INSERT INTO inspection_types (code, name_ar, name_en, description_ar, description_en, icon, color_code, is_dynamic) 
VALUES 
    ('standard', 'فحص عادي', 'Standard Inspection', 'فحص شامل للسيارة', 'Comprehensive vehicle inspection', '🔍', '#3498db', FALSE),
    ('custom', 'فحص مخصص', 'Custom Inspection', 'فحص مخصص حسب الطلب', 'Custom inspection based on request', '✅', '#2ecc71', FALSE),
    ('pre_purchase', 'فحص قبل الشراء', 'Pre-Purchase Inspection', 'فحص السيارة قبل الشراء', 'Vehicle inspection before purchase', '🛍️', '#9b59b6', FALSE),
    ('insurance', 'فحص التأمين', 'Insurance Inspection', 'فحص للمطالبات التأمينية', 'Insurance claim inspection', '📋', '#e74c3c', FALSE),
    ('maintenance', 'فحص الصيانة', 'Maintenance Inspection', 'فحص دوري للصيانة', 'Periodic maintenance check', '🔧', '#f39c12', FALSE)
ON CONFLICT (code) DO NOTHING;

CREATE INDEX IF NOT EXISTS idx_inspection_types_code ON inspection_types(code);
CREATE INDEX IF NOT EXISTS idx_inspection_types_is_active ON inspection_types(is_active);

-- ===================================================================
-- 2. قالب الفحص (Inspection Templates) - للتخصيص
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_templates (
    id SERIAL PRIMARY KEY,
    inspection_type_id INTEGER NOT NULL REFERENCES inspection_types(id),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    sections JSONB NOT NULL,                    -- أقسام الفحص وحقولها
    required_fields JSONB DEFAULT '[]',
    estimated_duration_minutes INTEGER,
    difficulty_level INTEGER DEFAULT 1,         -- 1-5
    is_active BOOLEAN DEFAULT TRUE,
    created_by_id INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspection_templates_type_id ON inspection_templates(inspection_type_id);
CREATE INDEX IF NOT EXISTS idx_inspection_templates_is_active ON inspection_templates(is_active);

-- ===================================================================
-- 3. جدول الفحوصات المحسّن مع RBAC
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspections_v2 (
    id SERIAL PRIMARY KEY,
    inspection_code VARCHAR(20) UNIQUE NOT NULL,
    
    -- البيانات الأساسية
    inspection_type_id INTEGER NOT NULL REFERENCES inspection_types(id),
    template_id INTEGER REFERENCES inspection_templates(id),
    
    -- الجهات المعنية
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(id),
    inspector_id INTEGER NOT NULL REFERENCES users(id),
    supervisor_id INTEGER REFERENCES users(id),                      -- المشرف الذي وافق على الفحص
    
    -- بيانات الفحص
    status VARCHAR(50) DEFAULT 'draft',         -- draft, in_progress, completed, review, approved, transferred_to_sales
    priority_level INTEGER DEFAULT 1,           -- 1-5 (1=low, 5=critical)
    
    -- النتائج
    findings JSONB DEFAULT '{}',                -- البيانات المفصلة للفحص
    recommendations JSONB DEFAULT '{}',         -- التوصيات
    
    -- التكاليف والمدة
    estimated_cost DECIMAL(15, 2),
    actual_cost DECIMAL(15, 2),
    estimated_duration_hours INTEGER,
    actual_duration_hours INTEGER,
    
    -- المرفقات
    attachments JSONB DEFAULT '[]',             -- {id, file_path, file_type, file_size, uploaded_by_id, uploaded_at}
    
    -- الرؤية والصلاحيات (RBAC)
    visible_to_roles JSONB DEFAULT '["admin", "engineer", "supervisor"]',
    editable_by_roles JSONB DEFAULT '["admin", "engineer"]',
    
    -- التسلسل الزمني
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    reviewed_at TIMESTAMP,
    transferred_at TIMESTAMP,
    
    -- ملاحظات
    internal_notes TEXT,                        -- ملاحظات داخلية
    customer_notes TEXT,                        -- ملاحظات موجهة للعميل
    
    -- التتبع
    created_by_id INTEGER REFERENCES users(id),
    last_modified_by_id INTEGER REFERENCES users(id)
);

-- الفهارس
CREATE INDEX IF NOT EXISTS idx_inspections_v2_code ON inspections_v2(inspection_code);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_customer_id ON inspections_v2(customer_id);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_vehicle_id ON inspections_v2(vehicle_id);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_inspector_id ON inspections_v2(inspector_id);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_status ON inspections_v2(status);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_type_id ON inspections_v2(inspection_type_id);
CREATE INDEX IF NOT EXISTS idx_inspections_v2_created_at ON inspections_v2(created_at);

-- ===================================================================
-- 4. جدول تاريخ الفحص (Inspection History) - للتدقيق
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_history (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections_v2(id),
    action VARCHAR(50) NOT NULL,                -- created, updated, status_changed, reviewer_assigned
    old_values JSONB,
    new_values JSONB,
    changed_by_id INTEGER REFERENCES users(id),
    change_reason TEXT,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspection_history_inspection_id ON inspection_history(inspection_id);
CREATE INDEX IF NOT EXISTS idx_inspection_history_action ON inspection_history(action);
CREATE INDEX IF NOT EXISTS idx_inspection_history_created_at ON inspection_history(created_at);

-- ===================================================================
-- 5. جدول مرفقات الفحص المحسّن
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_attachments (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections_v2(id),
    
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(50),                      -- image, pdf, document
    file_size BIGINT,                           -- بالبايت
    
    mime_type VARCHAR(100),
    storage_location VARCHAR(255),              -- local, s3, cdn
    
    -- البيانات الوصفية
    description_ar TEXT,
    description_en TEXT,
    upload_category VARCHAR(50),                -- photo_external, photo_internal, report, estimation
    
    -- من قام برفع الملف
    uploaded_by_id INTEGER NOT NULL REFERENCES users(id),
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- الرؤية
    is_visible_to_customer BOOLEAN DEFAULT TRUE,
    is_visible_to_sales BOOLEAN DEFAULT FALSE,
    
    -- الحالة
    is_verified BOOLEAN DEFAULT FALSE,
    verified_by_id INTEGER REFERENCES users(id),
    verification_notes TEXT
);

CREATE INDEX IF NOT EXISTS idx_attachments_inspection_id ON inspection_attachments(inspection_id);
CREATE INDEX IF NOT EXISTS idx_attachments_uploaded_by_id ON inspection_attachments(uploaded_by_id);
CREATE INDEX IF NOT EXISTS idx_attachments_file_type ON inspection_attachments(file_type);

-- ===================================================================
-- 6. جدول الخدمات المقترحة من الفحص
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_recommended_services (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections_v2(id),
    service_id INTEGER NOT NULL REFERENCES services(id),
    
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10, 2),
    total_price DECIMAL(10, 2),
    
    priority INTEGER DEFAULT 1,                 -- 1-5
    urgency VARCHAR(20) DEFAULT 'normal',       -- low, normal, high, critical
    
    notes_ar TEXT,
    notes_en TEXT,
    
    is_approved BOOLEAN DEFAULT FALSE,
    approved_by_id INTEGER REFERENCES users(id),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_recommended_services_inspection_id ON inspection_recommended_services(inspection_id);
CREATE INDEX IF NOT EXISTS idx_recommended_services_service_id ON inspection_recommended_services(service_id);

-- ===================================================================
-- 7. جدول تصنيفات المشاكل (Problems Classification)
-- ===================================================================

CREATE TABLE IF NOT EXISTS problem_categories (
    id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    icon VARCHAR(255),
    color_code VARCHAR(10),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO problem_categories (code, name_ar, name_en, icon, color_code)
VALUES 
    ('engine', 'المحرك', 'Engine', '⚙️', '#e74c3c'),
    ('transmission', 'ناقل الحركة', 'Transmission', '🔄', '#3498db'),
    ('suspension', 'نظام التعليق', 'Suspension', '🛴', '#2ecc71'),
    ('electrical', 'النظام الكهربائي', 'Electrical', '⚡', '#f39c12'),
    ('braking', 'نظام الفرامل', 'Braking', '🛑', '#c0392b'),
    ('interior', 'الداخلية', 'Interior', '🛋️', '#9b59b6'),
    ('exterior', 'الخارجية', 'Exterior', '🚗', '#34495e'),
    ('ac_heating', 'التهوية والتدفئة', 'AC & Heating', '❄️', '#1abc9c')
ON CONFLICT (code) DO NOTHING;

-- ===================================================================
-- 8. جدول المشاكل المكتشفة
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_problems (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections_v2(id),
    problem_category_id INTEGER NOT NULL REFERENCES problem_categories(id),
    
    title_ar VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    
    severity VARCHAR(20) DEFAULT 'low',         -- low, medium, high, critical
    status VARCHAR(20) DEFAULT 'noted',         -- noted, under_investigation, confirmed, resolved
    
    repair_cost DECIMAL(10, 2),
    estimated_repair_time INTEGER,              -- بالساعات
    
    photo_before VARCHAR(500),
    photo_after VARCHAR(500),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspection_problems_inspection_id ON inspection_problems(inspection_id);
CREATE INDEX IF NOT EXISTS idx_inspection_problems_category_id ON inspection_problems(problem_category_id);

-- ===================================================================
-- 9. جدول التقييمات والملاحظات
-- ===================================================================

CREATE TABLE IF NOT EXISTS inspection_ratings (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections_v2(id),
    
    -- من قيّم
    rated_by_id INTEGER NOT NULL REFERENCES users(id),
    rated_role VARCHAR(50),                     -- customer, supervisor, sales
    
    -- التقييمات
    overall_rating INTEGER,                     -- 1-5
    inspector_professionalism INTEGER,          -- 1-5
    report_quality INTEGER,                     -- 1-5
    timeliness INTEGER,                         -- 1-5
    
    -- الملاحظات
    comments TEXT,
    suggestions_ar TEXT,
    suggestions_en TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspection_ratings_inspection_id ON inspection_ratings(inspection_id);

-- ===================================================================
-- 10. رقابة الوصول (Permission Check View)
-- ===================================================================

CREATE OR REPLACE VIEW inspection_user_access AS
SELECT 
    i.id AS inspection_id,
    i.inspection_code,
    u.id AS user_id,
    u.email,
    r.name AS role_name,
    
    -- يمكن المشاهدة؟
    (i.visible_to_roles @> to_jsonb(r.name) 
     OR r.name = 'admin'
     OR i.inspector_id = u.id
     OR i.customer_id = (SELECT id FROM customers WHERE user_id = u.id LIMIT 1)
     OR i.supervisor_id = u.id) AS can_view,
    
    -- يمكن التعديل؟
    (i.editable_by_roles @> to_jsonb(r.name) 
     OR r.name = 'admin'
     OR (i.inspector_id = u.id AND i.status IN ('draft', 'in_progress'))) AS can_edit,
    
    -- يمكن الموافقة؟
    (r.name IN ('admin', 'supervisor') AND i.status = 'completed') AS can_approve
    
FROM users u
JOIN roles r ON u.role_id = r.id
CROSS JOIN inspections_v2 i;

-- ===================================================================
-- 11. دوال مساعدة
-- ===================================================================

-- دالة للتحقق من صلاحية المستخدم في الفحص
CREATE OR REPLACE FUNCTION user_can_view_inspection(p_user_id INTEGER, p_inspection_id INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM inspection_user_access
        WHERE user_id = p_user_id 
        AND inspection_id = p_inspection_id
        AND can_view = TRUE
    );
END;
$$ LANGUAGE plpgsql;

-- دالة للتحقق من صلاحية التعديل
CREATE OR REPLACE FUNCTION user_can_edit_inspection(p_user_id INTEGER, p_inspection_id INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM inspection_user_access
        WHERE user_id = p_user_id 
        AND inspection_id = p_inspection_id
        AND can_edit = TRUE
    );
END;
$$ LANGUAGE plpgsql;

-- دالة لإنشاء رقم فحص فريد
CREATE OR REPLACE FUNCTION generate_inspection_code()
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'INS-' || TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDD') || '-' || LPAD(nextval('inspection_code_seq')::TEXT, 4, '0');
EXCEPTION WHEN OTHERS THEN
    CREATE SEQUENCE inspection_code_seq START WITH 1;
    RETURN 'INS-' || TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDD') || '-' || LPAD(nextval('inspection_code_seq')::TEXT, 4, '0');
END;
$$ LANGUAGE plpgsql;

-- ===================================================================
-- 12. Triggers للتدقيق التلقائي
-- ===================================================================

CREATE OR REPLACE FUNCTION track_inspection_changes()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO inspection_history (inspection_id, action, old_values, new_values, changed_by_id)
    VALUES (
        NEW.id,
        CASE WHEN OLD.id IS NULL THEN 'created' ELSE 'updated' END,
        to_jsonb(OLD),
        to_jsonb(NEW),
        COALESCE(NEW.last_modified_by_id, NEW.created_by_id)
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER inspection_audit_trigger
AFTER INSERT OR UPDATE ON inspections_v2
FOR EACH ROW
EXECUTE FUNCTION track_inspection_changes();

-- ===================================================================
-- 13. تقرير إحصائي (View)
-- ===================================================================

CREATE OR REPLACE VIEW inspection_statistics AS
SELECT 
    DATE_TRUNC('day', i.created_at)::DATE AS inspection_date,
    it.name_ar AS inspection_type,
    COUNT(*) AS total_inspections,
    COUNT(CASE WHEN i.status = 'completed' THEN 1 END) AS completed_count,
    COUNT(CASE WHEN i.status = 'in_progress' THEN 1 END) AS in_progress_count,
    AVG(EXTRACT(HOUR FROM (i.completed_at - i.started_at))) AS avg_duration_hours,
    AVG(i.actual_cost) AS avg_cost
FROM inspections_v2 i
LEFT JOIN inspection_types it ON i.inspection_type_id = it.id
GROUP BY DATE_TRUNC('day', i.created_at), it.name_ar;

-- ===================================================================
-- 14. تحديث الصلاحيات في RBAC
-- ===================================================================

-- إضافة صلاحيات الفحص إلى جدول الصلاحيات
INSERT INTO permissions (resource, action, category, description_ar, description_en)
VALUES 
    ('inspections', 'create', 'inspection', 'إنشاء فحص جديد', 'Create new inspection'),
    ('inspections', 'view', 'inspection', 'عرض الفحوصات', 'View inspections'),
    ('inspections', 'edit', 'inspection', 'تعديل الفحوصات', 'Edit inspections'),
    ('inspections', 'delete', 'inspection', 'حذف الفحوصات', 'Delete inspections'),
    ('inspections', 'approve', 'inspection', 'الموافقة على الفحوصات', 'Approve inspections'),
    ('inspections', 'transfer_to_sales', 'inspection', 'نقل الفحص للمبيعات', 'Transfer inspection to sales'),
    ('inspection_types', 'manage', 'inspection', 'إدارة أنواع الفحص', 'Manage inspection types'),
    ('inspection_templates', 'manage', 'inspection', 'إدارة قوالب الفحص', 'Manage inspection templates'),
    ('inspection_attachments', 'upload', 'inspection', 'رفع مرفقات الفحص', 'Upload inspection attachments'),
    ('inspection_attachments', 'delete', 'inspection', 'حذف المرفقات', 'Delete attachments')
ON CONFLICT (resource, action) DO NOTHING;

-- ربط الصلاحيات بالأدوار
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.name = 'engineer' 
AND p.resource = 'inspections'
AND p.action IN ('create', 'view', 'edit', 'upload')
ON CONFLICT DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.name = 'supervisor'
AND p.resource = 'inspections'
AND p.action IN ('view', 'approve', 'transfer_to_sales')
ON CONFLICT DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.name = 'admin'
ON CONFLICT DO NOTHING;

COMMIT;