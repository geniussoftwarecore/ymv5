-- ============================================================================
-- PHASE 17: Chat Module - Complete Chat System
-- Database Schema for comprehensive messaging system
-- ============================================================================

-- ============================================================================
-- CREATE ENUM TYPES
-- ============================================================================

CREATE TYPE chat_message_type AS ENUM (
    'text',
    'image',
    'file',
    'ai_response',
    'system',
    'work_order_notification',
    'inspection_notification',
    'sales_notification'
);

CREATE TYPE chat_room_type AS ENUM (
    'one_to_one',
    'group',
    'ai_support',
    'team_discussion',
    'work_order_chat'
);

CREATE TYPE chat_message_status AS ENUM (
    'sent',
    'delivered',
    'read',
    'failed'
);

CREATE TYPE chat_room_status AS ENUM (
    'active',
    'archived',
    'closed'
);

-- ============================================================================
-- CHAT ROOMS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_rooms (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type chat_room_type NOT NULL DEFAULT 'one_to_one',
    status chat_room_status NOT NULL DEFAULT 'active',
    
    -- Participants info
    created_by_id INTEGER NOT NULL REFERENCES users(id) ON DELETE SET NULL,
    participant_count INTEGER NOT NULL DEFAULT 2,
    
    -- Related entities (nullable for flexibility)
    work_order_id INTEGER REFERENCES work_orders(id) ON DELETE SET NULL,
    inspection_id INTEGER REFERENCES inspections(id) ON DELETE SET NULL,
    quote_id INTEGER,  -- For sales discussions
    
    -- Metadata
    last_message_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_message_text TEXT,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_favorite BOOLEAN DEFAULT FALSE,
    unread_count INTEGER DEFAULT 0,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    archived_at TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chat_room_has_valid_type CHECK (
        (type = 'one_to_one' AND work_order_id IS NULL AND inspection_id IS NULL AND quote_id IS NULL) OR
        (type != 'one_to_one')
    )
);

-- ============================================================================
-- CHAT PARTICIPANTS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_participants (
    id SERIAL PRIMARY KEY,
    chat_room_id INTEGER NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Roles in the room
    is_admin BOOLEAN DEFAULT FALSE,
    is_muted BOOLEAN DEFAULT FALSE,
    
    -- Read tracking
    last_read_at TIMESTAMP,
    unread_count INTEGER DEFAULT 0,
    
    -- Joined info
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    left_at TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(chat_room_id, user_id),
    CONSTRAINT participant_active_check CHECK (
        (is_active = TRUE AND left_at IS NULL) OR
        (is_active = FALSE AND left_at IS NOT NULL)
    )
);

-- ============================================================================
-- CHAT MESSAGES TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_messages (
    id SERIAL PRIMARY KEY,
    chat_room_id INTEGER NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
    sender_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Message content
    message_type chat_message_type NOT NULL DEFAULT 'text',
    content TEXT,
    
    -- For AI responses
    is_ai_generated BOOLEAN DEFAULT FALSE,
    ai_model VARCHAR(100),
    ai_confidence FLOAT,
    
    -- For file attachments
    attachment_url VARCHAR(500),
    attachment_name VARCHAR(255),
    attachment_size INTEGER,  -- in bytes
    attachment_type VARCHAR(50),  -- mime type
    
    -- Message status
    status chat_message_status NOT NULL DEFAULT 'sent',
    
    -- Reply to another message (threading)
    reply_to_id INTEGER REFERENCES chat_messages(id) ON DELETE SET NULL,
    
    -- Reaction/emoji (stored as JSON array)
    reactions JSONB,
    
    -- Related entities
    work_order_id INTEGER REFERENCES work_orders(id) ON DELETE SET NULL,
    inspection_id INTEGER REFERENCES inspections(id) ON DELETE SET NULL,
    quote_id INTEGER,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- Audit
    edited_by_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    edit_count INTEGER DEFAULT 0,
    edit_history JSONB,  -- stores previous versions
    
    CONSTRAINT valid_attachment CHECK (
        (message_type IN ('file', 'image') AND attachment_url IS NOT NULL) OR
        (message_type NOT IN ('file', 'image') AND attachment_url IS NULL)
    ),
    CONSTRAINT valid_ai_response CHECK (
        (is_ai_generated = TRUE AND ai_model IS NOT NULL) OR
        (is_ai_generated = FALSE)
    )
);

