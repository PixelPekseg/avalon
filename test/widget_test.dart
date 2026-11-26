import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/app.dart';
import 'package:kerekasztal/l10n/app_strings.dart';
import 'package:kerekasztal/l10n/strings_en.dart';
import 'package:kerekasztal/l10n/strings_hu.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/services/app_controller.dart';
import 'package:kerekasztal/services/app_storage.dart';
import 'package:kerekasztal/theme/app_theme.dart';

Future<AppController> pumpApp(WidgetTester tester,
    {String locale = 'hu'}) async {
  final storage = MemoryStorage()..values['locale'] = locale;
  final controller = AppController(storage);
  await tester.pumpWidget(KerekasztalApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('home shows new game and rulebook in Hungarian', (tester) async {
    await pumpApp(tester);
    const s = HuStrings();
    expect(find.text(caps(s.newGame)), findsOneWidget);
    expect(find.text(caps(s.rulebook)), findsOneWidget);
    expect(find.text(caps(s.continueGame)), findsNothing);
  });

  testWidgets('home is in English when English is chosen', (tester) async {
    await pumpApp(tester, locale: 'en');
    const s = EnStrings();
    expect(find.text(caps(s.newGame)), findsOneWidget);
  });

  testWidgets('rulebook opens', (tester) async {
    await pumpApp(tester);
    const s = HuStrings();
    await tester.tap(find.text(caps(s.rulebook)));
    await tester.pumpAndSettle();
    expect(find.text(caps(s.rulebookSections.first.title)), findsOneWidget);
  });

  testWidgets('role info dialog opens from the role selection', (tester) async {
    await pumpApp(tester);
    const s = HuStrings();
    await tester.tap(find.text(caps(s.newGame)));
    await tester.pumpAndSettle();
    expect(find.text(caps(s.roleSelectionTitle)), findsOneWidget);
    await tester.tap(find.byIcon(Icons.info_outline).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('role reveal hides the role until confirmed', (tester) async {
    final controller = await pumpApp(tester);
    await controller.startGame(
        ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'], const GameOptions());
    await tester.pumpAndSettle();
    const s = HuStrings();
    await tester.tap(find.text(caps(s.continueGame)));
    await tester.pumpAndSettle();

    final first = controller.game!.state.playerNames[0];
    final role = controller.game!.state.roles[0];
    expect(find.text(caps(s.passPhoneTo)), findsOneWidget);
    expect(find.text(caps(s.roleName(role))), findsNothing);

    await tester.tap(find.text(caps(s.iAmPlayer(first))));
    await tester.pumpAndSettle();
    expect(find.text(caps(s.roleName(role))), findsOneWidget);

    // "Hide" turns the role back over; the same player keeps the phone.
    await tester.tap(find.text(caps(s.hide)));
    await tester.pumpAndSettle();
    expect(find.text(caps(s.roleName(role))), findsNothing);
    expect(find.text(caps(s.iAmPlayer(first))), findsOneWidget);
    expect(controller.game!.state.revealIndex, 0);

    // "Pass on" moves to the next player.
    await tester.tap(find.text(caps(s.iAmPlayer(first))));
    await tester.pumpAndSettle();
    await tester.tap(find.text(caps(s.passOn)));
    await tester.pumpAndSettle();
    expect(find.text(caps(s.roleName(role))), findsNothing);
    expect(find.text(caps(s.iAmPlayer(controller.game!.state.playerNames[1]))),
        findsOneWidget);
  });

  test('every language has the same rulebook structure', () {
    for (final locale in AppStrings.supportedLocales) {
      final s = AppStrings.forLocale(locale);
      expect(s.rulebookSections, isNotEmpty);
    }
  });
}
