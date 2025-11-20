-- ===================================================================
-- خدمة الفحص الأولي - قاعدة البيانات الكاملة
-- Inspection Service - Complete Database Schema
-- ===================================================================

-- ===================================================================
-- جداول الأدوار والمستخدمين
-- ===================================================================

-- جدول الأدوار
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    description TEXT,
    permissions JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول المستخدمين
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    role_id INTEGER REFERENCES roles(id),
    specialization VARCHAR(100),  -- للمهندسين
    employee_id VARCHAR(50) UNIQUE,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    profile_image VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- إنشاء فهرس على البريد الإلكتروني
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role_id ON users(role_id);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);

-- ===================================================================
-- جداول العملاء والمركبات
-- ===================================================================

-- جدول العملاء
CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    customer_code VARCHAR(20) UNIQUE NOT NULL,
    company_name VARCHAR(255),
    tax_number VARCHAR(50),
    address TEXT,
    city VARCHAR(100),
    country VARCHAR(100) DEFAULT 'Yemen',
    emergency_contact VARCHAR(20),
    preferred_language VARCHAR(10) DEFAULT 'ar',
    customer_type VARCHAR(20) DEFAULT 'individual',
    credit_limit DECIMAL(15, 2) DEFAULT 0,
    is_vip BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_customers_customer_code ON customers(customer_code);
CREATE INDEX IF NOT EXISTS idx_customers_company_name ON customers(company_name);

