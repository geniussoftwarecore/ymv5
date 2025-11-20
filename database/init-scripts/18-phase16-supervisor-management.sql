-- ============================================================================
-- PHASE 16: SUPERVISOR MANAGEMENT SYSTEM
-- Complete SQL Schema for Supervisor Management Integration
-- ============================================================================
-- This schema creates a comprehensive supervisor management system with:
-- - Supervisor profiles and assignments
-- - Digital signature support (Base64 encoded)
-- - Task and team management
-- - Performance metrics and audit logging
-- - Complete RBAC integration with Phase 10
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. SUPERVISOR PROFILE TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    
    -- Profile Information
    phone VARCHAR(20) NOT NULL,
    profile_image_url VARCHAR(500),
    digital_signature_base64 TEXT, -- Base64 encoded supervisor signature
    department VARCHAR(100),
    
    -- Status Management
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended', 'on_leave')),
    is_verified BOOLEAN DEFAULT false,
    is_published BOOLEAN DEFAULT false,
    
    -- Statistics
    total_tasks_assigned INTEGER DEFAULT 0,
    total_tasks_completed INTEGER DEFAULT 0,
    total_inspections_approved INTEGER DEFAULT 0,
    average_rating NUMERIC(3, 2) DEFAULT 0.00,
    
    -- Activity Tracking
    last_activity_at TIMESTAMP,
    last_login_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_profiles_user_id ON supervisor_profiles(user_id);
CREATE INDEX idx_supervisor_profiles_status ON supervisor_profiles(status);
CREATE INDEX idx_supervisor_profiles_created_at ON supervisor_profiles(created_at);

-- ============================================================================
-- 2. SUPERVISOR ASSIGNMENTS TABLE
-- Links supervisors to teams/engineers for task management
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_assignments (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    engineer_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Assignment Details
    assignment_type VARCHAR(50) DEFAULT 'team_lead' CHECK (assignment_type IN ('team_lead', 'quality_checker', 'work_order_approver', 'sales_supervisor')),
    description TEXT,
    
    -- Status
    is_active BOOLEAN DEFAULT true,
    
    -- Dates
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    ended_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_assignments_supervisor_id ON supervisor_assignments(supervisor_id);
CREATE INDEX idx_supervisor_assignments_engineer_id ON supervisor_assignments(engineer_id);
CREATE INDEX idx_supervisor_assignments_is_active ON supervisor_assignments(is_active);
CREATE UNIQUE INDEX idx_supervisor_assignments_unique ON supervisor_assignments(supervisor_id, engineer_id, assignment_type) WHERE is_active = true;

-- ============================================================================
-- 3. SUPERVISOR TASK ASSIGNMENTS TABLE
-- Direct assignment of tasks to supervisors
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_task_assignments (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    work_order_id INTEGER NOT NULL REFERENCES work_orders(id) ON DELETE CASCADE,
    inspection_id INTEGER REFERENCES inspections(id) ON DELETE SET NULL,
    
    -- Task Details
    task_type VARCHAR(50) DEFAULT 'approval' CHECK (task_type IN ('approval', 'review', 'quality_check', 'signature', 'delivery_approval')),
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'approved', 'rejected', 'completed')),
    
    -- Notes and Comments
    notes TEXT,
    rejection_reason TEXT,
    
    -- Completion
    completed_at TIMESTAMP,
    completed_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    
    -- Digital Signature
    signed_at TIMESTAMP,
    signature_base64 TEXT,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_task_assignments_supervisor_id ON supervisor_task_assignments(supervisor_id);
CREATE INDEX idx_supervisor_task_assignments_work_order_id ON supervisor_task_assignments(work_order_id);
CREATE INDEX idx_supervisor_task_assignments_status ON supervisor_task_assignments(status);
CREATE INDEX idx_supervisor_task_assignments_task_type ON supervisor_task_assignments(task_type);

-- ============================================================================
-- 4. SUPERVISOR PERFORMANCE METRICS TABLE
-- Daily performance tracking and analytics
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_performance_metrics (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    
    -- Date Information
    metric_date DATE NOT NULL,
    
    -- Task Metrics
    tasks_assigned INTEGER DEFAULT 0,
    tasks_completed INTEGER DEFAULT 0,
    tasks_approved INTEGER DEFAULT 0,
    tasks_rejected INTEGER DEFAULT 0,
    
    -- Inspection Metrics
    inspections_reviewed INTEGER DEFAULT 0,
    inspections_approved INTEGER DEFAULT 0,
    inspections_rejected INTEGER DEFAULT 0,
    
    -- Performance Scores
    approval_rate NUMERIC(5, 2) DEFAULT 0.00,
    average_response_time_minutes NUMERIC(10, 2) DEFAULT 0.00,
    performance_score NUMERIC(5, 2) DEFAULT 0.00,
    
    -- Team Stats
    team_members_count INTEGER DEFAULT 0,
    team_satisfaction_rating NUMERIC(3, 2) DEFAULT 0.00,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(supervisor_id, metric_date)
);

