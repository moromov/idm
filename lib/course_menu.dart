import 'package:flutter_svg/flutter_svg.dart';

import 'package:material_ui/material_ui.dart';

import 'course_art.dart';
import 'course_entry.dart';

const firstLessonBit = 4;

const courseBackground = Color(0xff211a2d);
const coursePanel = Color(0xff322640);
const courseAccent = Color(0xffffb662);
const courseMint = Color(0xff9edcca);

class CourseSetup extends StatelessWidget {
  const CourseSetup({
    super.key,
    required this.choosingGoal,
    required this.minutes,
    required this.onSelect,
    required this.onContinue,
    required this.onBack,
  });

  final bool choosingGoal;
  final int minutes;
  final ValueChanged<int> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: courseBackground,
      appBar: AppBar(
        title: const Text('Удмуртский язык'),
        backgroundColor: courseBackground,
        leading: choosingGoal
            ? IconButton(
                tooltip: 'Назад',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      LinearProgressIndicator(
                        value: choosingGoal ? 1 : .5,
                        color: courseAccent,
                        backgroundColor: coursePanel,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      if (!choosingGoal) ...[
                        const SizedBox(height: 32),
                        Image.asset('assets/course/guide.png', height: 224),
                        const SizedBox(height: 18),
                        Text(
                          'Ӟечбуресь!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Привет! Давай учить удмуртский вместе.',
                          textAlign: TextAlign.center,
                        ),
                      ] else ...[
                        const SizedBox(height: 24),
                        Text(
                          'Сколько минут в день хочешь заниматься?',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        RadioGroup<int>(
                          groupValue: minutes,
                          onChanged: (value) {
                            if (value != null) onSelect(value);
                          },
                          child: Column(
                            children: [
                              for (final option in [5, 10, 15, 20])
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: RadioListTile<int>(
                                    value: option,
                                    title: Text('$option минут в день'),
                                    selected: minutes == option,
                                    activeColor: courseAccent,
                                    tileColor: coursePanel,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('setup-continue'),
                      onPressed: onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: courseAccent,
                        foregroundColor: courseBackground,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(choosingGoal ? 'Открыть курс' : 'Далее'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CourseMenu extends StatefulWidget {
  const CourseMenu({
    super.key,
    required this.completed,
    required this.minutes,
    required this.words,
    required this.onFirstLesson,
    required this.onDrinks,
    required this.onGreetings,
    required this.onGoal,
  });

  final int completed;
  final int minutes;
  final Map<String, String> words;
  final VoidCallback onFirstLesson;
  final VoidCallback onDrinks;
  final VoidCallback onGreetings;
  final VoidCallback onGoal;

  @override
  State<CourseMenu> createState() => _CourseMenuState();
}

class _CourseMenuState extends State<CourseMenu> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drinksDone = widget.completed & 1 != 0;
    final greetingsDone = widget.completed & 2 != 0;
    const firstStepsLessons = [firstLessonBit, 8, 16, 32];
    final count = firstStepsLessons
        .where((bit) => widget.completed & bit != 0)
        .length;
    final firstStepsDone = count == firstStepsLessons.length;
    return Scaffold(
      backgroundColor: entryBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 402),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: entryAccent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'МОДУЛЬ 1 РАЗДЕЛ 1',
                              style: TextStyle(
                                color: Color(0xffb9a079),
                                fontSize: 13,
                                fontFamily: glinaFont,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              'ПЕРВЫЕ ШАГИ',
                              style: TextStyle(
                                color: entryBackground,
                                fontSize: 23,
                                height: 1.05,
                                fontFamily: glinaFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<int>(
                        key: const ValueKey('course-sections'),
                        tooltip: 'Разделы курса',
                        iconColor: entryBackground,
                        onSelected: (index) => setState(() => tab = index),
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 0, child: Text('Курс')),
                          PopupMenuItem(value: 1, child: Text('Слова')),
                          PopupMenuItem(value: 2, child: Text('Прогресс')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (tab == 0) ...[
                  Align(
                    alignment: const Alignment(.06, 0),
                    child: _Stop(
                      title: 'Урок 1',
                      progress: count,
                      onPressed: widget.onFirstLesson,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: const Alignment(-.48, 0),
                    child: _Stop(
                      title: 'Напитки',
                      completed: drinksDone && firstStepsDone,
                      onPressed: firstStepsDone ? widget.onDrinks : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: const Alignment(.08, 0),
                    child: _Stop(
                      title: 'Приветствие и знакомство',
                      completed: greetingsDone && drinksDone && firstStepsDone,
                      onPressed: firstStepsDone && drinksDone
                          ? widget.onGreetings
                          : null,
                    ),
                  ),
                ] else if (tab == 1) ...[
                  Text('Словарь', style: theme.textTheme.headlineSmall),
                  for (final word in widget.words.entries)
                    ListTile(title: Text(word.key), trailing: Text(word.value)),
                ] else ...[
                  Text('Цель · ${widget.minutes} мин в день'),
                  const SizedBox(height: 12),
                  Text(
                    'Пройдено уроков · $count из 4',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: count / 4),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: widget.onGoal,
                    child: const Text('Изменить дневную цель'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.title,
    this.progress,
    this.completed = false,
    this.onPressed,
  });

  final String title;
  final int? progress;
  final bool completed;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final available = onPressed != null;
    final disk = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 106,
          height: 97,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture(
                available
                    ? const CourseArt('step.svg')
                    : const CourseArt('lock.svg'),
                key: available ? null : const ValueKey('locked-lesson'),
              ),
              if (completed)
                const Icon(
                  Icons.check_rounded,
                  size: 44,
                  color: entryBackground,
                ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      key: ValueKey(title),
      label: title,
      button: true,
      enabled: available,
      child: Tooltip(
        message: title,
        excludeFromSemantics: true,
        child: progress != null
            ? SizedBox(
                width: 137,
                height: 137,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (order, number, alignment) in const [
                      (1, 5, Alignment.topRight),
                      (2, 6, Alignment.bottomRight),
                      (3, 4, Alignment.bottomLeft),
                      (4, 3, Alignment.topLeft),
                    ])
                      Align(
                        alignment: alignment,
                        child: SvgPicture(
                          CourseArt('arc-$number.svg'),
                          key: ValueKey('progress-sector-$order'),
                          colorFilter: ColorFilter.mode(
                            order <= progress!
                                ? const Color(0xfff3d29e)
                                : const Color(0xffd9d9d9),
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    disk,
                  ],
                ),
              )
            : disk,
      ),
    );
  }
}
