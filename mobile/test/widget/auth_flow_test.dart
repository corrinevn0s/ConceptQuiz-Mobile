import 'package:concept_quiz/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Профиль открывает вход с проверкой почты и пароля', (
    tester,
  ) async {
    await tester.pumpWidget(const ConceptQuizApp());
    await _tap(tester, 'Профиль');
    expect(find.text('Вход'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'user@wrong!.com');
    await tester.enterText(fields.at(1), '1234567');
    await _tap(tester, 'Войти');
    expect(find.text('Введите корректный адрес почты'), findsOneWidget);
    expect(
      find.text('Пароль должен содержать от 8 до 128 символов'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'user@example.com');
    await tester.enterText(fields.at(1), '12345678');
    await _tap(tester, 'Войти');
    expect(find.textContaining('Данные проверены'), findsOneWidget);

    await tester.tap(find.byTooltip('Показать пароль'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Скрыть пароль'), findsOneWidget);

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Главная'), findsOneWidget);
  });

  testWidgets('Регистрация в тёмной теме прокручивается и сверяет пароли', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );

    await tester.pumpWidget(const ConceptQuizApp());
    await _tap(tester, 'Профиль');
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await _tap(tester, 'Создать аккаунт');
    expect(find.text('Регистрация'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(Theme.of(tester.element(fields.first)).brightness, Brightness.dark);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(fields, findsNWidgets(3));

    addTearDown(tester.view.resetViewInsets);
    await tester.enterText(fields.at(0), 'student@пример.рф');
    await tester.enterText(fields.at(1), '12345678');
    await tester.enterText(fields.at(2), '12345679');
    tester.view.viewInsets = FakeViewPadding(
      bottom: 220 * tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Зарегистрироваться');
    expect(find.text('Пароли не совпадают'), findsOneWidget);

    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), '12345678');
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await _tap(tester, 'Зарегистрироваться');
    expect(find.textContaining('Данные проверены'), findsOneWidget);
    await _tap(tester, 'Уже есть аккаунт? Войти');
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('student@пример.рф'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
