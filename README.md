# Vertex Technologies — Access Control Dashboard

A full-stack web-based Identity and Access Management (IAM) system built with Python, Flask, Jinja2, HTML/CSS/JavaScript, and MySQL. Developed as a coursework project for the ST5036CMD Web Technology module at Softwarica College of IT & E-Commerce.

---

## Features

### 4 CRUD Sections (16 features total)

| Section | Create | Read | Update | Delete |
|---|---|---|---|---|
| **User Management** | Register user | List + search users | Edit profile + role | Deactivate (soft delete) |
| **Roles & Permissions** | Create role | View roles matrix | Edit permissions | Delete role |
| **Access Requests** | Submit request | View request queue | Approve / Deny | Revoke access |
| **Audit Log** | Auto-log events | Search + filter logs | Flag suspicious entry | Purge old logs |

### Security Features
- **bcrypt password hashing** via Flask-Bcrypt
- **Role-Based Access Control (RBAC)** via custom `@role_required()` decorator
- **Flask-Login session management** with inactive user blocking
- **Environment variables** via `.env` — secrets never hardcoded
- **Parameterised SQL queries** — SQL injection prevention
- **Audit logging** on every significant action with IP address and timestamp
- **Soft delete** — users deactivated, never hard-deleted

### Additional Features
- Dashboard with metric cards and Chart.js visualisations (login activity, request status)
- Responsive design — sidebar collapses to a sticky top bar on mobile
- Custom confirmation modal replacing browser `confirm()` dialogs
- User profile page with password change functionality
- Department filter and multi-field search across Users and Audit Log
- Polished 403 / 404 / 500 error pages

---

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | Python 3.x + Flask 3.0 |
| Templating | Jinja2 |
| Frontend | HTML5, CSS3, JavaScript |
| Database | MySQL 8.0 |
| Auth | Flask-Login + Flask-Bcrypt |
| Testing | pytest |
| Icons | Tabler Icons |
| Charts | Chart.js |

---

## Project Structure

```
vertex_access_control/
├── run.py                        # Entry point
├── schema.sql                    # MySQL schema + seed data + indexes
├── requirements.txt
├── .env                          # Secrets (not committed)
├── .env.example                  # Template for .env
├── README.md
├── app/
│   ├── __init__.py               # App factory
│   ├── auth.py                   # Flask-Login + RBAC decorator
│   ├── database.py               # MySQL connection helper
│   ├── controllers/              # Business logic + validation
│   │   ├── authController.py
│   │   ├── userController.py
│   │   ├── roleController.py
│   │   ├── requestController.py
│   │   ├── auditController.py
│   │   └── dashboardController.py
│   ├── models/                   # SQL queries (data access layer)
│   │   ├── userModel.py
│   │   ├── roleModel.py
│   │   ├── requestModel.py
│   │   ├── auditModel.py
│   │   └── dashboardModel.py
│   ├── routes/                   # Flask Blueprints (URL definitions)
│   │   ├── authRoutes.py
│   │   ├── userRoutes.py
│   │   ├── roleRoutes.py
│   │   ├── requestRoutes.py
│   │   ├── auditRoutes.py
│   │   └── dashboardRoutes.py
│   ├── static/
│   │   ├── css/main.css
│   │   ├── css/responsive.css
│   │   ├── css/profile.css
│   │   ├── css/errors.css
│   │   └── js/main.js
│   └── templates/
│       ├── base.html
│       ├── dashboard.html
│       ├── partials/sidebar.html
│       ├── auth/login.html
│       ├── users/ (list, form, profile, change_password)
│       ├── roles/ (list, form)
│       ├── requests/ (list, form, review)
│       ├── audit/list.html
│       └── errors/ (403, 404, 500)
└── tests/
    ├── conftest.py
    ├── test_auth.py
    ├── test_users.py
    ├── test_roles.py
    ├── test_requests.py
    └── test_audit.py
```

---

## Setup Instructions

### Prerequisites
- Python 3.10+
- MySQL 8.0 (via XAMPP or standalone)
- Git

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/vertex_access_control.git
cd vertex_access_control
```

### 2. Create and activate virtual environment
```bash
# Windows
python -m venv venv
venv\Scripts\Activate.ps1

