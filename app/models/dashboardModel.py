from app.database import get_db


def get_dashboard_metrics():
    db = get_db()
    cursor = db.cursor(dictionary=True)

    cursor.execute("SELECT COUNT(*) AS total FROM users")
    total_users = cursor.fetchone()['total']

    cursor.execute("SELECT COUNT(*) AS total FROM users WHERE is_active = TRUE")
    active_users = cursor.fetchone()['total']

    cursor.execute("SELECT COUNT(*) AS total FROM access_requests WHERE status = 'pending'")
    pending_requests = cursor.fetchone()['total']

    cursor.execute("SELECT COUNT(*) AS total FROM audit_logs WHERE flagged = TRUE")
    flagged_logs = cursor.fetchone()['total']

    cursor.execute("SELECT COUNT(*) AS total FROM roles")
    total_roles = cursor.fetchone()['total']

    cursor.execute("""
        SELECT al.action, al.timestamp, al.ip_address, u.username
        FROM audit_logs al
        LEFT JOIN users u ON u.id = al.user_id
        ORDER BY al.timestamp DESC
        LIMIT 7
    """)
    recent_activity = cursor.fetchall()

    cursor.execute("""
        SELECT DATE(timestamp) AS day, COUNT(*) AS count
        FROM audit_logs
        WHERE action IN ('LOGIN_SUCCESS', 'LOGIN_FAILED')
          AND timestamp >= DATE_SUB(NOW(), INTERVAL 7 DAY)
        GROUP BY DATE(timestamp)
        ORDER BY day ASC
    """)
    login_chart = cursor.fetchall()

    cursor.execute("""
        SELECT status, COUNT(*) AS count
        FROM access_requests
        GROUP BY status
    """)
    request_chart = cursor.fetchall()

    cursor.close()
    db.close()

    return {
        'total_users':      total_users,
        'active_users':     active_users,
        'pending_requests': pending_requests,
        'flagged_logs':     flagged_logs,
        'total_roles':      total_roles,
        'recent_activity':  recent_activity,
        'login_chart':      login_chart,
        'request_chart':    request_chart,
    }
