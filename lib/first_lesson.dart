import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'course_art.dart';
import 'course_entry.dart';

enum _TaskType { translation, reverse, pairs, phrase, dialogue, writing }

class _Task {
  const _Task(
    this.type,
    this.prompt,
    this.options,
    this.solution, {
    this.newWord = false,
    this.art,
    this.writtenAnswer,
  });

  final _TaskType type;
  final String prompt;
  final List<String> options;
  final List<int> solution;
  final bool newWord;
  final String? art;
  final String? writtenAnswer;

  String get title => switch (type) {
    _TaskType.translation => 'Выбери перевод',
    _TaskType.reverse => 'Переведи на удмуртский',
    _TaskType.pairs => prompt,
    _TaskType.phrase => 'Собери фразу',
    _TaskType.dialogue => 'Закончи диалог',
    _TaskType.writing => 'Напиши перевод',
  };
}

const firstLessonWords = {
  'Ӟечбур!': 'Привет!',
  'Тау!': 'Спасибо!',
  'Умой': 'Хорошо',
  'Ӟеч луы!': 'До свидания!',
};

const _tasks = [
  _Task(
    _TaskType.translation,
    'Ӟечбур!',
    ['Спасибо!', 'Привет!', 'Пока!'],
    [1],
    newWord: true,
    art: 'prompt-hello.svg',
  ),
  _Task(
    _TaskType.translation,
    'Тау!',
    ['Спасибо!', 'Привет!', 'Хорошо!'],
    [0],
    newWord: true,
    art: 'prompt-thanks.svg',
  ),
  _Task(
    _TaskType.reverse,
    'Привет!',
    ['Тау!', 'Ӟечбур!'],
    [1],
    art: 'prompt-hello-ru.svg',
  ),
  _Task(
    _TaskType.pairs,
    'Соедини пары',
    ['Ӟечбур!', 'Тау', 'Спасибо', 'Привет'],
    [1, 0],
  ),
  _Task(
    _TaskType.translation,
    'Умой',
    ['Привет', 'Спасибо', 'Хорошо'],
    [2],
    newWord: true,
    art: 'prompt-good.svg',
  ),
  _Task(
    _TaskType.translation,
    'Ӟеч луы!',
    ['До свидания!', 'Спасибо!', 'Привет!'],
    [0],
    newWord: true,
    art: 'prompt-goodbye.svg',
  ),
  _Task(
    _TaskType.phrase,
    'Хорошо, спасибо!',
    ['Тау', 'Умой', 'Ӟечбур'],
    [1, 0],
    art: 'prompt-good-thanks.svg',
  ),
  _Task(
    _TaskType.dialogue,
    'Ӟечбур!',
    ['Тау!', 'Ӟеч луы!', 'Ӟечбур!'],
    [2],
    art: 'prompt-hello-dialogue.svg',
  ),
  _Task(_TaskType.writing, 'Спасибо!', [], [], writtenAnswer: 'Тау'),
  _Task(
    _TaskType.pairs,
    'Соедини все пары',
    [
      'Ӟечбур!',
      'Тау!',
      'Умой',
      'Ӟеч луы!',
      'Хорошо',
      'До свидания!',
      'Привет!',
      'Спасибо!',
    ],
    [2, 3, 0, 1],
  ),
];

class FirstLesson extends StatefulWidget {
  const FirstLesson({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<FirstLesson> createState() => _FirstLessonState();
}

class _FirstLessonState extends State<FirstLesson>
    with SingleTickerProviderStateMixin {
  late final _feedbackAnimation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 180),
  );
  bool _advancing = false;

