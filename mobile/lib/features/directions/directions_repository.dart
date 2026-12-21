enum LearningDirection {
  blender('Blender', '3D-моделирование'),
  unity('Unity', 'Игры и XR'),
  programming('Программирование', 'C# · алгоритмы'),
  technicalEnglish('Технический английский', 'EN ⇄ RU · 60 терминов');

  const LearningDirection(this.title, this.description);

  final String title;
  final String description;
}
