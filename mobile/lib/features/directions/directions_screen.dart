import 'package:flutter/material.dart';

import '../map/learning_widgets.dart';
import '../map/map_repository.dart';
import '../topics/topics_repository.dart';
import 'directions_repository.dart';
import 'level_screen.dart';

class DirectionsScreen extends StatefulWidget {
  const DirectionsScreen({
    super.key,
    this.onTopicSelected,
    this.onDiagnosticRequested,
    this.mapNavigationBar,
  });

  final ValueChanged<LearningTopic>? onTopicSelected;
  final VoidCallback? onDiagnosticRequested;
  final Widget? mapNavigationBar;

  @override
  State<DirectionsScreen> createState() => _DirectionsScreenState();
}

class _DirectionsScreenState extends State<DirectionsScreen> {
  LearningDirection _selected = LearningDirection.blender;

  @override
  Widget build(BuildContext context) {
    return LearningScaffold(
      title: 'Выбор направления',
      subtitle: 'Шаг 1 из 2',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        children: [
          const Text(
            'Что изучаем?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 36),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final oneColumn =
                  constraints.maxWidth < 310 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              final cards = [
                for (final direction in LearningDirection.values)
                  _DirectionCard(
                    direction: direction,
                    selected: _selected == direction,
                    onTap: () => setState(() => _selected = direction),
                  ),
              ];
              if (oneColumn) {
                return Wrap(
                  runSpacing: gap,
                  children: [
                    for (final card in cards)
                      SizedBox(width: constraints.maxWidth, child: card),
                  ],
                );
              }
              return Table(
                columnWidths: const {
                  0: FlexColumnWidth(),
                  1: FixedColumnWidth(gap),
                  2: FlexColumnWidth(),
                },
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                children: [
                  for (var index = 0; index < cards.length; index += 2)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: gap),
                          child: cards[index],
                        ),
                        const SizedBox.shrink(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: gap),
                          child: index + 1 < cards.length
                              ? cards[index + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
      footerBottomPadding: 72,
      footer: LearningButton(
        label: 'Далее',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => LearningLevelScreen(
              direction: _selected,
              onTopicSelected: widget.onTopicSelected,
              onDiagnosticRequested: widget.onDiagnosticRequested,
              mapNavigationBar: widget.mapNavigationBar,
            ),
          ),
        ),
      ),
    );
  }
}

class _DirectionCard extends StatelessWidget {
  const _DirectionCard({
    required this.direction,
    required this.selected,
    required this.onTap,
  });

  final LearningDirection direction;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final map = learningMapFor(direction, LearningLevel.basic);
    final description = '${direction.description} · ${map.topicCount} ур.';
    final icon = switch (direction) {
      LearningDirection.blender => Icons.view_in_ar_outlined,
      LearningDirection.unity => Icons.sports_esports_outlined,
      LearningDirection.programming => Icons.keyboard_outlined,
      LearningDirection.technicalEnglish => Icons.translate_rounded,
    };
    final iconColor = switch (direction) {
      LearningDirection.blender =>
        colors.dark ? const Color(0xFFABD7F5) : const Color(0xFF3E789A),
      LearningDirection.unity => colors.dark ? colors.accent : colors.text,
      LearningDirection.programming => colors.secondary,
      LearningDirection.technicalEnglish =>
        colors.dark ? const Color(0xFFE0DC74) : const Color(0xFF35688C),
    };

    return Semantics(
      selected: selected,
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (selected && colors.dark)
              BoxShadow(
                color: colors.button.withAlpha(75),
                blurRadius: 8,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected
                  ? colors.accent
                  : colors.dark
                  ? colors.border
                  : colors.surface,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: iconColor.withAlpha(colors.dark ? 42 : 22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: Icon(icon, size: 16, color: iconColor),
                            ),
                          ),
                          LearningBadge('${map.progressPercent}%'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        direction.title,
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(
                          color: colors.secondary,
                          fontSize: 10,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                  LearningProgress(
                    percent: map.progressPercent,
                    label: 'Прогресс базового уровня',
                    height: 5,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