# Linux / macOS
python3 -m venv venv
source venv/bin/activate
```

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure environment variables
```bash
cp .env.example .env
```
Edit `.env` with your MySQL credentials:
```
SECRET_KEY=your-random-secret-key
MYSQL_HOST=localhost
MYSQL_USER=root
MYSQL_PASSWORD=your-password
MYSQL_DATABASE=vertex_access_control
```

### 5. Set up the database
Open phpMyAdmin (or MySQL CLI) and run the full schema:
```sql
source schema.sql;
```
This creates all 6 tables, adds all performance indexes, and seeds sample data.

### 6. Run the application
```bash
python run.py
```

Visit: **http://127.0.0.1:5000**

---

## Default Login Credentials

| Username | Password | Role |
|---|---|---|
| admin | Admin@123 | Admin |
| r.thapa | Admin@123 | Manager |
| s.gurung | Admin@123 | Analyst |
| b.karki | Admin@123 | ReadOnly |

(A fifth seeded user, `n.basnet`, is deactivated by default to demonstrate the soft-delete / inactive login block.)

---

## Role Permissions Matrix

| Permission | Admin | Manager | Analyst | ReadOnly |
|---|---|---|---|---|
| View users | ✅ | ✅ | ✅ | ✅ |
| Create/edit/deactivate users | ✅ | ❌ | ❌ | ❌ |
| Manage roles | ✅ | ❌ | ❌ | ❌ |
| Submit access requests | ✅ | ✅ | ✅ | ✅ |
| Review (approve/deny) requests | ✅ | ✅ | ❌ | ❌ |
| Revoke access | ✅ | ❌ | ❌ | ❌ |
| View audit log | ✅ | ✅ | ✅ | ❌ |
| Flag/unflag audit entries | ✅ | ❌ | ✅ | ❌ |
| Purge audit logs | ✅ | ❌ | ❌ | ❌ |

---

## Running Tests

```bash
python -m pytest tests/ -v
```

Test suite covers routes, RBAC enforcement, form validation, and controller edge cases across all 4 CRUD sections plus authentication.

---

## Database Schema

6 normalised tables in MySQL:

- `users` — core identity table (with soft-delete `is_active` flag)
- `roles` — role definitions
- `permissions` — granular resource:action permission definitions
- `role_permissions` — many-to-many junction table (composite PK)
- `access_requests` — request workflow with approval tracking
- `audit_logs` — immutable event log with flag support (`ON DELETE SET NULL`)

Indexes are applied on all frequently-filtered columns (username, role, status, timestamp, flagged) for query performance.

---

## Git Commit Convention

This project uses conventional commits:

- `feat:` — new feature
- `fix:` — bug fix
- `style:` — UI/CSS changes
- `refactor:` — code restructure
- `test:` — test additions
- `docs:` — documentation
- `chore:` — config/dependency changes
- `db:` — database schema changes

---

## Limitations

- No multi-factor authentication (MFA) implemented yet
- No email notifications for access request decisions
- Per-request MySQL connections (no connection pooling)
- No server-side pagination for large datasets
- Single-server Flask deployment (no Gunicorn/Nginx in this build)

---

## Vide Link
https://drive.google.com/file/d/1EFdlnxCF6QcFBNpxMXxBFV2dloSwfHrg/view?usp=sharing

## References

- Grinberg, M. (2018) *Flask Web Development*. 2nd edn. O'Reilly Media.
- OWASP Foundation (2021) *OWASP Top Ten 2021*. Available at: https://owasp.org/Top10/
- Pallets Projects (2024) *Flask Documentation*. Available at: https://flask.palletsprojects.com/
- Oracle Corporation (2024) *MySQL 8.0 Reference Manual*. Available at: https://dev.mysql.com/doc/
- NIST (2020) *SP 800-207: Zero Trust Architecture*. Available at: https://doi.org/10.6028/NIST.SP.800-207
- Sandhu, R. S. et al. (1996) 'Role-Based Access Control Models', *IEEE Computer*, 29(2), pp. 38–47.

---

*Vertex Technologies Access Control Dashboard — ST5036CMD Coursework*
