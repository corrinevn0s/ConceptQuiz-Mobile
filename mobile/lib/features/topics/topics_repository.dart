class LearningTopic {
  const LearningTopic(
    this.title, {
    this.exerciseCount = 5,
    this.cardCount = 3,
    this.completed = false,
    this.answered = 0,
    this.needsReview = false,
  });

  final String title;
  final int exerciseCount;
  final int cardCount;
  final bool completed;
  final int answered;
  final bool needsReview;

  bool get inProgress => !completed && answered > 0;
  int get progressPercent =>
      exerciseCount == 0 ? 0 : (100 * answered / exerciseCount).round();
}

const blenderTransformTopics = [
  LearningTopic('Введение в интерфейс', completed: true),
  LearningTopic('Камера и навигация', completed: true, cardCount: 2),
  LearningTopic(
    'Объекты сцены',
    completed: true,
    exerciseCount: 6,
    cardCount: 4,
  ),
  LearningTopic('Перемещение и вращение', completed: true),
  LearningTopic('Масштаб и точка опоры', completed: true, needsReview: true),
  LearningTopic('Иерархия объектов', completed: true, cardCount: 2),
  LearningTopic('Дублирование и копии', completed: true, needsReview: true),
  LearningTopic('Extrude и Inset', exerciseCount: 8, cardCount: 5, answered: 3),
  LearningTopic('Слои и коллекции'),
  LearningTopic('Привязки и снап', exerciseCount: 6, cardCount: 2),
  LearningTopic('Простые модификаторы', exerciseCount: 7, cardCount: 4),
  LearningTopic('Практика: собрать сцену', exerciseCount: 4, cardCount: 0),
  LearningTopic('Контрольная по модулю', exerciseCount: 10, cardCount: 0),
];
