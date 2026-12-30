import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'course_art.dart';
import 'course_entry.dart';
import 'course_menu.dart';
import 'first_lesson.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(UdmurtApp(preferences: preferences));
}

class Exercise {
  const Exercise(
    this.prompt,
    this.answers, {
    this.context,
    this.tiles,
    this.picture,
    this.hints = const {},
  });

  final String prompt;
  final List<String> answers;
  final String? context;
  final List<String>? tiles;
  final int? picture;
  final Map<String, String> hints;
}

const drinkNames = ['кофе', 'чай', 'вода', 'молоко'];
const drinkAssets = ['coffee', 'tea', 'water', 'milk'];

const drinkExercises = [
  Exercise('кофе', ['кофе'], picture: 0),
  Exercise('чай', ['чай'], picture: 1),
  Exercise('ву', ['вода'], picture: 2),
  Exercise('йӧл', ['молоко'], picture: 3),
];

const exercises = [
  Exercise('Привет!', ['ӟечбуресь'], tiles: ['тау', 'ӟечбуресь', 'тауна']),
  Exercise(
    'Как тебя зовут?',
    ['кызьы тынад нимы?'],
    tiles: ['нимы', 'кызьы', 'тынад', 'умой'],
  ),
  Exercise(
    'Меня зовут Маша.',
    ['Мынам нимы Маша'],
    tiles: ['Маша', 'тынад', 'Мынам', 'нимы'],
  ),
  Exercise(
    'Приятно познакомиться!',
    ['тодматскемлы шумпотӥсько.'],
    tiles: ['шумпотӥсько', 'тауна', 'тодматскемлы'],
  ),
  Exercise('Как дела?', [
    'кыӵе ужъёс?',
    'кызьы ужъёс?',
  ], context: 'Общий вопрос.'),
  Exercise(
    'Как твои дела?',
    ['кыӵе ужъёсыд?', 'кызьы ужъёсыд?'],
    hints: {'ужъёс': 'дела', '-ыд': 'твои'},
  ),
  Exercise('Хорошо, спасибо!', ['тау, умой'], tiles: ['умой', 'но', 'тау']),
  Exercise('А у тебя?', [
    'тынад кыӵе?',
    'кыӵе?',
    'ужъёсыд кыӵе?',
  ], context: 'Переспроси одного собеседника после ответа «тау, умой».'),
  Exercise(
    'У меня тоже всё хорошо, спасибо!',
    [
      'мынэсьтым но умой, тау',
      'тау, мынам но ваньмыз умой',
      'мынэсьтым но ваньмыз умой, тау',
      'тау, мынам но умой',
    ],
    hints: {'мынэсьтым но': 'у меня тоже'},
  ),
  Exercise(
    'А у вас?',
    ['тӥляд кыӵе?'],
    context: 'Переспроси нескольких собеседников.',
    tiles: ['кыӵе', 'тынад', 'тӥляд'],
  ),
  Exercise('Спасибо!', ['тау'], tiles: ['тау', 'тауна', 'умой']),
  Exercise(
    'Пожалуйста!',
    ['тауна'],
    context: 'В ответ на «Спасибо!».',
    tiles: ['умой', 'тауна', 'тау'],
  ),
  Exercise(
    'До свидания!',
    ['ӟеч лу'],
    context: 'Попрощайся с одним человеком.',
    tiles: ['луэ', 'ӟеч', 'лу'],
  ),
  Exercise(
    'До свидания!',
    ['ӟеч луэ'],
    context: 'Попрощайся с несколькими людьми.',
    tiles: ['луэ', 'лу', 'ӟеч'],
  ),
  Exercise(
    'До встречи!',
    ['пумиськытозь'],
    tiles: ['ӟеч лу', 'пумиськытозь', 'тауна'],
  ),
];

String normalize(String source) => source
    .toLowerCase()
    .replaceAll(RegExp(r'[.,!?…]'), '')
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

class UdmurtApp extends StatelessWidget {
  const UdmurtApp({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Удмуртский язык',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff643f8d),
        surface: const Color(0xfffff8ef),
      ),
      useMaterial3: true,
    ),
    home: Lesson(preferences: preferences),
  );
}

