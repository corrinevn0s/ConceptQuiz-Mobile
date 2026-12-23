import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'features/auth/login_screen.dart';

void main() {
  runApp(const ConceptQuizApp());
}

class ConceptQuizApp extends StatelessWidget {
  const ConceptQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Concept Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF5F5EF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00C4BB)),
      ),
      home: const HomeScreen(),
    );
  }
}

const Color ink = Color(0xFF222222);
const Color cardBackground = Color(0xFFF5F5EF);
const String imageFolder = 'assets/images/';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  bool showEmptyScreen = false;

  void openEmptyScreen() {
    setState(() {
      showEmptyScreen = true;
    });
  }

  void selectTab(int index) {
    if (index == 4) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    setState(() {
      selectedTab = index;
      showEmptyScreen = index != 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.3,
                child: Image.asset(
                  '${imageFolder}learning_background_light.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 768),
                child: showEmptyScreen
                    ? const Center(
                        child: Text(
                          'Экран пустой',
                          style: TextStyle(fontSize: 16, color: ink),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 106),
                        children: [
                          buildHeader(),
                          const SizedBox(height: 8),
                          buildSyncMessage(),
                          const SizedBox(height: 12),
                          buildCurrentLesson(),
                          const SizedBox(height: 3),
                          buildLessonsTitle(),
                          buildLessonCard(
                            '🗂️',
                            'Слои и коллекции',
                            ['Collection', 'Outliner', 'Hide (H)'],
                            '6 мин',
                          ),
                          const SizedBox(height: 12),
                          buildLessonCard(
                            '📐',
                            'Привязки и снап',
                            ['Snap (Shift+Tab)', 'Increment', 'Vertex'],
                            '5 мин',
                          ),
                          const SizedBox(height: 8),
                          const Center(
                            child: SizedBox(
                              width: 22,
                              height: 7,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: buildBottomNavigation(),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Row(
      children: [
        Image.asset(
          '${imageFolder}concept_quiz_logo.png',
          width: 28,
          height: 21,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Concept Quiz',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.34,
                  color: ink,
                ),
              ),
              Text(
                'Blender · Базовый',
                style: TextStyle(fontSize: 10, color: ink),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: openEmptyScreen,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x14545454)),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        '${imageFolder}icon_bell.svg',
                        width: 18,
                        height: 18,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCDC14),
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      '3',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSyncMessage() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: openEmptyScreen,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SvgPicture.asset('${imageFolder}icon_globe.svg', width: 14),
            const SizedBox(width: 8),
            const Text(
              '2 результата ждут синхронизации',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCurrentLesson() {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: const Color(0x10222222),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: openEmptyScreen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 74,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCDC14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.63),
                      child: Image.asset(
                        '${imageFolder}hero_mascot.png',
                        width: 49,
                        height: 58,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Продолжить\nвыполнение',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.34,
                        color: ink,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        '${imageFolder}icon_play.svg',
                        width: 18,
                        height: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Урок № 4 · «Extrude и Inset»',
                style: TextStyle(fontSize: 12, color: ink),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    '3/8',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: const LinearProgressIndicator(
                        value: 0.375,
                        minHeight: 8,
                        color: Color(0xFF00C4BB),
                        backgroundColor: cardBackground,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 32,
                    child: Text(
                      '38%',
                      textAlign: TextAlign.right,
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLessonsTitle() {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Мои уроки',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.24,
                color: ink,
              ),
            ),
          ),
          InkWell(
            onTap: openEmptyScreen,
            child: Row(
              children: [
                const Text(
                  'Все уроки',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 4),
                SvgPicture.asset('${imageFolder}icon_chevron.svg', width: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLessonCard(
    String emoji,
    String title,
    List<String> terms,
    String duration,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: openEmptyScreen,
        child: SizedBox(
          height: 128,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 35)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cardBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '«$title»',
                          style: const TextStyle(
                            fontSize: 11.5,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      ...terms.map(
                        (term) => Text(
                          term,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.45,
                            color: ink,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          SvgPicture.asset(
                            '${imageFolder}icon_clock.svg',
                            width: 12,
                            height: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            duration,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBottomNavigation() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 768),
      height: 86,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Row(
        children: [
          buildNavigationItem(0, 'Главная', 'nav_home.svg'),
          buildNavigationItem(1, 'Карта', 'nav_map.svg'),
          buildNavigationItem(2, 'Повтор', 'nav_review.svg'),
          buildNavigationItem(3, 'Словарь', 'nav_glossary.svg'),
          buildNavigationItem(4, 'Профиль', 'nav_profile.svg'),
        ],
      ),
    );
  }

  Widget buildNavigationItem(int index, String title, String iconFile) {
    final bool isSelected = selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () => selectTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? cardBackground : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                '$imageFolder$iconFile',
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
