import '../directions/directions_repository.dart';
import '../topics/topics_repository.dart';

enum LearningLevel {
  basic(
    'Базовый',
    'Интерфейс, навигация, основные команды',
    'Начать с базового',
  ),
  advanced(
    'Продвинутый',
    'Связи функций, порядок операций, типичные ошибки',
    'Начать с продвинутого',
  ),
  specialized(
    'Специализированный',
    'Профильные задачи и оптимизация',
    'Начать со специализированного',
  );

  const LearningLevel(this.title, this.description, this.startLabel);

  final String title;
  final String description;
  final String startLabel;
}

bool canStartLearningLevel(LearningDirection direction, LearningLevel level) =>
    level != LearningLevel.specialized ||
    learningMapFor(direction, LearningLevel.advanced).progressPercent >= 70;

class LearningModule {
  const LearningModule(
    this.title,
    this.topics, {
    this.requiredPercent,
    this.resumeLessonNumber,
  });

  final String title;
  final List<LearningTopic> topics;
  final int? requiredPercent;
  final int? resumeLessonNumber;

  int get completedCount => topics.where((topic) => topic.completed).length;
  bool get completed => topics.isNotEmpty && completedCount == topics.length;
  bool get inProgress =>
      !completed && topics.any((topic) => topic.completed || topic.inProgress);
  int get progressPercent =>
      topics.isEmpty ? 0 : (100 * completedCount / topics.length).round();
}

class LearningMap {
  const LearningMap(this.modules, {this.catalogTopicCount});

  // The screens show the full catalog totals from the mockup. The fixture
  // contains only enough lessons to exercise the navigation.
  final List<LearningModule> modules;
  final int? catalogTopicCount;

  int get topicCount =>
      catalogTopicCount ??
      modules.fold(0, (total, module) => total + module.topics.length);
  int get completedCount =>
      modules.fold(0, (total, module) => total + module.completedCount);
  int get progressPercent =>
      topicCount == 0 ? 0 : (100 * completedCount / topicCount).round();

  bool isLocked(LearningModule module) {
    final required = module.requiredPercent;
    if (required == null) return false;

    final prerequisites = modules.where((item) => item.requiredPercent == null);
    final available = prerequisites.fold<int>(
      0,
      (total, item) => total + item.topics.length,
    );
    final completed = prerequisites.fold<int>(
      0,
      (total, item) => total + item.completedCount,
    );
    return available == 0 || 100 * completed < required * available;
  }

  LearningModule? get nextModule {
    for (final module in modules) {
      if (!module.completed && !isLocked(module)) return module;
    }
    return null;
  }
}

