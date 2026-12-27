import 'dart:convert';

import 'package:dressing_manager/core/auth/auth_service.dart';
import 'package:dressing_manager/features/customization/customization_wizard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    AuthService.resetForTest();
    SharedPreferences.setMockInitialValues({
      'session_email': 'client@test.ma',
      'client_profiles': jsonEncode({
        'client@test.ma': {'name': 'Client Test', 'phone': '0600000000'},
      }),
    });
  });

  testWidgets('fiche starts at project type and uses the account profile',
      (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: CustomizationWizardScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Nom'), findsNothing);
    expect(find.text('Téléphone'), findsNothing);
    expect(find.text('Placard'), findsOneWidget);
    expect(find.text('Dressing'), findsOneWidget);

    await tester.tap(find.text('Dressing'));
    await tester.pumpAndSettle();
    await _next(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Hauteur (H) cm'), '240');
    await tester.enterText(find.widgetWithText(TextField, 'Largeur (L) cm'), '200');
    await tester.enterText(find.widgetWithText(TextField, 'Profondeur (P) cm'), '60');
    await _next(tester);

    await tester.tap(find.text('Pose libre'));
    await tester.pumpAndSettle();
    await _next(tester);

    expect(find.text('Dressing sans porte'), findsOneWidget);
    expect(find.text('Dressing porte vitrine'), findsOneWidget);
    expect(find.text('Placard portes coulissantes'), findsNothing);
  });

  testWidgets('account without saved phone still opens the project type step',
      (tester) async {
    AuthService.resetForTest();
    SharedPreferences.setMockInitialValues({
      'session_email': 'ancien@test.ma',
    });
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: CustomizationWizardScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Vos coordonnées'), findsNothing);
    expect(find.text('Placard'), findsOneWidget);
    expect(find.text('Dressing'), findsOneWidget);
  });

  testWidgets('placard door step lists the three placard models', (tester) async {
    tester.view.physicalSize = const Size(420, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: CustomizationWizardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Placard'));
    await tester.pumpAndSettle();
    await _next(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Hauteur (H) cm'), '220');
    await tester.enterText(find.widgetWithText(TextField, 'Largeur (L) cm'), '180');
    await tester.enterText(find.widgetWithText(TextField, 'Profondeur (P) cm'), '55');
    await _next(tester);

    await tester.tap(find.text('Encastré'));
    await tester.pumpAndSettle();
    await _next(tester);

    expect(find.text('Placard portes coulissantes'), findsOneWidget);
    expect(find.text('Placard abattable'), findsOneWidget);
    expect(find.text('Placard porte vitrine'), findsOneWidget);
    expect(find.text('Dressing sans porte'), findsNothing);

    await tester.tap(find.text('Placard portes coulissantes'));
    await tester.pumpAndSettle();
    final porteList = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Nombre de portes'),
      280,
      scrollable: porteList,
    );
    expect(find.text('Nombre de portes'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Indiquez le nombre de portes.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, '2'),
      200,
      scrollable: porteList,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, '2'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Rechercher une couleur'), findsOneWidget);
    expect(find.text('Rubens'), findsWidgets);
    expect(find.text('Yellow ground'), findsWidgets);
  });

  testWidgets('dressing sans porte does not ask for a door count', (tester) async {
    tester.view.physicalSize = const Size(420, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: CustomizationWizardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dressing'));
    await tester.pumpAndSettle();
    await _next(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Hauteur (H) cm'), '240');
    await tester.enterText(find.widgetWithText(TextField, 'Largeur (L) cm'), '200');
    await tester.enterText(find.widgetWithText(TextField, 'Profondeur (P) cm'), '60');
    await _next(tester);
    await tester.tap(find.text('Pose libre'));
    await tester.pumpAndSettle();
    await _next(tester);

    await tester.tap(find.text('Dressing sans porte'));
    await tester.pumpAndSettle();
    expect(find.text('Nombre de portes'), findsNothing);
    expect(find.text('Sans porte'), findsWidgets);
  });
}
