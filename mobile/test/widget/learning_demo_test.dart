import 'package:concept_quiz/learning_demo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('back opens the demo start and the chosen level opens its map', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LearningDemoApp(themeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    expect(find.text('Шаг 1 из 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Начать обучение'), findsOneWidget);
    await tester.tap(find.text('Начать обучение'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unity'));
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();

    expect(find.text('Какой у тебя уровень?'), findsOneWidget);
    expect(find.text('Шаг 2 из 2'), findsOneWidget);
    await tester.tap(find.text('Продвинутый'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать с продвинутого'));
    await tester.pumpAndSettle();

    expect(find.text('Карта обучения · продвинутый'), findsOneWidget);
    expect(find.text('Физика и взаимодействия'), findsOneWidget);
    await tester.tap(find.text('Открыть темы'));
    await tester.pumpAndSettle();
    expect(find.text('Rigidbody'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both steps keep the primary button inside the same frame', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final size in [const Size(1440, 1100), const Size(320, 620)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        LearningDemoApp(key: ValueKey(size), themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();
      final background = tester.getRect(find.byType(Image));
      final next = tester.getRect(find.widgetWithText(FilledButton, 'Далее'));
      expect(background.width, lessThanOrEqualTo(390));
      expect(background.height, lessThanOrEqualTo(844));
      expect(background.contains(next.bottomRight), isTrue);
      expect(background.bottom - next.bottom, 72);
      expect(next.height, 52);

      await tester.tap(find.text('Далее'));
      await tester.pumpAndSettle();
      final levelBackground = tester.getRect(find.byType(Image));
      final start = tester.getRect(
        find.widgetWithText(FilledButton, 'Начать с базового'),
      );
      final diagnostic = tester.getRect(
        find.widgetWithText(FilledButton, 'Диагностический тест · 10 вопросов'),
      );
      expect(levelBackground, background);
      expect(levelBackground.contains(start.bottomRight), isTrue);
      expect(levelBackground.contains(diagnostic.bottomRight), isTrue);
      expect(levelBackground.bottom - diagnostic.bottom, 12);
      expect(diagnostic.top - start.bottom, 8);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('wrapped direction labels leave room for their progress bars', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(350, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LearningDemoApp(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    final bars = find.byType(LinearProgressIndicator);
    expect(bars, findsNWidgets(4));
    for (var index = 0; index < 4; index++) {
      final bar = bars.at(index);
      final card = find.ancestor(of: bar, matching: find.byType(InkWell));
      expect(tester.getRect(bar).bottom, lessThan(tester.getRect(card).bottom));
    }
    expect(tester.takeException(), isNull);
  });
}
