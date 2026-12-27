import 'package:flutter/material.dart';

import '../client/dashboard/client_dashboard.dart';

/// Kept for compatibility — opens the client dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ClientDashboard();
  }
}