LearningMap learningMapFor(LearningDirection direction, LearningLevel level) {
  return switch ((direction, level)) {
    (LearningDirection.blender, LearningLevel.basic) => const LearningMap([
      LearningModule('Интерфейс Blender', [
        LearningTopic('Рабочие пространства', completed: true),
        LearningTopic('Редакторы и панели', completed: true),
        LearningTopic('Outliner', completed: true),
      ]),
      LearningModule('Навигация в 3D', [
        LearningTopic('Орбита, панорама и масштаб', completed: true),
        LearningTopic('Виды и проекции', completed: true),
      ]),
      LearningModule(
        'Объекты и трансформации',
        blenderTransformTopics,
        resumeLessonNumber: 4,
      ),
      LearningModule('Полигональное моделирование', [
        LearningTopic('Edit Mode'),
        LearningTopic('Вершины, рёбра и грани'),
        LearningTopic('Loop Cut'),
        LearningTopic('Bevel'),
        LearningTopic('Merge'),
        LearningTopic('Нормали'),
      ], requiredPercent: 70),
      LearningModule('Материалы и текстуры', [
        LearningTopic('Слоты материалов'),
        LearningTopic('Principled BSDF'),
        LearningTopic('Типы текстур'),
        LearningTopic('UV-координаты'),
        LearningTopic('Назначение текстуры'),
      ], requiredPercent: 70),
      LearningModule('Анимация и рендер', [
        LearningTopic('Ключевые кадры'),
        LearningTopic('Timeline'),
        LearningTopic('Освещение'),
        LearningTopic('Камера'),
        LearningTopic('Настройки рендера'),
      ], requiredPercent: 70),
    ]),
    (LearningDirection.blender, LearningLevel.advanced) => const LearningMap([
      LearningModule('Модификаторы', [
        LearningTopic('Стек модификаторов'),
        LearningTopic('Mirror и Array'),
        LearningTopic('Порядок применения'),
      ]),
    ], catalogTopicCount: 40),
    (LearningDirection.blender, LearningLevel.specialized) => const LearningMap(
      [
        LearningModule('UV и оптимизация моделей', [
          LearningTopic('Швы UV-развёртки'),
          LearningTopic('Упаковка островов'),
          LearningTopic('Подготовка модели для VR'),
        ]),
      ],
    ),
    (LearningDirection.unity, LearningLevel.basic) => const LearningMap([
      LearningModule('Интерфейс Unity', [
        LearningTopic('Окна Scene и Game'),
        LearningTopic('Hierarchy'),
        LearningTopic('Inspector'),
      ]),
      LearningModule('Сцены и объекты', [
        LearningTopic('GameObject и Component'),
        LearningTopic('Transform'),
        LearningTopic('Prefab'),
      ]),
    ], catalogTopicCount: 38),
    (LearningDirection.unity, LearningLevel.advanced) => const LearningMap([
      LearningModule('Физика и взаимодействия', [
        LearningTopic('Rigidbody'),
        LearningTopic('Collider и Trigger'),
      ]),
    ]),
    (LearningDirection.unity, LearningLevel.specialized) => const LearningMap([
      LearningModule('XR-взаимодействия', [
        LearningTopic('XR Origin'),
        LearningTopic('Захват объекта'),
      ]),
    ]),
    (LearningDirection.programming, LearningLevel.basic) => const LearningMap([
      LearningModule('Алгоритмы и данные', [
        LearningTopic('Алгоритмы'),
        LearningTopic('Переменные и типы'),
        LearningTopic('Операторы'),
      ]),
      LearningModule('Управляющие конструкции', [
        LearningTopic('Условия'),
        LearningTopic('Циклы'),
        LearningTopic('Функции'),
      ]),
    ], catalogTopicCount: 26),
    (LearningDirection.programming, LearningLevel.advanced) =>
      const LearningMap([
        LearningModule('ООП и отладка', [
          LearningTopic('Классы и объекты'),
          LearningTopic('Точки останова'),
        ]),
      ]),
    (LearningDirection.programming, LearningLevel.specialized) =>
      const LearningMap([
        LearningModule('Работа с API', [
          LearningTopic('Запрос и ответ'),
          LearningTopic('Обработка ошибок'),
        ]),
      ]),
    (LearningDirection.technicalEnglish, LearningLevel.basic) =>
      const LearningMap([
        LearningModule('Интерфейсные глаголы', [
          LearningTopic('Open, Save и Close', completed: true),
          LearningTopic('Apply и Cancel', completed: true),
          LearningTopic('Undo и Redo'),
        ]),
        LearningModule('Термины разработки', [
          LearningTopic('Build и Run', completed: true),
          LearningTopic('Warning и Error', completed: true),
          LearningTopic('Debug и Release'),
        ]),
      ], catalogTopicCount: 12),
    (LearningDirection.technicalEnglish, LearningLevel.advanced) =>
      const LearningMap([
        LearningModule('Сообщения об ошибках', [
          LearningTopic('Missing и Invalid'),
          LearningTopic('Expected и Actual'),
        ]),
      ]),
    (LearningDirection.technicalEnglish, LearningLevel.specialized) =>
      const LearningMap([
        LearningModule('Термины VR и XR', [
          LearningTopic('Tracking и Latency'),
          LearningTopic('Locomotion и Teleportation'),
        ]),
      ]),
  };
}