-- جدول ماركات المركبات
CREATE TABLE IF NOT EXISTS vehicle_brands (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    logo_url VARCHAR(255),
    country_origin VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول موديلات المركبات
CREATE TABLE IF NOT EXISTS vehicle_models (
    id SERIAL PRIMARY KEY,
    brand_id INTEGER NOT NULL REFERENCES vehicle_brands(id),
    name VARCHAR(100) NOT NULL,
    year_from INTEGER,
    year_to INTEGER,
    engine_types JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_vehicle_models_brand_id ON vehicle_models(brand_id);

-- جدول المركبات
CREATE TABLE IF NOT EXISTS vehicles (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    brand_id INTEGER REFERENCES vehicle_brands(id),
    model_id INTEGER REFERENCES vehicle_models(id),
    license_plate VARCHAR(20) NOT NULL,
    vin VARCHAR(50) UNIQUE,
    year INTEGER,
    color VARCHAR(50),
    engine_type VARCHAR(100),
    transmission VARCHAR(50),
    fuel_type VARCHAR(50),
    mileage INTEGER,
    insurance_company VARCHAR(255),
    insurance_expiry TIMESTAMP,
    last_service_date TIMESTAMP,
    notes TEXT,
    images JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_vehicles_customer_id ON vehicles(customer_id);
CREATE INDEX IF NOT EXISTS idx_vehicles_license_plate ON vehicles(license_plate);
CREATE INDEX IF NOT EXISTS idx_vehicles_vin ON vehicles(vin);

-- ===================================================================
-- جداول الخدمات
-- ===================================================================

-- جدول فئات الخدمات
CREATE TABLE IF NOT EXISTS service_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الخدمات
CREATE TABLE IF NOT EXISTS services (
    id SERIAL PRIMARY KEY,
    category_id INTEGER REFERENCES service_categories(id),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    base_price DECIMAL(10, 2),
    estimated_duration INTEGER,  -- بالدقائق
    required_specialization VARCHAR(100),
    difficulty_level INTEGER DEFAULT 1,
    warranty_period INTEGER DEFAULT 30,  -- بالأيام
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_services_category_id ON services(category_id);
CREATE INDEX IF NOT EXISTS idx_services_is_active ON services(is_active);

-- ===================================================================
-- جداول الفحوصات
-- ===================================================================

-- جدول الفحوصات الرئيسية
CREATE TABLE IF NOT EXISTS inspections (
    id SERIAL PRIMARY KEY,
    inspection_code VARCHAR(20) UNIQUE NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES customers(id),
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(id),
    inspector_id INTEGER NOT NULL REFERENCES users(id),
    inspection_type VARCHAR(20) DEFAULT 'standard',  -- standard, custom
    status VARCHAR(20) DEFAULT 'in_progress',  -- in_progress, completed, transferred_to_sales
    findings TEXT,
    recommendations TEXT,
    priority_level INTEGER DEFAULT 1,  -- 1-5
    estimated_cost DECIMAL(15, 2),
    estimated_duration INTEGER,  -- بالساعات
    attachments JSONB DEFAULT '[]',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    transferred_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspections_inspection_code ON inspections(inspection_code);
CREATE INDEX IF NOT EXISTS idx_inspections_customer_id ON inspections(customer_id);
CREATE INDEX IF NOT EXISTS idx_inspections_vehicle_id ON inspections(vehicle_id);
CREATE INDEX IF NOT EXISTS idx_inspections_inspector_id ON inspections(inspector_id);
CREATE INDEX IF NOT EXISTS idx_inspections_status ON inspections(status);
CREATE INDEX IF NOT EXISTS idx_inspections_created_at ON inspections(created_at);

-- جدول خدمات الفحص
CREATE TABLE IF NOT EXISTS inspection_services (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER NOT NULL REFERENCES inspections(id),
    service_id INTEGER NOT NULL REFERENCES services(id),
    assigned_engineer_id INTEGER REFERENCES users(id),
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10, 2),
    total_price DECIMAL(10, 2),
    notes TEXT,
    is_approved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_inspection_services_inspection_id ON inspection_services(inspection_id);
CREATE INDEX IF NOT EXISTS idx_inspection_services_service_id ON inspection_services(service_id);
CREATE INDEX IF NOT EXISTS idx_inspection_services_assigned_engineer_id ON inspection_services(assigned_engineer_id);

-- ===================================================================
-- جدول سجل النشاط
-- ===================================================================

CREATE TABLE IF NOT EXISTS activity_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id INTEGER,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_activity_logs_user_id ON activity_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_activity_logs_resource_type ON activity_logs(resource_type);
CREATE INDEX IF NOT EXISTS idx_activity_logs_created_at ON activity_logs(created_at);

-- ===================================================================
-- جداول الإشعارات
-- ===================================================================

CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    message TEXT,
    notification_type VARCHAR(50),
    data JSONB,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);

-- ===================================================================
-- وظائف التحديث التلقائي
-- ===================================================================

-- تحديث تاريخ التحديث تلقائياً للأدوار
CREATE OR REPLACE FUNCTION update_roles_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_roles_updated_at
BEFORE UPDATE ON roles
FOR EACH ROW
EXECUTE FUNCTION update_roles_timestamp();

-- تحديث تاريخ التحديث تلقائياً للمستخدمين
CREATE OR REPLACE FUNCTION update_users_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_users_timestamp();

-- تحديث تاريخ التحديث تلقائياً للعملاء
CREATE OR REPLACE FUNCTION update_customers_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_customers_updated_at
BEFORE UPDATE ON customers
FOR EACH ROW
EXECUTE FUNCTION update_customers_timestamp();

-- تحديث تاريخ التحديث تلقائياً للمركبات
CREATE OR REPLACE FUNCTION update_vehicles_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_vehicles_updated_at
BEFORE UPDATE ON vehicles
FOR EACH ROW
EXECUTE FUNCTION update_vehicles_timestamp();

-- تحديث تاريخ التحديث تلقائياً للخدمات
CREATE OR REPLACE FUNCTION update_services_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_services_updated_at
BEFORE UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION update_services_timestamp();

-- تحديث تاريخ التحديث تلقائياً للفحوصات
CREATE OR REPLACE FUNCTION update_inspections_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_inspections_updated_at
BEFORE UPDATE ON inspections
FOR EACH ROW
EXECUTE FUNCTION update_inspections_timestamp();

-- ===================================================================
-- بيانات أولية
-- ===================================================================

-- إدراج الأدوار الأساسية
INSERT INTO roles (name, display_name, description, permissions) VALUES
    ('admin', 'مسؤول النظام', 'مسؤول بصلاحيات كاملة', '{"create": true, "read": true, "update": true, "delete": true}'),
    ('inspector', 'مفتش', 'يقوم بإجراء الفحوصات الأولية', '{"create": true, "read": true, "update": true, "delete": false}'),
    ('engineer', 'مهندس', 'يقوم بتنفيذ الخدمات', '{"create": false, "read": true, "update": true, "delete": false}'),
    ('sales', 'موظف مبيعات', 'يدير عروض الأسعار والطلبات', '{"create": true, "read": true, "update": true, "delete": false}'),
    ('manager', 'مدير', 'يدير العمليات', '{"create": true, "read": true, "update": true, "delete": true}')
ON CONFLICT DO NOTHING;

-- إدراج ماركات المركبات الشهيرة
INSERT INTO vehicle_brands (name, logo_url, country_origin, is_active) VALUES
    ('تويوتا', '/logos/toyota.png', 'اليابان', TRUE),
    ('هونداي', '/logos/hyundai.png', 'كوريا الجنوبية', TRUE),
    ('ياماها', '/logos/yamaha.png', 'اليابان', TRUE),
    ('سوزوكي', '/logos/suzuki.png', 'اليابان', TRUE),
    ('كيا', '/logos/kia.png', 'كوريا الجنوبية', TRUE),
    ('شيفروليه', '/logos/chevrolet.png', 'الولايات المتحدة', TRUE),
    ('بي إم دبليو', '/logos/bmw.png', 'ألمانيا', TRUE),
    ('مرسيدس', '/logos/mercedes.png', 'ألمانيا', TRUE),
    ('نيسان', '/logos/nissan.png', 'اليابان', TRUE),
    ('مازدا', '/logos/mazda.png', 'اليابان', TRUE)
ON CONFLICT DO NOTHING;

-- إدراج فئات الخدمات
INSERT INTO service_categories (name, description, icon, is_active) VALUES
    ('الصيانة الدورية', 'خدمات الصيانة الدورية والفحص', 'maintenance', TRUE),
    ('إصلاح المحرك', 'إصلاح وتطوير المحرك', 'engine', TRUE),
    ('الكهرباء', 'خدمات كهربائية ومولدات', 'electrical', TRUE),
    ('السباكة', 'إصلاح المبردات والمضخات', 'plumbing', TRUE),
    ('الهيكل والدهان', 'إصلاح الهيكل والدهان والتجميل', 'body_paint', TRUE),
    ('الإطارات والعجلات', 'خدمات الإطارات والموازنة', 'tires', TRUE),
    ('الفرامل والمعلقات', 'فحص وإصلاح الفرامل والمعلقات', 'brakes', TRUE),
    ('السماعات والتكييف', 'خدمات الصوتيات والتكييف', 'audio_ac', TRUE),
    ('الأنوار والشبابيك', 'إصلاح الأنوار والشبابيك والأقفال', 'lights', TRUE),
    ('الفحص الشامل', 'فحص شامل للمركبة', 'inspection', TRUE)
ON CONFLICT DO NOTHING;

-- إدراج خدمات تجريبية
INSERT INTO services (category_id, name, description, base_price, estimated_duration, required_specialization, difficulty_level, warranty_period, is_active) VALUES
    (1, 'تغيير الزيت والمرشح', 'تغيير زيت المحرك والمرشح', 150, 30, 'general', 1, 30, TRUE),
    (1, 'فحص شمعات الاشتعال', 'فحص واستبدال شمعات الاشتعال', 200, 45, 'general', 1, 30, TRUE),
    (2, 'إصلاح المحرك', 'إصلاح عطل في المحرك', 500, 240, 'engine', 3, 60, TRUE),
    (3, 'فحص البطارية والكهرباء', 'فحص شامل للبطارية والأنظمة الكهربائية', 100, 30, 'electrical', 1, 30, TRUE),
    (4, 'فحص المبرد', 'فحص ملء نظام المبرد', 80, 20, 'general', 1, 30, TRUE),
    (5, 'إصلاح الهيكل الخفيف', 'إصلاح التجاعيد والأضرار الخفيفة', 300, 120, 'body', 2, 30, TRUE),
    (6, 'موازنة الإطارات', 'موازنة وفحص الإطارات', 120, 45, 'tires', 1, 30, TRUE),
    (7, 'فحص الفرامل', 'فحص شامل للفرامل والمساعدات', 200, 60, 'brakes', 2, 30, TRUE),
    (8, 'تركيب نظام صوت', 'تركيب نظام صوتي احترافي', 800, 180, 'audio', 2, 90, TRUE),
    (10, 'فحص شامل 50 نقطة', 'فحص شامل للمركبة على 50 نقطة', 250, 90, 'general', 1, 30, TRUE)
ON CONFLICT DO NOTHING;

-- ===================================================================
-- التعليقات
-- ===================================================================

COMMENT ON TABLE roles IS 'جدول الأدوار والصلاحيات';
COMMENT ON TABLE users IS 'جدول المستخدمين والموظفين';
COMMENT ON TABLE customers IS 'جدول العملاء والشركات';
COMMENT ON TABLE vehicles IS 'جدول المركبات';
COMMENT ON TABLE services IS 'جدول الخدمات المقدمة';
COMMENT ON TABLE inspections IS 'جدول الفحوصات الأولية';
COMMENT ON TABLE inspection_services IS 'جدول ربط الفحوصات بالخدمات والمهندسين';
COMMENT ON TABLE activity_logs IS 'سجل أنشطة المستخدمين';
COMMENT ON TABLE notifications IS 'جدول الإشعارات';

-- ===================================================================
-- الانتهاء
-- ===================================================================

SELECT 'تم إنشاء جميع جداول خدمة الفحص بنجاح' AS status;