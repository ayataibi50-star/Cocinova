import 'package:dressing_manager/core/auth/auth_service.dart';
import 'package:dressing_manager/core/auth/demo_admin.dart';
import 'package:dressing_manager/core/auth/home_router.dart';
import 'package:dressing_manager/core/constants/project_status.dart';
import 'package:dressing_manager/data/local_store.dart';
import 'package:dressing_manager/features/admin/admin_dashboard_screen.dart';
import 'package:dressing_manager/features/client/dashboard/client_dashboard.dart';
import 'package:dressing_manager/models/app_notification.dart';
import 'package:dressing_manager/models/project.dart';
import 'package:dressing_manager/models/quotation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    AuthService.resetForTest();
    SharedPreferences.setMockInitialValues({});
  });

  test('client request is visible to admin, answer reaches only that client',
      () async {
    await LocalStore.ensureSeedData();

    expect(await AuthService.register(email: 'a@x.ma', password: 'secret12'),
        isNull);
    expect(await AuthService.register(email: 'b@x.ma', password: 'secret12'),
        isNull);

    await LocalStore.addProject(const Project(
      id: 'P-A1',
      name: 'Dressing A',
      type: 'Dressing',
      status: ProjectStatus.submitted,
      progress: 0.1,
      date: '1 janvier 2027',
      widthCm: 300,
      heightCm: 250,
      depthCm: 60,
      ownerEmail: 'a@x.ma',
    ));

    // Isolation between clients.
    final forA = await LocalStore.loadProjectsFor('a@x.ma');
    final forB = await LocalStore.loadProjectsFor('b@x.ma');
    expect(forA.any((p) => p.id == 'P-A1'), isTrue);
    expect(forB.any((p) => p.id == 'P-A1'), isFalse);

    // Admin sees everything.
    final all = await LocalStore.loadProjects();
    expect(all.any((p) => p.id == 'P-A1'), isTrue);

    // Admin answers.
    final p = all.firstWhere((p) => p.id == 'P-A1');
    await LocalStore.updateProject(p.copyWith(
      status: ProjectStatus.quoted,
      progress: ProjectStatus.progressFor(ProjectStatus.quoted),
      adminReply: 'Devis envoyé, merci.',
    ));
    await LocalStore.upsertQuotation(const Quotation(
      id: 'Q-P-A1',
      projectId: 'P-A1',
      projectName: 'Dressing A',
      status: 'Prête',
      date: '2 janvier 2027',
      amountLabel: '10 000 MAD',
      ownerEmail: 'a@x.ma',
    ));
    await LocalStore.addNotification(const AppNotification(
      id: 'n-test',
      title: 'Réponse',
      body: 'Votre devis est prêt.',
      date: 'À l\'instant',
      type: 'quotation',
      ownerEmail: 'a@x.ma',
    ));

    final updated =
        (await LocalStore.loadProjectsFor('a@x.ma')).firstWhere((p) => p.id == 'P-A1');
    expect(updated.status, ProjectStatus.quoted);
    expect(updated.adminReply, 'Devis envoyé, merci.');

    expect((await LocalStore.loadQuotationsFor('a@x.ma')).any((q) => q.id == 'Q-P-A1'),
        isTrue);
    expect((await LocalStore.loadQuotationsFor('b@x.ma')).any((q) => q.id == 'Q-P-A1'),
        isFalse);
    expect(
        (await LocalStore.loadNotificationsFor('a@x.ma')).any((n) => n.id == 'n-test'),
        isTrue);
    expect(
        (await LocalStore.loadNotificationsFor('b@x.ma')).any((n) => n.id == 'n-test'),
        isFalse);
  });

  test('demo admin logs in and is routed as admin; clients are not', () async {
    expect(await AuthService.login(email: DemoAdmin.email, password: DemoAdmin.password),
        isNull);
    expect(AuthService.isAdmin(DemoAdmin.email), isTrue);
    expect(AuthService.isAdmin('a@x.ma'), isFalse);
    expect(homeFor(DemoAdmin.email), isA<AdminDashboardScreen>());
    expect(homeFor('a@x.ma'), isA<ClientDashboard>());
  });

  testWidgets('admin dashboard lists a submitted client request', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await LocalStore.ensureSeedData();
    await LocalStore.addProject(const Project(
      id: 'P-ZZ9',
      name: 'Placard Zoulikha',
      type: 'Placard',
      status: ProjectStatus.submitted,
      progress: 0.1,
      date: '1 janvier 2027',
      ownerEmail: 'zoulikha@x.ma',
    ));

    await tester.pumpWidget(const MaterialApp(home: AdminDashboardScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Placard Zoulikha'), findsWidgets);
    expect(find.text('Espace équipe'), findsOneWidget);
  });
}
