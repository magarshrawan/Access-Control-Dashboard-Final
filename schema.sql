-- =========================================================
-- Vertex Technologies — Access Control Dashboard
-- Full database schema (4 sections, 16 features)
-- Run: mysql -u root -p < schema.sql
-- =========================================================

CREATE DATABASE IF NOT EXISTS vertex_access_control;
USE vertex_access_control;

-- ---------------------------------------------------------
-- SECTION 1: Users
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(80)  UNIQUE NOT NULL,
    email         VARCHAR(120) UNIQUE NOT NULL,
    password_hash VARCHAR(256) NOT NULL,
    department    VARCHAR(80),
    role          VARCHAR(50) DEFAULT 'ReadOnly',
    is_active     BOOLEAN DEFAULT TRUE,
    last_login    DATETIME DEFAULT NULL,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- SECTION 2: Roles & Permissions
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS permissions (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(80) UNIQUE NOT NULL,
    resource VARCHAR(50) NOT NULL,
    action   VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS role_permissions (
    role_id       INT NOT NULL,
    permission_id INT NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------
-- SECTION 3: Access Requests
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS access_requests (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    requester_id   INT NOT NULL,
    resource       VARCHAR(150) NOT NULL,
    justification  TEXT NOT NULL,
    status         ENUM('pending','approved','denied') DEFAULT 'pending',
    reviewer_id    INT,
    reviewer_notes TEXT,
    expires_at     DATETIME,
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (requester_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (reviewer_id)  REFERENCES users(id) ON DELETE SET NULL
);

-- ---------------------------------------------------------
-- SECTION 4: Audit Log
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_logs (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT,
    action        VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id   INT,
    ip_address    VARCHAR(45),
    flagged       BOOLEAN DEFAULT FALSE,
    flag_reason   TEXT,
    timestamp     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- ---------------------------------------------------------
-- PERFORMANCE INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_users_username    ON users(username);
CREATE INDEX idx_users_email       ON users(email);
CREATE INDEX idx_users_role        ON users(role);
CREATE INDEX idx_users_is_active   ON users(is_active);
CREATE INDEX idx_users_department  ON users(department);

CREATE INDEX idx_roles_name        ON roles(name);

CREATE INDEX idx_requests_status     ON access_requests(status);
CREATE INDEX idx_requests_requester  ON access_requests(requester_id);
CREATE INDEX idx_requests_created    ON access_requests(created_at);

CREATE INDEX idx_audit_timestamp   ON audit_logs(timestamp);
CREATE INDEX idx_audit_user        ON audit_logs(user_id);
CREATE INDEX idx_audit_action      ON audit_logs(action);
CREATE INDEX idx_audit_flagged     ON audit_logs(flagged);

CREATE INDEX idx_rp_role           ON role_permissions(role_id);
CREATE INDEX idx_rp_permission     ON role_permissions(permission_id);

-- =========================================================
-- SEED DATA — Vertex Technologies
-- =========================================================

-- Default roles
INSERT IGNORE INTO roles (name, description) VALUES
    ('Admin',    'Full system access across all modules'),
    ('Manager',  'Can review and approve/deny access requests'),
    ('Analyst',  'Can view and flag audit log entries'),
    ('ReadOnly', 'View-only access to the dashboard');

-- Default permissions
INSERT IGNORE INTO permissions (name, resource, action) VALUES
    ('users:read',      'users',    'read'),
    ('users:write',     'users',    'write'),
    ('users:delete',    'users',    'delete'),
    ('roles:read',      'roles',    'read'),
    ('roles:write',     'roles',    'write'),
    ('roles:delete',    'roles',    'delete'),
    ('requests:read',   'requests', 'read'),
    ('requests:review', 'requests', 'write'),
    ('requests:revoke', 'requests', 'delete'),
    ('audit:read',      'audit',    'read'),
    ('audit:flag',      'audit',    'write'),
    ('audit:purge',     'audit',    'delete');

-- Admin gets everything
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'Admin'), id FROM permissions;

-- Manager gets request review + read access elsewhere
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'Manager'), id FROM permissions
WHERE name IN ('users:read', 'roles:read', 'requests:read', 'requests:review', 'audit:read');

-- Analyst gets audit + read access
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'Analyst'), id FROM permissions
WHERE name IN ('users:read', 'roles:read', 'requests:read', 'audit:read', 'audit:flag');

-- ReadOnly gets read-only across the board
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'ReadOnly'), id FROM permissions
WHERE action = 'read';

-- Seed users — password for ALL sample users below is: Admin@123
INSERT IGNORE INTO users (username, email, password_hash, department, role, is_active) VALUES
    ('admin',    'admin@vertextech.com',    '$2b$12$Iyp/noOVyStiwZq67Xp9tOd.qsSyv4lj40.AP6512fghHf87IjqEK', 'IT Security', 'Admin',    TRUE),
    ('r.thapa',  'r.thapa@vertextech.com',  '$2b$12$Iyp/noOVyStiwZq67Xp9tOd.qsSyv4lj40.AP6512fghHf87IjqEK', 'Engineering', 'Manager',  TRUE),
    ('s.gurung', 's.gurung@vertextech.com', '$2b$12$Iyp/noOVyStiwZq67Xp9tOd.qsSyv4lj40.AP6512fghHf87IjqEK', 'DevOps',      'Analyst',  TRUE),
    ('b.karki',  'b.karki@vertextech.com',  '$2b$12$Iyp/noOVyStiwZq67Xp9tOd.qsSyv4lj40.AP6512fghHf87IjqEK', 'QA',          'ReadOnly', TRUE),
    ('n.basnet', 'n.basnet@vertextech.com', '$2b$12$Iyp/noOVyStiwZq67Xp9tOd.qsSyv4lj40.AP6512fghHf87IjqEK', 'Product',     'ReadOnly', FALSE);
