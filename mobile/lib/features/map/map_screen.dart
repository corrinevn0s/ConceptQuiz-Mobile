import 'package:flutter/material.dart';

import '../directions/directions_repository.dart';
import '../topics/topics_repository.dart';
import '../topics/topics_screen.dart';
import 'learning_widgets.dart';
import 'map_repository.dart';

class LearningMapScreen extends StatefulWidget {
  const LearningMapScreen({
    super.key,
    required this.direction,
    this.initialLevel = LearningLevel.basic,
    this.onTopicSelected,
    this.bottomNavigationBar,
  });

  final LearningDirection direction;
  final LearningLevel initialLevel;
  final ValueChanged<LearningTopic>? onTopicSelected;
  final Widget? bottomNavigationBar;

  @override
  State<LearningMapScreen> createState() => _LearningMapScreenState();
}

class _LearningMapScreenState extends State<LearningMapScreen> {
  late LearningLevel _level = widget.initialLevel;

  void _openModule(LearningModule module) {
    final level = _level;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TopicsScreen(
          module: module,
          level: level,
          onTopicSelected: widget.onTopicSelected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final map = learningMapFor(widget.direction, _level);
    final next = map.nextModule;
    final lessonNumber = next?.resumeLessonNumber;

    return LearningScaffold(
      title: widget.direction.title,
      subtitle: 'Карта обучения · ${_level.title.toLowerCase()}',
      headerTrailing: const LearningBadge('Ур. 7'),
      bottomNavigationBar: widget.bottomNavigationBar,
      footerBottomPadding: widget.bottomNavigationBar == null ? 20 : 16,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          LearningChoices(
            options: LearningLevel.values,
            selected: _level,
            labelFor: (level) => level.title,
            onChanged: (level) => setState(() => _level = level),
          ),
          const SizedBox(height: 6),
          _LevelProgress(level: _level, map: map),
          const SizedBox(height: 18),
          if (map.modules.isNotEmpty)
            Stack(
              children: [
                PositionedDirectional(
                  start: 28,
                  top: 28,
                  bottom: 40,
                  width: 1,
                  child: ColoredBox(color: colors.border),
                ),
                Column(
                  children: [
                    for (final module in map.modules)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ModuleRow(
                          module: module,
                          current: module == next,
                          locked: map.isLocked(module),
                          onTap: () => _openModule(module),
                        ),
                      ),
                  ],
                ),
              ],
            )
          else
            Text(
              'На этом уровне пока нет модулей.',
              style: TextStyle(color: colors.secondary),
            ),
        ],
      ),
      footer: next == null
          ? null
          : LearningButton(
              label: lessonNumber == null
                  ? 'Открыть темы'
                  : 'Продолжить: урок № $lessonNumber',
              onPressed: () => _openModule(next),
            ),
    );
  }
}

class _LevelProgress extends StatelessWidget {
  const _LevelProgress({required this.level, required this.map});

  final LearningLevel level;
  final LearningMap map;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final threshold = map.modules
        .where((module) => map.isLocked(module))
        .firstOrNull
        ?.requiredPercent;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: colors.dark ? Border.all(color: colors.border) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Уровень «${level.title}»',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                LearningBadge('${map.progressPercent}%'),
              ],
            ),
            const SizedBox(height: 8),
            LearningProgress(
              percent: map.progressPercent,
              label: 'Прогресс уровня ${level.title}',
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '${map.completedCount} из ${map.topicCount} уроков',
                    style: TextStyle(color: colors.secondary, fontSize: 12),
                  ),
                  if (threshold != null)
                    Text(
                      'до перехода $threshold%',
                      style: TextStyle(color: colors.secondary, fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.module,
    required this.current,
    required this.locked,
    required this.onTap,
  });

  final LearningModule module;
  final bool current;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final highlighted = module.completed || current;
    final icon = switch ((locked, module.completed, current)) {
      (true, _, _) => Icons.lock_outline,
      (_, true, _) => Icons.check_rounded,
      (_, _, true) => Icons.play_arrow_rounded,
      _ => Icons.circle_outlined,
    };
    final count = learningCount(
      module.topics.length,
      'урок',
      'урока',
      'уроков',
    );
    final status = switch ((locked, module.completed, module.inProgress)) {
      (true, _, _) => '$count · порог ${module.requiredPercent}%',
      (_, true, _) => '$count · завершено',
      (_, _, true) =>
        '${module.completedCount} из ${module.topics.length} уроков · текущий',
      _ => count,
    };

    return Semantics(
      enabled: !locked,
      button: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: locked ? null : onTap,
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: module.completed && colors.dark
                      ? colors.button
                      : colors.surface.withAlpha(225),
                  border: Border.all(
                    color: highlighted ? colors.accent : colors.border,
                    width: highlighted ? 2 : 1,
                  ),
                  boxShadow: [
                    if (current && colors.dark)
                      BoxShadow(
                        color: colors.button.withAlpha(75),
                        blurRadius: 3,
                        spreadRadius: 4,
                      ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: module.completed && colors.dark
                      ? colors.onButton
                      : highlighted
                      ? colors.accent
                      : colors.secondary,
                  size: locked ? 18 : 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Ink(
                  decoration: BoxDecoration(
                    color: colors.surface.withAlpha(locked ? 195 : 255),
                    borderRadius: BorderRadius.circular(14),
                    border: colors.dark
                        ? Border.all(color: colors.border)
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          style: TextStyle(
                            color: locked ? colors.secondary : colors.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          status,
                          style: TextStyle(
                            color: colors.secondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
