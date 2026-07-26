"""Tests for Section 4 — Audit Log (CRUD)."""
from unittest.mock import patch
from tests.conftest import FAKE_LOG


class TestAuditList:
    def test_list_renders_for_admin(self, client_as_admin):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[FAKE_LOG]):
            resp = client_as_admin.get('/audit/')
        assert resp.status_code == 200
        assert b'LOGIN_SUCCESS' in resp.data

    def test_list_renders_for_manager(self, client_as_manager):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[FAKE_LOG]):
            resp = client_as_manager.get('/audit/')
        assert resp.status_code == 200

    def test_list_blocked_for_readonly(self, client_as_readonly):
        resp = client_as_readonly.get('/audit/')
        assert resp.status_code == 403

    def test_list_search_filter(self, client_as_admin):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[]) as mock_ctrl:
            client_as_admin.get('/audit/?search=admin')
            mock_ctrl.assert_called_once_with(search='admin', flagged_only=False, date_from=None, date_to=None)

    def test_list_flagged_only_filter(self, client_as_admin):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[]) as mock_ctrl:
            client_as_admin.get('/audit/?flagged=1')
            mock_ctrl.assert_called_once_with(search=None, flagged_only=True, date_from=None, date_to=None)

    def test_list_date_range_filter(self, client_as_admin):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[]) as mock_ctrl:
            client_as_admin.get('/audit/?date_from=2026-01-01&date_to=2026-01-31')
            mock_ctrl.assert_called_once_with(search=None, flagged_only=False, date_from='2026-01-01', date_to='2026-01-31')

    def test_list_empty_state(self, client_as_admin):
        with patch('app.routes.auditRoutes.list_logs_ctrl', return_value=[]):
            resp = client_as_admin.get('/audit/')
        assert resp.status_code == 200
        assert b'No log entries found' in resp.data


class TestAuditFlag:
    def test_flag_success(self, client_as_admin):
        with patch('app.routes.auditRoutes.flag_log_ctrl', return_value=(True, 'Flagged.')):
            resp = client_as_admin.post('/audit/1/flag', data={'reason': 'Suspicious activity'})
        assert resp.status_code == 302

    def test_unflag_success(self, client_as_admin):
        with patch('app.routes.auditRoutes.unflag_log_ctrl', return_value=(True, 'Flag cleared.')):
            resp = client_as_admin.post('/audit/1/unflag')
        assert resp.status_code == 302

    def test_flag_blocked_for_manager(self, client_as_manager):
        resp = client_as_manager.post('/audit/1/flag', data={'reason': 'test'})
        assert resp.status_code == 403

    def test_flag_blocked_for_readonly(self, client_as_readonly):
        resp = client_as_readonly.post('/audit/1/flag', data={'reason': 'test'})
        assert resp.status_code == 403


class TestAuditPurge:
    def test_purge_success_by_admin(self, client_as_admin):
        with patch('app.routes.auditRoutes.purge_logs_ctrl', return_value=(True, 'Purged 12 entries.')):
            resp = client_as_admin.post('/audit/purge', data={'days': '90'})
        assert resp.status_code == 302

    def test_purge_blocked_for_manager(self, client_as_manager):
        resp = client_as_manager.post('/audit/purge', data={'days': '90'})
        assert resp.status_code == 403

    def test_purge_blocked_for_readonly(self, client_as_readonly):
        resp = client_as_readonly.post('/audit/purge', data={'days': '90'})
        assert resp.status_code == 403


class TestAuditControllerValidation:
    def test_flag_requires_reason(self, app):
        from app.controllers.auditController import flag_log_ctrl
        with app.app_context():
            with patch('app.controllers.auditController.get_log_by_id', return_value=FAKE_LOG):
                ok, msg = flag_log_ctrl(1, reason='', actor_id=1, ip_address='127.0.0.1')
        assert ok is False
        assert 'reason' in msg.lower()

    def test_purge_minimum_30_days(self, app):
        from app.controllers.auditController import purge_logs_ctrl
        with app.app_context():
            ok, msg = purge_logs_ctrl(days=10, actor_id=1, ip_address='127.0.0.1')
        assert ok is False
        assert '30' in msg

    def test_purge_invalid_days(self, app):
        from app.controllers.auditController import purge_logs_ctrl
        with app.app_context():
            ok, msg = purge_logs_ctrl(days='abc', actor_id=1, ip_address='127.0.0.1')
        assert ok is False
        assert 'Invalid' in msg