-- ============================================================================
-- MESSAGE READ RECEIPTS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS message_read_receipts (
    id SERIAL PRIMARY KEY,
    message_id INTEGER NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Timestamp when read
    read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(message_id, user_id)
);

-- ============================================================================
-- CHAT ATTACHMENTS TABLE (For file management)
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_attachments (
    id SERIAL PRIMARY KEY,
    message_id INTEGER NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
    
    -- File info
    file_name VARCHAR(255) NOT NULL,
    file_size INTEGER NOT NULL,  -- in bytes
    file_type VARCHAR(50) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    storage_path VARCHAR(500),
    
    -- Metadata
    uploaded_by_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    thumbnail_url VARCHAR(500),
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_file_size CHECK (file_size > 0 AND file_size <= 52428800)  -- Max 50MB
);

-- ============================================================================
-- CHAT SETTINGS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_settings (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    chat_room_id INTEGER NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
    
    -- Notifications
    notifications_enabled BOOLEAN DEFAULT TRUE,
    sound_enabled BOOLEAN DEFAULT TRUE,
    
    -- Display
    show_read_receipts BOOLEAN DEFAULT TRUE,
    show_typing_indicator BOOLEAN DEFAULT TRUE,
    
    -- Storage
    auto_download_media BOOLEAN DEFAULT FALSE,
    download_quality VARCHAR(20) DEFAULT 'standard',  -- low, standard, high
    
    -- Privacy
    allow_screenshots BOOLEAN DEFAULT TRUE,
    
    UNIQUE(user_id, chat_room_id)
);

-- ============================================================================
-- CHAT SEARCH HISTORY TABLE (For quick search)
-- ============================================================================

