import 'package:flutter/material.dart';

import 'core/auth/auth_service.dart';
import 'core/auth/home_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local_store.dart';
import 'features/welcome/welcome_screen.dart';

class DressingManagerApp extends StatelessWidget {
  const DressingManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cocinova',
      theme: AppTheme.lightTheme,
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final Future<String?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _bootstrap();
  }

  Future<String?> _bootstrap() async {
    final email = await AuthService.currentUser();
    await LocalStore.ensureSeedData();
    return email;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data != null) {
          return homeFor(snapshot.data);
        }
        return const WelcomeScreen();
      },
    );
  }
}