  List<_Task> queue = _tasks;
  final mistakes = <_Task>[];
  final selection = <int>[];
  final written = TextEditingController();
  final pairs = <int, int>{};
  int index = 0;
  int? left;
  bool? correct;
  bool complete = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final task in _tasks) {
      if (task.art case final art?) CourseArt(art).loadBytes(context).ignore();
    }
    const CourseArt('new-word.svg').loadBytes(context).ignore();
  }

  @override
  void dispose() {
    _feedbackAnimation.dispose();
    written.dispose();
    super.dispose();
  }

  bool get isPairs => queue[index].type == _TaskType.pairs;

  String _normalizeWritten(String value) =>
      value.trim().toLowerCase().replaceFirst(RegExp(r'[.!?]+$'), '').trim();

  bool get ready => switch (queue[index].type) {
    _TaskType.pairs => pairs.length == queue[index].solution.length,
    _TaskType.writing => _normalizeWritten(written.text).isNotEmpty,
    _ => selection.isNotEmpty,
  };

  void check() {
    if (!ready || correct != null) return;
    final task = queue[index];
    final bool matches;
    if (task.writtenAnswer case final expected?) {
      matches = _normalizeWritten(written.text) == _normalizeWritten(expected);
      FocusScope.of(context).unfocus();
    } else {
      final values = isPairs
          ? List.generate(task.solution.length, (index) => pairs[index]!)
          : selection;
      matches =
          values.length == task.solution.length &&
          List.generate(
            task.solution.length,
            (index) => values[index] == task.solution[index],
          ).every((match) => match);
    }
    setState(() {
      correct = matches;
      if (!matches) mistakes.add(queue[index]);
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _feedbackAnimation.value = 1;
    } else {
      _feedbackAnimation.forward();
    }
  }

  Future<void> next() async {
    if (_advancing) return;
    _advancing = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _feedbackAnimation.value = 0;
    } else {
      await _feedbackAnimation.reverse();
    }
    if (!mounted) return;
    setState(() {
      _advancing = false;
      correct = null;
      selection.clear();
      written.clear();
      pairs.clear();
      left = null;
      if (index + 1 < queue.length) {
        index++;
      } else if (mistakes.isNotEmpty) {
        queue = List.of(mistakes);
        mistakes.clear();
        index = 0;
      } else {
        complete = true;
        widget.onComplete();
      }
    });
  }

  static const _green = Color(0xff7cba34);
  static const _red = Color(0xffdb4949);

  Widget option(
    String label, {
    required bool selected,
    required VoidCallback onTap,
    bool? pairResult,
  }) {
    final result = selected ? pairResult ?? correct : null;
    final foreground = switch (result) {
      true => _green,
      false => _red,
      null => selected ? entryBackground : Colors.white,
    };
    final border = switch (result) {
      true => const Color(0xff658a2d),
      false => const Color(0xfff6a4a4),
      null => selected ? entryAccent : const Color(0xff46515a),
    };
    return OutlinedButton(
      onPressed: correct == null ? onTap : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        disabledForegroundColor: foreground,
        backgroundColor: selected ? entryAccent : Colors.transparent,
        disabledBackgroundColor: result != null ? entryBackground : null,
        minimumSize: const Size(0, 55),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: BorderSide(color: border, width: result == null ? 1 : 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(fontFamily: glinaFont, fontSize: 21),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  bool pairIsCorrect(_Task task, int row, {required bool right}) => right
      ? pairs[task.solution.indexOf(row)] == row
      : pairs[row] == task.solution[row];

  String correctAnswer(_Task task) {
    if (task.writtenAnswer case final answer?) return answer;
    if (!isPairs)
      return task.solution.map((item) => task.options[item]).join(' ');
    final count = task.solution.length;
    return [
      for (var index = 0; index < count; index++)
        '${task.options[index]} — ${task.options[count + task.solution[index]]}',
    ].join('\n');
  }

  Widget actionButton(String label, Color background, VoidCallback? action) =>
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: entryBackground,
            disabledBackgroundColor: const Color(0xff39444f),
            disabledForegroundColor: const Color(0xff8a959e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontFamily: glinaFont, fontSize: 23),
          ),
          child: Text(label),
        ),
      );

  Widget feedbackPanel(BuildContext context, _Task task, bool success) {
    final color = success ? _green : _red;
    return AnimatedBuilder(
      key: const ValueKey('answer-feedback'),
      animation: _feedbackAnimation,
      builder: (context, child) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: Curves.easeOutCubic.transform(_feedbackAnimation.value),
          child: child,
        ),
      ),
      child: ColoredBox(
        color: success ? const Color(0xff1f3528) : const Color(0xff202f36),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 402),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: DefaultTextStyle(
                          style: TextStyle(
                            color: color,
                            fontFamily: glinaFont,
                            fontSize: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                success ? 'Потрясающе!' : 'Неверно',
                                style: const TextStyle(fontSize: 30),
                              ),
                              if (!success) ...[
                                const SizedBox(height: 8),
                                const Text('Правильный ответ'),
                                const SizedBox(height: 8),
                                Text(
                                  correctAnswer(task),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w100,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    actionButton(
                      success ? 'Далее' : 'Понятно',
                      success
                          ? const Color(0xff96d434)
                          : const Color(0xffed5454),
                      next,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget pairColumn(_Task task, {required bool right}) {
    final count = task.solution.length;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var row = 0; row < count; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: option(
                task.options[right ? count + row : row],
                pairResult: correct == null
                    ? null
                    : pairIsCorrect(task, row, right: right),
                selected: right
                    ? pairs.containsValue(row)
                    : left == row || pairs.containsKey(row),
                onTap: () => setState(() {
                  if (!right) {
                    left = row;
                  } else if (left case final source?) {
                    pairs.removeWhere((_, target) => target == row);
                    pairs[source] = row;
                    left = null;
                  }
                }),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = queue[index];
    return Scaffold(
      backgroundColor: entryBackground,
      body: SafeArea(
        bottom: false,
        left: false,
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 402),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(task),
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      builder: (context, progress, child) => Opacity(
                        opacity: progress,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - progress)),
                          child: child,
                        ),
                      ),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(36, 20, 36, 12),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              tooltip: 'К урокам',
                              color: Colors.white,
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back),
                            ),
                          ),
                          LinearProgressIndicator(
                            value: complete ? 1 : (index + 1) / queue.length,
                            color: entryAccent,
                            backgroundColor: const Color(0xff3d484f),
                            minHeight: 16,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          const SizedBox(height: 16),
                          if (complete)
                            const Text(
                              'Урок пройден!',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: glinaFont,
                                fontSize: 30,
                              ),
                            )
                          else ...[
                            if (task.newWord)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: SvgPicture(
                                  const CourseArt('new-word.svg'),
                                  width: 98,
                                  semanticsLabel: 'Новое слово',
                                ),
                              ),
                            Text(
                              task.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: glinaFont,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (isPairs)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  pairColumn(task, right: false),
                                  const SizedBox(width: 8),
                                  pairColumn(task, right: true),
                                ],
                              )
                            else ...[
                              if (task.art case final art?)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: SvgPicture(
                                    CourseArt(art),
                                    semanticsLabel:
                                        task.type == _TaskType.dialogue
                                        ? '${task.prompt} Что ответишь?'
                                        : task.prompt,
                                  ),
                                )
                              else
                                Row(
                                  children: [
                                    SvgPicture(
                                      const CourseArt('mascot.svg'),
                                      width: 40,
                                      height: 40,
                                    ),
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: entryAccent,
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(24),
                                            topRight: Radius.circular(24),
                                            bottomRight: Radius.circular(24),
                                          ),
                                        ),
                                        child: Text(
                                          task.prompt.toUpperCase(),
                                          style: const TextStyle(
                                            color: entryBackground,
                                            fontFamily: glinaFont,
                                            fontSize: 23,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (task.type == _TaskType.phrase) ...[
                                const SizedBox(height: 20),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final item in selection)
                                      option(
                                        task.options[item],
                                        selected: true,
                                        onTap: () => setState(
                                          () => selection.remove(item),
                                        ),
                                      ),
                                  ],
                                ),
                                const Divider(color: Color(0xff46515a)),
                              ],
                              SizedBox(
                                height: task.type == _TaskType.phrase ? 35 : 80,
                              ),
                              if (task.type == _TaskType.writing)
                                TextField(
                                  controller: written,
                                  readOnly: correct != null,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => check(),
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    color: switch (correct) {
                                      true => _green,
                                      false => _red,
                                      null => Colors.white,
                                    },
                                    fontFamily: glinaFont,
                                    fontSize: 22,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Введи перевод',
                                    hintStyle: TextStyle(
                                      color: Color(0xffaeb9c1),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xff46515a),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: entryAccent,
                                      ),
                                    ),
                                  ),
                                )
                              else if (task.type == _TaskType.phrase)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < task.options.length;
                                      i++
                                    )
                                      if (!selection.contains(i))
                                        option(
                                          task.options[i],
                                          selected: false,
                                          onTap: () =>
                                              setState(() => selection.add(i)),
                                        ),
                                  ],
                                )
                              else
                                for (var i = 0; i < task.options.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: option(
                                      task.options[i],
                                      selected: selection.contains(i),
                                      onTap: () => setState(() {
                                        selection.clear();
                                        selection.add(i);
                                      }),
                                    ),
                                  ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (correct case final success?)
              feedbackPanel(context, task, success)
            else
              SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 402),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: complete
                          ? actionButton(
                              'К маршруту',
                              entryAccent,
                              () => Navigator.pop(context),
                            )
                          : actionButton(
                              'Проверить',
                              entryAccent,
                              ready ? check : null,
                            ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