CREATE TABLE IF NOT EXISTS chat_search_history (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    chat_room_id INTEGER REFERENCES chat_rooms(id) ON DELETE CASCADE,
    
    search_term VARCHAR(255) NOT NULL,
    searched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- CREATE INDEXES FOR PERFORMANCE
-- ============================================================================

-- Chat rooms indexes
CREATE INDEX idx_chat_rooms_created_by ON chat_rooms(created_by_id);
CREATE INDEX idx_chat_rooms_work_order ON chat_rooms(work_order_id);
CREATE INDEX idx_chat_rooms_inspection ON chat_rooms(inspection_id);
CREATE INDEX idx_chat_rooms_status ON chat_rooms(status);
CREATE INDEX idx_chat_rooms_type ON chat_rooms(type);
CREATE INDEX idx_chat_rooms_updated_at ON chat_rooms(updated_at DESC);

-- Chat participants indexes
CREATE INDEX idx_chat_participants_room ON chat_participants(chat_room_id);
CREATE INDEX idx_chat_participants_user ON chat_participants(user_id);
CREATE INDEX idx_chat_participants_active ON chat_participants(chat_room_id) WHERE is_active = TRUE;
CREATE INDEX idx_chat_participants_unread ON chat_participants(user_id, unread_count);

-- Chat messages indexes
CREATE INDEX idx_chat_messages_room ON chat_messages(chat_room_id);
CREATE INDEX idx_chat_messages_sender ON chat_messages(sender_id);
CREATE INDEX idx_chat_messages_created_at ON chat_messages(chat_room_id, created_at DESC);
CREATE INDEX idx_chat_messages_type ON chat_messages(message_type);
CREATE INDEX idx_chat_messages_ai ON chat_messages(chat_room_id) WHERE is_ai_generated = TRUE;
CREATE INDEX idx_chat_messages_status ON chat_messages(status);
CREATE INDEX idx_chat_messages_work_order ON chat_messages(work_order_id);
CREATE INDEX idx_chat_messages_reply_to ON chat_messages(reply_to_id);

-- Message read receipts indexes
CREATE INDEX idx_message_receipts_message ON message_read_receipts(message_id);
CREATE INDEX idx_message_receipts_user ON message_read_receipts(user_id);

-- Chat attachments indexes
CREATE INDEX idx_attachments_message ON chat_attachments(message_id);
CREATE INDEX idx_attachments_uploaded_by ON chat_attachments(uploaded_by_id);

-- Chat settings indexes
CREATE INDEX idx_chat_settings_user ON chat_settings(user_id);
CREATE INDEX idx_chat_settings_room ON chat_settings(chat_room_id);

-- Chat search history
CREATE INDEX idx_search_history_user ON chat_search_history(user_id);
CREATE INDEX idx_search_history_room ON chat_search_history(chat_room_id);

-- ============================================================================
-- CREATE MATERIALIZED VIEWS FOR ANALYTICS
-- ============================================================================

CREATE MATERIALIZED VIEW chat_room_stats AS
SELECT 
    cr.id,
    cr.name,
    COUNT(DISTINCT cp.user_id) as participant_count,
    COUNT(DISTINCT cm.id) as total_messages,
    COUNT(DISTINCT CASE WHEN cm.is_ai_generated = TRUE THEN cm.id END) as ai_messages,
    MAX(cm.created_at) as last_activity,
    COUNT(DISTINCT CASE WHEN cm.sender_id = cr.created_by_id THEN cm.id END) as creator_messages
FROM chat_rooms cr
LEFT JOIN chat_participants cp ON cr.id = cp.chat_room_id AND cp.is_active = TRUE
LEFT JOIN chat_messages cm ON cr.id = cm.chat_room_id AND cm.deleted_at IS NULL
WHERE cr.status != 'closed'
GROUP BY cr.id, cr.name;

CREATE INDEX idx_chat_room_stats_id ON chat_room_stats(id);

-- ============================================================================
-- CREATE TRIGGER FUNCTIONS
-- ============================================================================

-- Function: Update chat room stats when message is sent
CREATE OR REPLACE FUNCTION update_chat_room_on_message()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE chat_rooms
    SET 
        last_message_at = CURRENT_TIMESTAMP,
        last_message_text = LEFT(NEW.content, 100),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.chat_room_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function: Update participant unread count
CREATE OR REPLACE FUNCTION update_participant_unread()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'delivered' OR NEW.status = 'sent' THEN
        UPDATE chat_participants
        SET unread_count = unread_count + 1
        WHERE chat_room_id = NEW.chat_room_id 
        AND user_id != NEW.sender_id
        AND is_active = TRUE;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function: Clear unread when message is read
CREATE OR REPLACE FUNCTION mark_message_as_read()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'read' THEN
        -- Get the count of unread messages for this room
        WITH unread_msgs AS (
            SELECT COUNT(*) as cnt
            FROM chat_messages
            WHERE chat_room_id = NEW.chat_room_id
            AND status IN ('sent', 'delivered')
            AND sender_id != NEW.sender_id
        )
        UPDATE chat_participants
        SET unread_count = GREATEST(0, (SELECT cnt FROM unread_msgs))
        WHERE chat_room_id = NEW.chat_room_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function: Log message edits
CREATE OR REPLACE FUNCTION log_message_edit()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.content != OLD.content THEN
        NEW.edit_history = COALESCE(NEW.edit_history, '[]'::jsonb) || jsonb_build_object(
            'old_content', OLD.content,
            'edited_at', CURRENT_TIMESTAMP,
            'edited_by', NEW.edited_by_id
        );
        NEW.edit_count = NEW.edit_count + 1;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- CREATE TRIGGERS
-- ============================================================================

CREATE TRIGGER trigger_update_chat_room_on_message
AFTER INSERT ON chat_messages
FOR EACH ROW
EXECUTE FUNCTION update_chat_room_on_message();

CREATE TRIGGER trigger_update_participant_unread
AFTER INSERT ON chat_messages
FOR EACH ROW
WHEN (NEW.content IS NOT NULL)
EXECUTE FUNCTION update_participant_unread();

CREATE TRIGGER trigger_mark_message_read
AFTER UPDATE ON chat_messages
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION mark_message_as_read();

CREATE TRIGGER trigger_log_message_edit
BEFORE UPDATE ON chat_messages
FOR EACH ROW
WHEN (OLD.content IS DISTINCT FROM NEW.content)
EXECUTE FUNCTION log_message_edit();

-- ============================================================================
-- CREATE STORED PROCEDURES
-- ============================================================================

-- Procedure: Create one-to-one chat room
CREATE OR REPLACE FUNCTION create_one_to_one_chat(
    p_user1_id INTEGER,
    p_user2_id INTEGER
)
RETURNS INTEGER AS $$
DECLARE
    v_room_id INTEGER;
    v_user1_name VARCHAR;
    v_user2_name VARCHAR;
BEGIN
    -- Check if room already exists
    SELECT id INTO v_room_id
    FROM chat_rooms
    WHERE type = 'one_to_one'
    AND id IN (
        SELECT chat_room_id FROM chat_participants WHERE user_id = p_user1_id
    )
    AND id IN (
        SELECT chat_room_id FROM chat_participants WHERE user_id = p_user2_id
    )
    LIMIT 1;
    
    IF v_room_id IS NOT NULL THEN
        RETURN v_room_id;
    END IF;
    
    -- Create new room
    SELECT full_name INTO v_user1_name FROM users WHERE id = p_user1_id;
    SELECT full_name INTO v_user2_name FROM users WHERE id = p_user2_id;
    
    INSERT INTO chat_rooms (name, type, created_by_id, participant_count)
    VALUES (
        v_user1_name || ' & ' || v_user2_name,
        'one_to_one',
        p_user1_id,
        2
    )
    RETURNING id INTO v_room_id;
    
    -- Add participants
    INSERT INTO chat_participants (chat_room_id, user_id, is_admin)
    VALUES
        (v_room_id, p_user1_id, TRUE),
        (v_room_id, p_user2_id, FALSE);
    
    RETURN v_room_id;
END;
$$ LANGUAGE plpgsql;

-- Procedure: Archive old messages
CREATE OR REPLACE FUNCTION archive_old_messages(
    p_days_old INTEGER DEFAULT 90
)
RETURNS INTEGER AS $$
DECLARE
    v_count INTEGER;
BEGIN
    -- Soft delete messages older than specified days
    WITH deleted_msgs AS (
        UPDATE chat_messages
        SET deleted_at = CURRENT_TIMESTAMP
        WHERE created_at < CURRENT_TIMESTAMP - (p_days_old || ' days')::INTERVAL
        AND deleted_at IS NULL
        RETURNING id
    )
    SELECT COUNT(*) INTO v_count FROM deleted_msgs;
    
    RETURN v_count;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- CREATE RBAC PERMISSIONS FOR PHASE 17
-- ============================================================================

-- Insert chat-related permissions if not exists
INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:view_rooms', 'chat', 'View chat rooms', 'chat_rooms', 'read', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:view_rooms');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:create_room', 'chat', 'Create new chat rooms', 'chat_rooms', 'create', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:create_room');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:send_message', 'chat', 'Send messages in chat', 'chat_messages', 'create', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:send_message');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:edit_message', 'chat', 'Edit sent messages', 'chat_messages', 'update', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:edit_message');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:delete_message', 'chat', 'Delete messages', 'chat_messages', 'delete', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:delete_message');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:upload_attachment', 'chat', 'Upload file attachments to chat', 'chat_attachments', 'create', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:upload_attachment');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:ai_response', 'chat', 'Use AI responses in chat', 'chat_messages', 'create', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:ai_response');

