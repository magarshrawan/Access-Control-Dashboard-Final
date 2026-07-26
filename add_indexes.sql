-- =========================================================
-- Reference: Performance Indexes
-- NOTE: These indexes are already included in schema.sql.
-- This file is kept for documentation / migration history purposes.
-- =========================================================

-- Users table indexes
-- CREATE INDEX idx_users_username    ON users(username);
-- CREATE INDEX idx_users_email       ON users(email);
-- CREATE INDEX idx_users_role        ON users(role);
-- CREATE INDEX idx_users_is_active   ON users(is_active);
-- CREATE INDEX idx_users_department  ON users(department);

-- Roles table indexes
-- CREATE INDEX idx_roles_name        ON roles(name);

-- Access requests indexes
-- CREATE INDEX idx_requests_status     ON access_requests(status);
-- CREATE INDEX idx_requests_requester  ON access_requests(requester_id);
-- CREATE INDEX idx_requests_created    ON access_requests(created_at);

-- Audit logs indexes
-- CREATE INDEX idx_audit_timestamp   ON audit_logs(timestamp);
-- CREATE INDEX idx_audit_user        ON audit_logs(user_id);
-- CREATE INDEX idx_audit_action      ON audit_logs(action);
-- CREATE INDEX idx_audit_flagged     ON audit_logs(flagged);

-- Role permissions indexes
-- CREATE INDEX idx_rp_role           ON role_permissions(role_id);
-- CREATE INDEX idx_rp_permission     ON role_permissions(permission_id);
