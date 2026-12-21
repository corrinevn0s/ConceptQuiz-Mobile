import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'features/directions/directions_screen.dart';
import 'features/map/learning_widgets.dart';

void main() {
  final theme = switch (Uri.base.queryParameters['theme']) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
  runApp(LearningDemoApp(themeMode: theme));
}

class LearningDemoApp extends StatelessWidget {
  const LearningDemoApp({super.key, this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Concept Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeMode,
      initialRoute: '/directions',
      routes: {
        '/': (context) => const _DemoStart(),
        '/directions': (context) =>
            const DirectionsScreen(mapNavigationBar: _DemoMapNavigation()),
      },
      builder: (context, navigator) => _DemoFrame(child: navigator!),
    );
  }
}

class _DemoFrame extends StatelessWidget {
  const _DemoFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final mediaQuery = MediaQuery.of(context);
    return ColoredBox(
      color: colors.dark ? const Color(0xFF252625) : const Color(0xFFE9E9E3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(
            math.min(390.0, constraints.maxWidth),
            math.min(844.0, constraints.maxHeight),
          );
          final radius = constraints.maxWidth > size.width
              ? BorderRadius.circular(26)
              : BorderRadius.zero;
          return Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  if (radius != BorderRadius.zero)
                    const BoxShadow(color: Color(0x30000000), blurRadius: 22),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: SizedBox.fromSize(
                  size: size,
                  child: MediaQuery(
                    data: mediaQuery.copyWith(
                      size: size,
                      padding: mediaQuery.padding.copyWith(
                        top: math.max(24.0, mediaQuery.padding.top),
                      ),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DemoStart extends StatelessWidget {
  const _DemoStart();

  @override
  Widget build(BuildContext context) {
    return LearningScaffold(
      title: 'Concept Quiz',
      body: const SizedBox.shrink(),
      footerBottomPadding: 72,
      footer: LearningButton(
        label: 'Начать обучение',
        onPressed: () => Navigator.pushNamed(context, '/directions'),
      ),
    );
  }
}

class _DemoMapNavigation extends StatelessWidget {
  const _DemoMapNavigation();

  static const destinations = [
    (Icons.home_outlined, 'Главная'),
    (Icons.map_outlined, 'Карта'),
    (Icons.repeat_rounded, 'Повтор'),
    (Icons.menu_book_outlined, 'Словарь'),
    (Icons.person_outline, 'Профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: colors.dark ? Border.all(color: colors.border) : null,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(4, 10, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (icon, label) in destinations)
              Expanded(
                child: Semantics(
                  selected: label == 'Карта',
                  enabled: label == 'Карта',
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: label == 'Карта' ? colors.accentSurface : null,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          icon,
                          size: 21,
                          color: label == 'Карта'
                              ? colors.accent
                              : colors.secondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: label == 'Карта'
                              ? colors.accent
                              : colors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