class Lesson extends StatefulWidget {
  const Lesson({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  late int minutes = widget.preferences.getInt('dailyGoal') ?? 5;
  bool courseOpened = false;
  late int completed = widget.preferences.getInt('completedLessons') ?? 0;
  bool editingGoal = false;
  final answer = TextEditingController();
  final selected = <int>[];
  final mistakes = <Exercise>[];
  List<Exercise> queue = drinkExercises;
  List<Exercise> lesson = drinkExercises;
  int? pictureChoice;
  String? visibleHint;

  String get title =>
      lesson == drinkExercises ? 'Напитки' : 'Приветствие и знакомство';
  int index = 0;
  bool active = false;
  bool reviewing = false;
  bool complete = false;
  bool? correct;

  @override
  void dispose() {
    answer.dispose();
    super.dispose();
  }

  void start(List<Exercise> group) => setState(() {
    active = true;
    reviewing = false;
    complete = false;
    lesson = group;
    queue = group;
    pictureChoice = null;
    visibleHint = null;
    index = 0;
    mistakes.clear();
    selected.clear();
    answer.clear();
    correct = null;
  });

  void check(Exercise exercise) {
    final tiles = exercise.tiles;
    final value = switch ((exercise.picture, pictureChoice, tiles)) {
      (int _, int choice, _) => drinkNames[choice],
      (_, _, final List<String> words) =>
        selected.map((index) => words[index]).join(' '),
      _ => answer.text,
    };
    final matches = exercise.answers.any(
      (item) => normalize(item) == normalize(value),
    );
    FocusScope.of(context).unfocus();
    setState(() {
      correct = matches;
      if (!matches) mistakes.add(exercise);
    });
  }

  void next() => setState(() {
    pictureChoice = null;
    visibleHint = null;
    correct = null;
    answer.clear();
    selected.clear();
    if (index + 1 < queue.length) {
      index++;
    } else if (mistakes.isNotEmpty) {
      queue = List.of(mistakes);
      mistakes.clear();
      reviewing = true;
      index = 0;
    } else {
      complete = true;
      completed |= lesson == drinkExercises ? 1 : 2;
      widget.preferences.setInt('completedLessons', completed);
    }
  });

  void insertLetter(String letter) {
    final selection = answer.selection;
    final text = answer.text;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    answer.value = TextEditingValue(
      text: text.replaceRange(start, end, letter),
      selection: TextSelection.collapsed(offset: start + letter.length),
    );
  }

  void toggleHint(String translation) => setState(() {
    visibleHint = visibleHint == translation ? null : translation;
  });

  Widget drinkCard(int choice, double width, int target) {
    final colors = Theme.of(context).colorScheme;
    final chosen = pictureChoice == choice;
    final color = correct != null && target == choice
        ? const Color(0xff256043)
        : correct == false && chosen
        ? colors.error
        : chosen
        ? colors.primary
        : colors.outlineVariant;
    return SizedBox(
      width: width,
      child: Semantics(
        selected: chosen,
        child: OutlinedButton(
          onPressed: correct == null
              ? () => setState(() => pictureChoice = choice)
              : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.onSurface,
            disabledForegroundColor: colors.onSurface,
            backgroundColor: chosen ? colors.primaryContainer : colors.surface,
            padding: const EdgeInsets.all(8),
            side: BorderSide(color: color, width: chosen ? 2 : 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/drinks/${drinkAssets[choice]}.png',
                  width: double.infinity,
                  height: 100,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 6),
              Text(drinkNames[choice]),
            ],
          ),
        ),
      ),
    );
  }

  void openCourse() {
    const CourseArt('new-word.svg').loadBytes(context).ignore();
    const CourseArt('prompt-hello.svg').loadBytes(context).ignore();
    for (final asset in drinkAssets) {
      precacheImage(AssetImage('assets/drinks/$asset.png'), context);
    }
    setState(() => courseOpened = true);
  }

