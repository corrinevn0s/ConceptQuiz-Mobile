import 'package:flutter/material.dart';

import '../map/learning_widgets.dart';
import '../map/map_repository.dart';
import '../map/map_screen.dart';
import '../topics/topics_repository.dart';
import 'directions_repository.dart';

class LearningLevelScreen extends StatefulWidget {
  const LearningLevelScreen({
    super.key,
    required this.direction,
    this.onTopicSelected,
    this.onDiagnosticRequested,
    this.mapNavigationBar,
  });

  final LearningDirection direction;
  final ValueChanged<LearningTopic>? onTopicSelected;
  final VoidCallback? onDiagnosticRequested;
  final Widget? mapNavigationBar;

  @override
  State<LearningLevelScreen> createState() => _LearningLevelScreenState();
}

class _LearningLevelScreenState extends State<LearningLevelScreen> {
  LearningLevel _selected = LearningLevel.basic;

  String _description(LearningLevel level) {
    if (level == LearningLevel.specialized &&
        widget.direction == LearningDirection.blender) {
      return 'UV, шейдеры, оптимизация VR';
    }
    return level.description;
  }

  void _showLevelDescriptions() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Чем отличаются уровни'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final level in LearningLevel.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('${level.title} — ${_description(level)}.'),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _openMap() {
    final level = _selected;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => LearningMapScreen(
          direction: widget.direction,
          initialLevel: level,
          onTopicSelected: widget.onTopicSelected,
          bottomNavigationBar: widget.mapNavigationBar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final diagnosticAvailable = widget.onDiagnosticRequested != null;

    return LearningScaffold(
      title: 'Выбор уровня',
      subtitle: 'Шаг 2 из 2',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        children: [
          const Text(
            'Какой у тебя уровень?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 34),
          const Text(
            'Текущий уровень',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: colors.accent,
                padding: const EdgeInsets.only(left: 12),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(fontSize: 12),
              ),
              onPressed: _showLevelDescriptions,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Чем отличаются'),
                  Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
          ),
          Material(
            color: colors.surface,
            elevation: 3,
            shadowColor: const Color(0x39000000),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: colors.dark
                  ? BorderSide(color: colors.border)
                  : BorderSide.none,
            ),
            child: Column(
              children: [
                for (final level in LearningLevel.values) ...[
                  if (level != LearningLevel.basic)
                    Divider(height: 1, color: colors.border.withAlpha(100)),
                  _LevelRow(
                    level: level,
                    description: _description(level),
                    map: learningMapFor(widget.direction, level),
                    selected: _selected == level,
                    onTap: canStartLearningLevel(widget.direction, level)
                        ? () => setState(() => _selected = level)
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: colors.dark
                  ? colors.mutedSurface
                  : colors.background.withAlpha(190),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border.withAlpha(140)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  size: 16,
                  color: colors.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Не знаешь уровень — пройди диагностику из 10 вопросов, '
                    'она подберёт стартовую точку.',
                    style: TextStyle(color: colors.secondary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      footerBottomPadding: 12,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LearningButton(label: _selected.startLabel, onPressed: _openMap),
          const SizedBox(height: 8),
          Tooltip(
            message: diagnosticAvailable
                ? 'Подобрать уровень'
                : 'Диагностический тест пока недоступен',
            child: LearningButton(
              label: 'Диагностический тест · 10 вопросов',
              onPressed: widget.onDiagnosticRequested,
              secondary: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.level,
    required this.description,
    required this.map,
    required this.selected,
    required this.onTap,
  });

  final LearningLevel level;
  final String description;
  final LearningMap map;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final enabled = onTap != null;
    return Semantics(
      selected: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 69),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? colors.accent : colors.border,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: TextStyle(
                          color: enabled ? colors.text : colors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(color: colors.secondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (enabled)
                  Text(
                    '${map.completedCount}/${map.topicCount}',
                    style: TextStyle(
                      color: colors.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else
                  Icon(Icons.lock_outline, color: colors.secondary, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
