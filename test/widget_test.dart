import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dressing_manager/app.dart';
import 'package:dressing_manager/core/auth/auth_service.dart';

void main() {
  testWidgets('App boots to session gate', (WidgetTester tester) async {
    AuthService.resetForTest();
    await tester.pumpWidget(const DressingManagerApp());
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