  @override
  Widget build(BuildContext context) {
    final courseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: courseMint,
        brightness: Brightness.dark,
        surface: courseBackground,
      ),
    );
    if (!courseOpened) {
      return CourseEntry(onStart: openCourse);
    }
    if (editingGoal) {
      return Theme(
        data: courseTheme,
        child: CourseSetup(
          choosingGoal: true,
          minutes: minutes,
          onSelect: (value) => setState(() => minutes = value),
          onBack: () => setState(() {
            minutes = widget.preferences.getInt('dailyGoal') ?? 5;
            editingGoal = false;
          }),
          onContinue: () => setState(() {
            widget.preferences.setInt('dailyGoal', minutes);
            editingGoal = false;
          }),
        ),
      );
    }
    if (!active) {
      return Theme(
        data: courseTheme,
        child: CourseMenu(
          completed: completed,
          minutes: minutes,
          words: {
            ...firstLessonWords,
            for (final item in drinkExercises) item.prompt: item.answers.first,
          },
          onFirstLesson: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (context) => FirstLesson(
                onComplete: () => setState(() {
                  completed |= firstLessonBit;
                  widget.preferences.setInt('completedLessons', completed);
                }),
              ),
            ),
          ),
          onDrinks: () => start(drinkExercises),
          onGreetings: () => start(exercises),
          onGoal: () => setState(() => editingGoal = true),
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final exercise = queue[index];
    final tiles = exercise.tiles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Удмуртский язык'),
        leading: active
            ? IconButton(
                tooltip: 'К урокам',
                onPressed: () => setState(() => active = false),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              key: ValueKey((active, complete, reviewing, index, lesson)),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              children: [
                if (complete) ...[
                  Text(
                    'Урок пройден!',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(title),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() => active = false),
                    child: const Text('К маршруту'),
                  ),
                  OutlinedButton(
                    onPressed: () => start(lesson),
                    child: const Text('Пройти ещё раз'),
                  ),
                ] else ...[
                  Text(
                    '${reviewing ? 'Работа над ошибками' : title}'
                    ' · ${index + 1} из ${queue.length}',
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (index + (correct == null ? 0 : 1)) / queue.length,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    exercise.picture != null
                        ? 'Выбери картинку'
                        : 'Переведи на удмуртский',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (exercise.picture != null) ...[
                          TextButton(
                            onPressed: () => toggleHint(exercise.answers.first),
                            child: Text(
                              exercise.prompt,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                            ),
                          ),
                          if (visibleHint != null)
                            Semantics(
                              liveRegion: true,
                              child: Text('Перевод: ${exercise.answers.first}'),
                            )
                          else
                            const Text('Нажми на слово, чтобы увидеть перевод'),
                        ] else
                          Text(
                            exercise.prompt,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        if (exercise.context case final detail?) ...[
                          const SizedBox(height: 8),
                          Text(detail),
                        ],
                        if (exercise.hints.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final hint in exercise.hints.entries)
                                ActionChip(
                                  label: Text(hint.key),
                                  onPressed: () => toggleHint(hint.value),
                                ),
                            ],
                          ),
                          if (visibleHint case final translation?)
                            Semantics(
                              liveRegion: true,
                              child: Text('Перевод: $translation'),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (exercise.picture case final target?) ...[
                    LayoutBuilder(
                      builder: (context, constraints) => Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (
                            var offset = 0;
                            offset < drinkNames.length;
                            offset++
                          )
                            drinkCard(
                              (offset + [3, 2, 2, 1][target]) %
                                  drinkNames.length,
                              (constraints.maxWidth - 12) / 2,
                              target,
                            ),
                        ],
                      ),
                    ),
                  ] else if (tiles case final words?) ...[
                    Container(
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: selected.isEmpty
                          ? const Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Нажимай на слова по порядку'),
                            )
                          : Wrap(
                              spacing: 8,
                              children: [
                                for (final tile in selected)
                                  InputChip(
                                    label: Text(words[tile]),
                                    onDeleted: correct == null
                                        ? () => setState(
                                            () => selected.remove(tile),
                                          )
                                        : null,
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (var tile = 0; tile < words.length; tile++)
                          ActionChip(
                            label: Text(words[tile]),
                            onPressed:
                                correct != null || selected.contains(tile)
                                ? null
                                : () => setState(() => selected.add(tile)),
                          ),
                      ],
                    ),
                  ] else ...[
                    TextField(
                      controller: answer,
                      readOnly: correct != null,
                      onSubmitted: (value) {
                        if (correct == null && normalize(value).isNotEmpty) {
                          check(exercise);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Твой перевод',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final letter in ['ӝ', 'ӟ', 'ӥ', 'ӧ', 'ӵ'])
                          ActionChip(
                            label: Text(letter),
                            onPressed: correct == null
                                ? () => insertLetter(letter)
                                : null,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (correct case final success?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          success
                              ? 'Верно!'
                              : 'Подходящий перевод — ${exercise.answers.first}',
                          style: TextStyle(
                            color: success
                                ? const Color(0xff256043)
                                : colors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: answer,
                    builder: (context, value, child) {
                      final hasAnswer = exercise.picture != null
                          ? pictureChoice != null
                          : tiles == null
                          ? normalize(value.text).isNotEmpty
                          : selected.isNotEmpty;
                      return FilledButton(
                        onPressed: correct != null
                            ? next
                            : hasAnswer
                            ? () => check(exercise)
                            : null,
                        child: Text(correct == null ? 'Проверить' : 'Далее'),
                      );
                    },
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
