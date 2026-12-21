import 'package:flutter/material.dart';

import '../map/learning_widgets.dart';
import '../map/map_repository.dart';
import 'topics_repository.dart';

enum _TopicFilter {
  all('Все'),
  inProgress('В процессе'),
  completed('Готово'),
  review('Ошибки');

  const _TopicFilter(this.label);

  final String label;

  bool includes(LearningTopic topic) => switch (this) {
    all => true,
    inProgress => topic.inProgress,
    completed => topic.completed,
    review => topic.needsReview,
  };
}

class TopicsScreen extends StatefulWidget {
  const TopicsScreen({
    super.key,
    required this.module,
    required this.level,
    this.onTopicSelected,
  });

  final LearningModule module;
  final LearningLevel level;
  final ValueChanged<LearningTopic>? onTopicSelected;

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  _TopicFilter _filter = _TopicFilter.all;
  LearningTopic? _selected;

  Future<void> _showFilters() async {
    final filter = await showModalBottomSheet<_TopicFilter>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in _TopicFilter.values)
              ListTile(
                title: Text(option.label),
                selected: option == _filter,
                trailing: option == _filter ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (mounted && filter != null) setState(() => _filter = filter);
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final module = widget.module;
    final topics = module.topics;
    final topicCount = learningCount(topics.length, 'тема', 'темы', 'тем');
    final visible = topics.asMap().entries.where(
      (entry) => _filter.includes(entry.value),
    );

    return LearningScaffold(
      title: module.title,
      headerTrailing: LearningIconButton(
        icon: Icons.settings_outlined,
        tooltip: 'Фильтры тем',
        onPressed: _showFilters,
      ),
      subtitle:
          '$topicCount · ${module.progressPercent}% · '
          '${widget.level.title.toLowerCase()}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          LearningChoices(
            options: _TopicFilter.values,
            selected: _filter,
            labelFor: (filter) =>
                '${filter.label} ${topics.where(filter.includes).length}',
            onChanged: (filter) => setState(() => _filter = filter),
          ),
          const SizedBox(height: 6),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _filter == _TopicFilter.all
                    ? 'В этом модуле пока нет тем.'
                    : 'Нет тем с этим статусом.',
                style: TextStyle(color: colors.secondary),
              ),
            ),
          for (final entry in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TopicRow(
                topic: entry.value,
                number: entry.key + 1,
                selected: entry.value == _selected,
                onTap: () {
                  setState(() => _selected = entry.value);
                  widget.onTopicSelected?.call(entry.value);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final LearningTopic topic;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final exercises = learningCount(
      topic.exerciseCount,
      'задание',
      'задания',
      'заданий',
    );
    final cards = learningCount(
      topic.cardCount,
      'карточка',
      'карточки',
      'карточек',
    );
    final description = topic.inProgress
        ? '${topic.answered} из ${topic.exerciseCount} · в процессе'
        : topic.cardCount == 0
        ? exercises
        : '$exercises · $cards';

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 33,
                  height: 33,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: topic.inProgress
                        ? colors.accent
                        : colors.mutedSurface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: topic.inProgress
                      ? Icon(
                          Icons.play_arrow_rounded,
                          color: colors.onButton,
                          size: 18,
                        )
                      : topic.completed
                      ? Icon(
                          Icons.check_rounded,
                          color: colors.accent,
                          size: 18,
                        )
                      : Text(
                          number.toString().padLeft(2, '0'),
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.title,
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        description,
                        style: TextStyle(color: colors.secondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (topic.inProgress)
                  LearningBadge('${topic.progressPercent}%')
                else
                  Icon(
                    selected ? Icons.radio_button_checked : Icons.chevron_right,
                    color: selected ? colors.accent : colors.secondary,
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
