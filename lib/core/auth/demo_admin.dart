/// DEMO ONLY — local admin account used to present the team dashboard.
///
/// There is no backend yet, so this is NOT real security. When the server is
/// integrated, roles must be enforced server-side (e.g. custom claims / RLS)
/// and this file must be deleted.
class DemoAdmin {
  DemoAdmin._();

  static const email = 'admin@intercocina.demo';
  static const password = 'Admin#2026demo';
}