INSERT INTO permissions (name, category, description, resource, action, is_active, created_at)
SELECT 'chat:manage_participants', 'chat', 'Add/remove chat participants', 'chat_participants', 'update', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'chat:manage_participants');

-- ============================================================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================================================

-- This section can be commented out if not needed for development

-- Note: Ensure user IDs exist before inserting sample data
-- Example structure shown below (commented by default)
/*
-- Create a test chat room
INSERT INTO chat_rooms (name, type, created_by_id, participant_count)
VALUES ('Test Chat Room', 'one_to_one', 1, 2)
ON CONFLICT DO NOTHING;

-- Add test participants
INSERT INTO chat_participants (chat_room_id, user_id, is_admin)
VALUES 
    (1, 1, TRUE),
    (1, 2, FALSE)
ON CONFLICT DO NOTHING;

-- Add test message
INSERT INTO chat_messages (chat_room_id, sender_id, content, message_type)
VALUES (1, 1, 'مرحبا بك في نظام المحادثات', 'text')
ON CONFLICT DO NOTHING;
*/

-- ============================================================================
-- GRANT PERMISSIONS (Adjust role names as needed)
-- ============================================================================

-- Grant appropriate permissions to roles
GRANT SELECT ON chat_rooms TO postgres;
GRANT SELECT, INSERT, UPDATE ON chat_messages TO postgres;
GRANT SELECT, INSERT, UPDATE ON chat_participants TO postgres;
GRANT SELECT, INSERT ON message_read_receipts TO postgres;
GRANT SELECT, INSERT ON chat_attachments TO postgres;

-- ============================================================================
-- END OF PHASE 17 CHAT MODULE SCHEMA
-- ============================================================================

-- Status: Ready for production
-- Last Updated: 2025-01-14
-- Version: 1.0