CREATE INDEX idx_supervisor_performance_metrics_supervisor_id ON supervisor_performance_metrics(supervisor_id);
CREATE INDEX idx_supervisor_performance_metrics_metric_date ON supervisor_performance_metrics(metric_date);

-- ============================================================================
-- 5. SUPERVISOR AUDIT LOG TABLE
-- Complete audit trail for all supervisor actions
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_audit_logs (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    
    -- Action Details
    action_type VARCHAR(50) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    resource_id INTEGER,
    
    -- Old and New Values
    old_values JSONB,
    new_values JSONB,
    
    -- Actor Information
    performed_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    ip_address INET,
    user_agent TEXT,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_audit_logs_supervisor_id ON supervisor_audit_logs(supervisor_id);
CREATE INDEX idx_supervisor_audit_logs_action_type ON supervisor_audit_logs(action_type);
CREATE INDEX idx_supervisor_audit_logs_created_at ON supervisor_audit_logs(created_at);

-- ============================================================================
-- 6. SUPERVISOR QUALIFICATIONS TABLE
-- Track supervisor certifications and qualifications
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_qualifications (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    
    -- Qualification Info
    name VARCHAR(150) NOT NULL,
    certificate_number VARCHAR(100),
    issuing_body VARCHAR(150),
    
    -- Dates
    issued_date DATE NOT NULL,
    expiry_date DATE,
    
    -- Certificate Upload
    certificate_url VARCHAR(500),
    certificate_base64 TEXT,
    
    -- Verification
    is_verified BOOLEAN DEFAULT false,
    verified_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    verified_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_qualifications_supervisor_id ON supervisor_qualifications(supervisor_id);
CREATE INDEX idx_supervisor_qualifications_is_verified ON supervisor_qualifications(is_verified);

-- ============================================================================
-- 7. SUPERVISOR APPROVALS TABLE
-- Track all supervisor approvals for work orders and inspections
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_approvals (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    
    -- Approval Target
    work_order_id INTEGER REFERENCES work_orders(id) ON DELETE CASCADE,
    inspection_id INTEGER REFERENCES inspections(id) ON DELETE CASCADE,
    
    -- Approval Details
    approval_type VARCHAR(50) NOT NULL CHECK (approval_type IN ('work_order_completion', 'inspection_result', 'quality_pass', 'delivery_approval', 'payment_approval')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'on_hold')),
    
    -- Comments and Notes
    comments TEXT,
    rejection_reason TEXT,
    
    -- Digital Signature
    signature_timestamp TIMESTAMP,
    signature_base64 TEXT,
    
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_at TIMESTAMP
);

CREATE INDEX idx_supervisor_approvals_supervisor_id ON supervisor_approvals(supervisor_id);
CREATE INDEX idx_supervisor_approvals_work_order_id ON supervisor_approvals(work_order_id);
CREATE INDEX idx_supervisor_approvals_inspection_id ON supervisor_approvals(inspection_id);
CREATE INDEX idx_supervisor_approvals_status ON supervisor_approvals(status);
CREATE INDEX idx_supervisor_approvals_created_at ON supervisor_approvals(created_at);

-- ============================================================================
-- 8. SUPERVISOR ACTIVITY LOG TABLE
-- Real-time activity tracking
-- ============================================================================

CREATE TABLE IF NOT EXISTS supervisor_activity_logs (
    id SERIAL PRIMARY KEY,
    supervisor_id INTEGER NOT NULL REFERENCES supervisor_profiles(id) ON DELETE CASCADE,
    
    -- Activity
    activity_type VARCHAR(50) NOT NULL,
    activity_description TEXT,
    
    -- Context
    related_user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    related_work_order_id INTEGER,
    related_inspection_id INTEGER,
    
    -- Metadata
    ip_address INET,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supervisor_activity_logs_supervisor_id ON supervisor_activity_logs(supervisor_id);
CREATE INDEX idx_supervisor_activity_logs_activity_type ON supervisor_activity_logs(activity_type);
CREATE INDEX idx_supervisor_activity_logs_created_at ON supervisor_activity_logs(created_at);

-- ============================================================================
-- 9. SUPERVISOR PERMISSIONS VIEW
-- Comprehensive supervisor view with all related data
-- ============================================================================

CREATE OR REPLACE VIEW supervisor_complete_view AS
SELECT 
    sp.id as supervisor_id,
    u.id as user_id,
    u.full_name,
    u.email,
    sp.phone,
    sp.profile_image_url,
    sp.status,
    sp.is_verified,
    sp.total_tasks_assigned,
    sp.total_tasks_completed,
    sp.total_inspections_approved,
    sp.average_rating,
    sp.last_activity_at,
    sp.last_login_at,
    COUNT(DISTINCT sa.engineer_id) as team_members,
    COUNT(DISTINCT sta.id) as active_tasks,
    COALESCE(spm.performance_score, 0) as current_performance_score,
    sp.created_at,
    sp.updated_at
FROM supervisor_profiles sp
JOIN users u ON sp.user_id = u.id
LEFT JOIN supervisor_assignments sa ON sp.id = sa.supervisor_id AND sa.is_active = true
LEFT JOIN supervisor_task_assignments sta ON sp.id = sta.supervisor_id AND sta.status IN ('pending', 'in_progress')
LEFT JOIN supervisor_performance_metrics spm ON sp.id = spm.supervisor_id AND spm.metric_date = CURRENT_DATE
GROUP BY sp.id, u.id, spm.id;

COMMENT ON VIEW supervisor_complete_view IS 'Comprehensive view showing all supervisor information with related statistics';

-- ============================================================================
-- 10. PL/pgSQL FUNCTIONS
-- ============================================================================

-- Function: Update supervisor performance metrics
CREATE OR REPLACE FUNCTION update_supervisor_metrics(p_supervisor_id INTEGER)
RETURNS TABLE (
    tasks_completed INTEGER,
    inspections_approved INTEGER,
    performance_score NUMERIC
) AS $$
DECLARE
    v_date DATE := CURRENT_DATE;
    v_completed_count INTEGER;
    v_approved_count INTEGER;
    v_score NUMERIC;
BEGIN
    -- Count completed tasks
    SELECT COUNT(*) INTO v_completed_count
    FROM supervisor_task_assignments
    WHERE supervisor_id = p_supervisor_id
      AND DATE(completed_at) = v_date
      AND status = 'completed';
    
    -- Count approved inspections
    SELECT COUNT(*) INTO v_approved_count
    FROM supervisor_approvals
    WHERE supervisor_id = p_supervisor_id
      AND DATE(approved_at) = v_date
      AND status = 'approved';
    
    -- Calculate simple performance score (0-100)
    v_score := LEAST(100, (v_completed_count * 10) + (v_approved_count * 15));
    
    -- Update or insert metrics
    INSERT INTO supervisor_performance_metrics (
        supervisor_id, metric_date, tasks_completed, inspections_approved, performance_score
    ) VALUES (p_supervisor_id, v_date, v_completed_count, v_approved_count, v_score)
    ON CONFLICT (supervisor_id, metric_date)
    DO UPDATE SET
        tasks_completed = v_completed_count,
        inspections_approved = v_approved_count,
        performance_score = v_score,
        updated_at = CURRENT_TIMESTAMP;
    
    RETURN QUERY SELECT v_completed_count, v_approved_count, v_score;
END;
$$ LANGUAGE plpgsql;

-- Function: Log supervisor action
CREATE OR REPLACE FUNCTION log_supervisor_action(
    p_supervisor_id INTEGER,
    p_action_type VARCHAR,
    p_resource_type VARCHAR,
    p_resource_id INTEGER,
    p_old_values JSONB DEFAULT NULL,
    p_new_values JSONB DEFAULT NULL,
    p_performed_by INTEGER DEFAULT NULL
)
RETURNS INTEGER AS $$
DECLARE
    v_log_id INTEGER;
BEGIN
    INSERT INTO supervisor_audit_logs (
        supervisor_id, action_type, resource_type, resource_id,
        old_values, new_values, performed_by, created_at
    ) VALUES (
        p_supervisor_id, p_action_type, p_resource_type, p_resource_id,
        p_old_values, p_new_values, p_performed_by, CURRENT_TIMESTAMP
    )
    RETURNING id INTO v_log_id;
    
    RETURN v_log_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 11. RBAC INTEGRATION - Supervisor Permissions
-- ============================================================================

-- Insert supervisor-related permissions into RBAC permissions table
INSERT INTO permissions (resource, action, category, description_ar, description_en, is_active)
VALUES 
    ('supervisors', 'view', 'supervisor', 'عرض قائمة المشرفين', 'View supervisors list', true),
    ('supervisors', 'create', 'supervisor', 'إنشاء مشرف جديد', 'Create new supervisor', true),
    ('supervisors', 'update', 'supervisor', 'تعديل بيانات المشرف', 'Update supervisor data', true),
    ('supervisors', 'delete', 'supervisor', 'حذف المشرف', 'Delete supervisor', true),
    ('supervisors', 'assign_tasks', 'supervisor', 'إسناد المهام للمشرفين', 'Assign tasks to supervisors', true),
    ('supervisors', 'view_performance', 'supervisor', 'عرض أداء المشرفين', 'View supervisor performance', true),
    ('supervisors', 'approve_work_order', 'supervisor', 'اعتماد أوامر العمل', 'Approve work orders', true),
    ('supervisors', 'sign_digital', 'supervisor', 'التوقيع الرقمي', 'Digital signature', true),
    ('supervisors', 'view_audit_logs', 'supervisor', 'عرض سجلات التدقيق', 'View audit logs', true)
ON CONFLICT (resource, action) DO NOTHING;

-- Assign supervisor permissions to RBAC roles
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'supervisor'
  AND p.resource = 'supervisors'
  AND p.action IN ('view', 'assign_tasks', 'approve_work_order', 'sign_digital', 'view_performance')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- Admin gets all supervisor permissions
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'admin'
  AND p.resource = 'supervisors'
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- ============================================================================
-- 12. TRIGGERS for Automatic Updates
-- ============================================================================

-- Trigger: Update supervisor's last_activity_at
CREATE OR REPLACE FUNCTION update_supervisor_last_activity()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE supervisor_profiles
    SET last_activity_at = CURRENT_TIMESTAMP
    WHERE id = NEW.supervisor_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER supervisor_task_assignment_update_activity
AFTER INSERT OR UPDATE ON supervisor_task_assignments
FOR EACH ROW
EXECUTE FUNCTION update_supervisor_last_activity();

-- Trigger: Auto-update supervisor profile stats
CREATE OR REPLACE FUNCTION update_supervisor_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE supervisor_profiles
    SET 
        total_tasks_completed = (
            SELECT COUNT(*) FROM supervisor_task_assignments
            WHERE supervisor_id = NEW.supervisor_id AND status = 'completed'
        ),
        total_inspections_approved = (
            SELECT COUNT(*) FROM supervisor_approvals
            WHERE supervisor_id = NEW.supervisor_id AND status = 'approved'
        ),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.supervisor_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER supervisor_approval_update_stats
AFTER INSERT OR UPDATE ON supervisor_approvals
FOR EACH ROW
WHEN (NEW.status = 'approved')
EXECUTE FUNCTION update_supervisor_stats();

-- ============================================================================
-- 13. INDEXES for Performance Optimization
-- ============================================================================

CREATE INDEX idx_supervisor_profiles_user_id_status ON supervisor_profiles(user_id, status);
CREATE INDEX idx_supervisor_assignments_active ON supervisor_assignments(supervisor_id, is_active);
CREATE INDEX idx_supervisor_task_assignments_status_created ON supervisor_task_assignments(status, created_at);
CREATE INDEX idx_supervisor_performance_metrics_date_score ON supervisor_performance_metrics(metric_date, performance_score DESC);
CREATE INDEX idx_supervisor_audit_logs_supervisor_action ON supervisor_audit_logs(supervisor_id, action_type);
CREATE INDEX idx_supervisor_approvals_status_created ON supervisor_approvals(status, created_at DESC);

-- ============================================================================
-- 14. INITIAL DATA
-- ============================================================================

-- Sample supervisor profile data
-- (Assuming admin user exists with id=1)
INSERT INTO supervisor_profiles (user_id, phone, status, is_verified)
SELECT 
    u.id,
    '+967123456789',
    'active',
    true
FROM users u
WHERE u.full_name ILIKE '%supervisor%' OR u.full_name ILIKE '%مشرف%'
ON CONFLICT (user_id) DO NOTHING;

COMMIT;

-- ============================================================================
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE supervisor_profiles IS 'Main supervisor profile information with status and statistics';
COMMENT ON TABLE supervisor_assignments IS 'Team assignments linking supervisors to engineers';
COMMENT ON TABLE supervisor_task_assignments IS 'Individual task assignments to supervisors';
COMMENT ON TABLE supervisor_performance_metrics IS 'Daily performance tracking and analytics';
COMMENT ON TABLE supervisor_audit_logs IS 'Complete audit trail of all supervisor actions';
COMMENT ON TABLE supervisor_qualifications IS 'Supervisor certifications and qualifications';
COMMENT ON TABLE supervisor_approvals IS 'Supervisor approval tracking for work orders and inspections';
COMMENT ON TABLE supervisor_activity_logs IS 'Real-time activity logging';

-- ============================================================================
-- END OF PHASE 16 - SUPERVISOR MANAGEMENT SCHEMA
-- ============================================================================