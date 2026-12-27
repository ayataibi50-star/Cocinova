import 'package:flutter/widgets.dart';

import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/client/dashboard/client_dashboard.dart';
import 'auth_service.dart';

/// Landing screen after login depending on the account role.
Widget homeFor(String? email) {
  return AuthService.isAdmin(email)
      ? const AdminDashboardScreen()
      : const ClientDashboard();
}
