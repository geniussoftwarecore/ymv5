-- ============================================================================
-- PHASE 14: Engineers Management System
-- Database Schema for Engineer Profiles, Specializations, and Performance
-- ============================================================================

-- ============================================================================
-- 1. ENGINEER PROFILES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE,
    specialization TEXT NOT NULL,
    expertise_level VARCHAR(20) DEFAULT 'intermediate' CHECK (expertise_level IN ('beginner', 'intermediate', 'expert')),
    certification_number VARCHAR(100),
    certification_expiry TIMESTAMP,
    experience_years INTEGER DEFAULT 0 CHECK (experience_years >= 0),
    profile_picture_url TEXT,
    profile_picture_base64 TEXT,
    bio_ar TEXT,
    bio_en TEXT,
    rating DECIMAL(3, 2) DEFAULT 0.00 CHECK (rating >= 0 AND rating <= 5),
    total_ratings INTEGER DEFAULT 0,
    total_tasks_completed INTEGER DEFAULT 0,
    is_available BOOLEAN DEFAULT true,
    availability_hours JSONB DEFAULT '{"from": "08:00", "to": "18:00"}',
    languages JSONB DEFAULT '["ar", "en"]',
    certifications JSONB DEFAULT '[]'::jsonb,
    performance_score DECIMAL(5, 2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================================
-- 2. ENGINEER SERVICES TABLE (Many-to-Many)
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_services (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    proficiency_level VARCHAR(20) DEFAULT 'intermediate' CHECK (proficiency_level IN ('beginner', 'intermediate', 'expert')),
    years_of_experience INTEGER DEFAULT 0,
    total_completed INTEGER DEFAULT 0,
    success_rate DECIMAL(5, 2) DEFAULT 100.00,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT true,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
    UNIQUE(engineer_id, service_id)
);

-- ============================================================================
-- 3. ENGINEER RATINGS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_ratings (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    customer_id INTEGER NOT NULL,
    task_id INTEGER,
    rating DECIMAL(3, 2) NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review_ar TEXT,
    review_en TEXT,
    review_categories JSONB DEFAULT '{"professionalism": 5, "punctuality": 5, "quality": 5}'::jsonb,
    is_verified BOOLEAN DEFAULT false,
    verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================================
-- 4. ENGINEER PERFORMANCE TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_performance (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL UNIQUE,
    total_tasks INTEGER DEFAULT 0,
    completed_tasks INTEGER DEFAULT 0,
    failed_tasks INTEGER DEFAULT 0,
    average_rating DECIMAL(3, 2) DEFAULT 0.00,
    completion_time_avg INTEGER DEFAULT 0,
    customer_satisfaction DECIMAL(5, 2) DEFAULT 0.00,
    on_time_completion_rate DECIMAL(5, 2) DEFAULT 0.00,
    quality_score DECIMAL(5, 2) DEFAULT 0.00,
    efficiency_score DECIMAL(5, 2) DEFAULT 0.00,
    total_performance_score DECIMAL(5, 2) DEFAULT 0.00,
    monthly_target_achievement DECIMAL(5, 2) DEFAULT 0.00,
    badges JSONB DEFAULT '[]'::jsonb,
    achievements JSONB DEFAULT '[]'::jsonb,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE
);

-- ============================================================================
-- 5. ENGINEER AVAILABILITY TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_availability (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    day_of_week VARCHAR(10) CHECK (day_of_week IN ('SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI')),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_available BOOLEAN DEFAULT true,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    UNIQUE(engineer_id, day_of_week)
);

-- ============================================================================
-- 6. ENGINEER TASKS/ASSIGNMENTS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_task_assignments (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    work_order_id INTEGER NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
    notes TEXT,
    time_spent_minutes INTEGER,
    quality_feedback TEXT,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (work_order_id) REFERENCES work_orders(id) ON DELETE CASCADE
);

-- ============================================================================
-- 7. ENGINEER CHANGE LOG TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_change_logs (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    changed_by INTEGER NOT NULL,
    change_type VARCHAR(20) CHECK (change_type IN ('create', 'update', 'delete', 'status_change')),
    field_name VARCHAR(100),
    old_value TEXT,
    new_value TEXT,
    change_reason TEXT,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================================
-- 8. ENGINEER NOTIFICATIONS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_notifications (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    notification_type VARCHAR(50) CHECK (notification_type IN ('new_assignment', 'rating_received', 'performance_alert', 'system_message', 'task_update')),
    title_ar VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NOT NULL,
    message_ar TEXT NOT NULL,
    message_en TEXT NOT NULL,
    severity VARCHAR(20) DEFAULT 'info' CHECK (severity IN ('info', 'warning', 'critical')),
    related_task_id INTEGER,
    is_read BOOLEAN DEFAULT false,
    read_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE
);

-- ============================================================================
-- 9. ENGINEER CERTIFICATES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_certificates (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,
    certificate_name_ar VARCHAR(255) NOT NULL,
    certificate_name_en VARCHAR(255) NOT NULL,
    issuing_authority VARCHAR(255),
    issue_date DATE NOT NULL,
    expiry_date DATE,
    certificate_number VARCHAR(100),
    certificate_url TEXT,
    is_verified BOOLEAN DEFAULT false,
    verified_by INTEGER,
    verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (engineer_id) REFERENCES engineer_profiles(id) ON DELETE CASCADE,
    FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================================
-- 10. VIEWS
-- ============================================================================

-- Complete Engineer View with All Related Data
CREATE OR REPLACE VIEW engineers_complete_view AS
SELECT
    ep.id,
    ep.user_id,
    u.email,
    u.full_name,
    u.phone_number,
    ep.specialization,
    ep.expertise_level,
    ep.certification_number,
    ep.certification_expiry,
    ep.experience_years,
    ep.profile_picture_url,
    ep.bio_ar,
    ep.bio_en,
    ep.rating,
    ep.total_ratings,
    ep.total_tasks_completed,
    ep.is_available,
    ep.performance_score,
    ep.is_active,
    ep.created_at,
    ep.updated_at,
    COUNT(DISTINCT es.service_id) as total_services,
    COALESCE(AVG(er.rating), 0)::DECIMAL(3,2) as average_rating,
    COUNT(DISTINCT er.id) as rating_count,
    ep_perf.completed_tasks,
    ep_perf.average_rating as performance_rating,
    ep_perf.on_time_completion_rate
FROM engineer_profiles ep
LEFT JOIN users u ON ep.user_id = u.id
LEFT JOIN engineer_services es ON ep.id = es.engineer_id AND es.is_active = true
LEFT JOIN engineer_ratings er ON ep.id = er.engineer_id
LEFT JOIN engineer_performance ep_perf ON ep.id = ep_perf.engineer_id
GROUP BY
    ep.id, u.id, ep_perf.id;

-- Engineer with Active Services
CREATE OR REPLACE VIEW engineers_with_services_view AS
SELECT
    ep.id as engineer_id,
    ep.user_id,
    u.full_name,
    ep.specialization,
    ep.expertise_level,
    s.id as service_id,
    s.name_ar,
    s.name_en,
    s.description_ar,
    es.proficiency_level,
    es.total_completed,
    es.success_rate
FROM engineer_profiles ep
LEFT JOIN users u ON ep.user_id = u.id
LEFT JOIN engineer_services es ON ep.id = es.engineer_id AND es.is_active = true
LEFT JOIN services s ON es.service_id = s.id
WHERE ep.is_active = true
ORDER BY ep.specialization, u.full_name;

-- Available Engineers for Assignment
CREATE OR REPLACE VIEW available_engineers_view AS
SELECT
    ep.id,
    u.full_name,
    ep.specialization,
    ep.expertise_level,
    ep.rating,
    ep.total_tasks_completed,
    ep.is_available,
    ep_perf.total_performance_score,
    COUNT(DISTINCT ета.id) as pending_tasks
FROM engineer_profiles ep
LEFT JOIN users u ON ep.user_id = u.id
LEFT JOIN engineer_performance ep_perf ON ep.id = ep_perf.engineer_id
LEFT JOIN engineer_task_assignments ета ON ep.id = ета.engineer_id AND ета.status = 'pending'
WHERE ep.is_active = true AND ep.is_available = true
GROUP BY ep.id, u.full_name, ep_perf.id
ORDER BY ep_perf.total_performance_score DESC;

-- ============================================================================
-- 11. FUNCTIONS
-- ============================================================================

-- Function to calculate engineer performance score
CREATE OR REPLACE FUNCTION calculate_engineer_performance(p_engineer_id INTEGER)
RETURNS DECIMAL(5, 2) AS $$
DECLARE
    v_completion_rate DECIMAL(5, 2);
    v_average_rating DECIMAL(3, 2);
    v_on_time_rate DECIMAL(5, 2);
    v_performance_score DECIMAL(5, 2);
BEGIN
    SELECT 
        (COUNT(CASE WHEN status = 'completed' THEN 1 END)::DECIMAL / NULLIF(COUNT(*), 0) * 100)::DECIMAL(5, 2),
        COALESCE(AVG(er.rating), 0)::DECIMAL(3, 2),
        (COUNT(CASE WHEN DATE(completed_at) <= DATE(assigned_at + INTERVAL '2 days') THEN 1 END)::DECIMAL / 
         NULLIF(COUNT(CASE WHEN completed_at IS NOT NULL THEN 1 END), 0) * 100)::DECIMAL(5, 2)
    INTO v_completion_rate, v_average_rating, v_on_time_rate
    FROM engineer_task_assignments eta
    LEFT JOIN engineer_ratings er ON eta.engineer_id = er.engineer_id
    WHERE eta.engineer_id = p_engineer_id
    AND eta.completed_at >= NOW() - INTERVAL '90 days';

    v_performance_score := COALESCE(v_completion_rate * 0.4 + v_average_rating * 20 + v_on_time_rate * 0.4, 0);
    
    RETURN LEAST(GREATEST(v_performance_score, 0), 100);
END;
$$ LANGUAGE plpgsql;

-- Function to get available engineers for a specific service
CREATE OR REPLACE FUNCTION get_available_engineers_for_service(p_service_id INTEGER)
RETURNS TABLE (
    engineer_id INTEGER,
    full_name VARCHAR,
    specialization TEXT,
    expertise_level VARCHAR,
    rating DECIMAL,
    performance_score DECIMAL,
    available_until TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        ep.id,
        u.full_name,
        ep.specialization,
        ep.expertise_level,
        ep.rating,
        ep_perf.total_performance_score,
        (ep.availability_hours ->> 'until')::TIMESTAMP
    FROM engineer_profiles ep
    LEFT JOIN users u ON ep.user_id = u.id
    LEFT JOIN engineer_performance ep_perf ON ep.id = ep_perf.engineer_id
    WHERE ep.is_active = true
    AND ep.is_available = true
    AND EXISTS (
        SELECT 1 FROM engineer_services es
        WHERE es.engineer_id = ep.id
        AND es.service_id = p_service_id
        AND es.is_active = true
    )
    ORDER BY ep_perf.total_performance_score DESC;
END;
$$ LANGUAGE plpgsql;

-- Function to update engineer performance metrics
CREATE OR REPLACE FUNCTION update_engineer_performance_metrics(p_engineer_id INTEGER)
RETURNS VOID AS $$
DECLARE
    v_completed_count INTEGER;
    v_failed_count INTEGER;
    v_avg_rating DECIMAL(3, 2);
    v_on_time_rate DECIMAL(5, 2);
    v_performance_score DECIMAL(5, 2);
BEGIN
    SELECT
        COUNT(CASE WHEN status = 'completed' THEN 1 END),
        COUNT(CASE WHEN status = 'cancelled' THEN 1 END),
        COALESCE(AVG(er.rating), 0)::DECIMAL(3, 2),
        (COUNT(CASE WHEN DATE(completed_at) <= DATE(assigned_at + INTERVAL '2 days') THEN 1 END)::DECIMAL / 
         NULLIF(COUNT(CASE WHEN completed_at IS NOT NULL THEN 1 END), 0) * 100)::DECIMAL(5, 2)
    INTO v_completed_count, v_failed_count, v_avg_rating, v_on_time_rate
    FROM engineer_task_assignments eta
    LEFT JOIN engineer_ratings er ON eta.engineer_id = er.engineer_id
    WHERE eta.engineer_id = p_engineer_id;

    v_performance_score := LEAST(GREATEST(
        COALESCE(v_avg_rating * 20, 0) +
        COALESCE(v_on_time_rate * 0.4, 0),
        0
    ), 100);

    UPDATE engineer_performance
    SET
        total_tasks = COALESCE(v_completed_count + v_failed_count, 0),
        completed_tasks = COALESCE(v_completed_count, 0),
        failed_tasks = COALESCE(v_failed_count, 0),
        average_rating = v_avg_rating,
        on_time_completion_rate = COALESCE(v_on_time_rate, 0),
        total_performance_score = v_performance_score,
        last_updated = CURRENT_TIMESTAMP
    WHERE engineer_id = p_engineer_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 12. TRIGGERS
-- ============================================================================

-- Trigger to create performance record when engineer profile is created
CREATE OR REPLACE FUNCTION create_engineer_performance_record()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO engineer_performance (engineer_id)
    VALUES (NEW.id)
    ON CONFLICT (engineer_id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS engineer_profile_performance_trigger ON engineer_profiles;
CREATE TRIGGER engineer_profile_performance_trigger
AFTER INSERT ON engineer_profiles
FOR EACH ROW
EXECUTE FUNCTION create_engineer_performance_record();

-- Trigger to update engineer_profiles timestamp
CREATE OR REPLACE FUNCTION update_engineer_profiles_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS engineer_profiles_timestamp_trigger ON engineer_profiles;
CREATE TRIGGER engineer_profiles_timestamp_trigger
BEFORE UPDATE ON engineer_profiles
FOR EACH ROW
EXECUTE FUNCTION update_engineer_profiles_timestamp();

-- Trigger to log engineer changes
CREATE OR REPLACE FUNCTION log_engineer_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO engineer_change_logs (engineer_id, changed_by, change_type, field_name, old_value, new_value)
        VALUES (NEW.id, COALESCE(current_setting('user_id')::INTEGER, 1), 'update', 'various', '', '')
        ON CONFLICT DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS engineer_change_log_trigger ON engineer_profiles;
CREATE TRIGGER engineer_change_log_trigger
AFTER UPDATE ON engineer_profiles
FOR EACH ROW
EXECUTE FUNCTION log_engineer_changes();

-- ============================================================================
-- 13. INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_engineer_profiles_user_id ON engineer_profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_specialization ON engineer_profiles(specialization);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_expertise_level ON engineer_profiles(expertise_level);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_is_active ON engineer_profiles(is_active);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_is_available ON engineer_profiles(is_available);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_rating ON engineer_profiles(rating DESC);
CREATE INDEX IF NOT EXISTS idx_engineer_profiles_performance_score ON engineer_profiles(performance_score DESC);

CREATE INDEX IF NOT EXISTS idx_engineer_services_engineer_id ON engineer_services(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_services_service_id ON engineer_services(service_id);
CREATE INDEX IF NOT EXISTS idx_engineer_services_proficiency ON engineer_services(proficiency_level);

CREATE INDEX IF NOT EXISTS idx_engineer_ratings_engineer_id ON engineer_ratings(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_ratings_customer_id ON engineer_ratings(customer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_ratings_rating ON engineer_ratings(rating DESC);
CREATE INDEX IF NOT EXISTS idx_engineer_ratings_created_at ON engineer_ratings(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_engineer_task_assignments_engineer_id ON engineer_task_assignments(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_task_assignments_work_order_id ON engineer_task_assignments(work_order_id);
CREATE INDEX IF NOT EXISTS idx_engineer_task_assignments_status ON engineer_task_assignments(status);
CREATE INDEX IF NOT EXISTS idx_engineer_task_assignments_assigned_at ON engineer_task_assignments(assigned_at DESC);

CREATE INDEX IF NOT EXISTS idx_engineer_availability_engineer_id ON engineer_availability(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_availability_day ON engineer_availability(day_of_week);

CREATE INDEX IF NOT EXISTS idx_engineer_change_logs_engineer_id ON engineer_change_logs(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_change_logs_changed_by ON engineer_change_logs(changed_by);
CREATE INDEX IF NOT EXISTS idx_engineer_change_logs_created_at ON engineer_change_logs(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_engineer_notifications_engineer_id ON engineer_notifications(engineer_id);
CREATE INDEX IF NOT EXISTS idx_engineer_notifications_is_read ON engineer_notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_engineer_notifications_created_at ON engineer_notifications(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_engineer_certificates_engineer_id ON engineer_certificates(engineer_id);

-- ============================================================================
-- 14. PERMISSIONS FOR RBAC
-- ============================================================================

-- Insert permissions for engineer management
INSERT INTO permissions (name, description, category, is_active) VALUES
('engineer_view', 'View engineers list and details', 'engineer_management', true),
('engineer_create', 'Create new engineer profiles', 'engineer_management', true),
('engineer_update', 'Update engineer information', 'engineer_management', true),
('engineer_delete', 'Delete/deactivate engineers', 'engineer_management', true),
('engineer_manage_services', 'Assign and manage engineer services', 'engineer_management', true),
('engineer_manage_availability', 'Manage engineer availability', 'engineer_management', true),
('engineer_view_performance', 'View engineer performance metrics', 'engineer_management', true),
('engineer_manage_ratings', 'Manage engineer ratings and reviews', 'engineer_management', true)
ON CONFLICT (name) DO NOTHING;

-- Assign permissions to roles
-- Admin: Full access
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'admin' AND p.name IN ('engineer_view', 'engineer_create', 'engineer_update', 'engineer_delete', 'engineer_manage_services', 'engineer_manage_availability', 'engineer_view_performance', 'engineer_manage_ratings')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- Supervisor: View and manage
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'supervisor' AND p.name IN ('engineer_view', 'engineer_update', 'engineer_manage_services', 'engineer_view_performance')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- Engineer: View only
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'engineer' AND p.name IN ('engineer_view')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- ============================================================================
-- 15. SAMPLE DATA
-- ============================================================================

-- Note: Sample engineers will be created with actual user data from users table
-- This is a placeholder for reference

-- Create default availability schedules (commented - uncomment if needed)
/*
INSERT INTO engineer_availability (engineer_id, day_of_week, start_time, end_time, is_available)
VALUES 
    (1, 'SAT', '08:00', '17:00', true),
    (1, 'SUN', '08:00', '17:00', true),
    (1, 'MON', '08:00', '17:00', true),
    (1, 'TUE', '08:00', '17:00', true),
    (1, 'WED', '08:00', '17:00', true),
    (1, 'THU', '08:00', '17:00', true),
    (1, 'FRI', '08:00', '15:00', true);
*/

-- ============================================================================
-- 16. GRANTS (If using row-level security)
-- ============================================================================

-- Grant appropriate permissions based on user roles
-- This would be configured per deployment environment

COMMIT;

-- ============================================================================
-- End of Phase 14: Engineers Management Schema
-- ============================================================================