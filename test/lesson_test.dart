import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:udmurt_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Shows a drink hint and checks four picture choices', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(425, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(UdmurtApp(preferences: preferences));

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.text('ПЕЛЬНЯШКА'), findsOneWidget);
    expect(find.text('Начать'), findsNothing);
    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byKey(const ValueKey(true)), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byKey(const ValueKey(false)), findsOneWidget);
    await tester.pumpAndSettle();
    await tap(find.text('Начать'));
    expect(find.text('ПЕРВЫЕ ШАГИ'), findsOneWidget);
    expect(find.byKey(const ValueKey('locked-lesson')), findsNWidgets(2));

    void expectProgress(int count) {
      for (var sector = 1; sector <= 4; sector++) {
        final arc = tester.widget<SvgPicture>(
          find.byKey(ValueKey('progress-sector-$sector')),
        );
        expect(
          arc.colorFilter,
          ColorFilter.mode(
            sector <= count ? const Color(0xfff3d29e) : const Color(0xffd9d9d9),
            BlendMode.srcIn,
          ),
        );
      }
    }

    expectProgress(0);
    await tap(find.byKey(const ValueKey('Урок 1')));
    final wrong = find.widgetWithText(OutlinedButton, 'Спасибо!');
    await tap(wrong);
    await tester.tap(find.text('Проверить'));
    await tester.pump();
    final panel = find.byKey(const ValueKey('answer-feedback'));
    final initialHeight = tester.getSize(panel).height;
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, greaterThan(initialHeight));
    expect(tester.getTopLeft(panel).dx, 0);
    expect(tester.getBottomRight(panel), const Offset(425, 844));
    expect(find.text('Неверно'), findsOneWidget);
    expect(find.text('Правильный ответ'), findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.text('Привет!')),
      findsOneWidget,
    );
    expect(
      tester.widget<OutlinedButton>(wrong).style!.foregroundColor!.resolve({
        WidgetState.disabled,
      }),
      const Color(0xffdb4949),
    );
    await tap(find.text('Понятно'));
    final right = find.widgetWithText(OutlinedButton, 'Спасибо!');
    await tap(right);
    await tap(find.text('Проверить'));
    expect(find.text('Потрясающе!'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(right).style!.foregroundColor!.resolve({
        WidgetState.disabled,
      }),
      const Color(0xff7cba34),
    );
    await tap(find.text('Далее'));
    Future<void> answerWithChoices(List<String> choices) async {
      for (final choice in choices) {
        await tap(find.widgetWithText(OutlinedButton, choice));
      }
      await tap(find.text('Проверить'));
      expect(find.text('Потрясающе!'), findsOneWidget);
      await tap(find.text('Далее'));
    }

    await answerWithChoices(['Ӟечбур!']);
    await answerWithChoices(['Ӟечбур!', 'Привет', 'Тау', 'Спасибо']);
    await answerWithChoices(['Хорошо']);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is SvgPicture && widget.semanticsLabel == 'Ӟеч луы!',
      ),
      findsOneWidget,
    );
    await answerWithChoices(['До свидания!']);
    await answerWithChoices(['Умой', 'Тау']);
    await answerWithChoices(['Ӟечбур!']);
    expect(find.text('Напиши перевод'), findsOneWidget);
    expect(find.text('СПАСИБО!'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Проверить'))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), 'тау!');
    await tester.pump();
    await tap(find.text('Проверить'));
    expect(find.text('Потрясающе!'), findsOneWidget);
    await tap(find.text('Далее'));
    expect(find.text('Соедини все пары'), findsOneWidget);
    await answerWithChoices([
      'Ӟечбур!',
      'Привет!',
      'Тау!',
      'Спасибо!',
      'Умой',
      'Хорошо',
      'Ӟеч луы!',
      'До свидания!',
    ]);
    await tap(find.widgetWithText(OutlinedButton, 'Привет!'));
    await tap(find.text('Проверить'));
    await tap(find.text('Далее'));
    await tap(find.text('К маршруту'));
    expectProgress(1);
    expect(preferences.getInt('completedLessons'), 4);
    final drinks = find.byKey(const ValueKey('Напитки'));
    InkWell drinksButton() => tester.widget<InkWell>(
      find.descendant(of: drinks, matching: find.byType(InkWell)),
    );
    expect(drinksButton().onTap, isNull);

    Future<void> reopenCourse(int completed) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await preferences.setInt('completedLessons', completed);
      await tester.pumpWidget(UdmurtApp(preferences: preferences));
      await tester.pumpAndSettle();
      await tap(find.text('Начать'));
    }

    await reopenCourse(28);
    expectProgress(3);
    expect(drinksButton().onTap, isNull);
    await reopenCourse(60);
    expectProgress(4);
    expect(drinksButton().onTap, isNotNull);
    await tap(find.byKey(const ValueKey('Напитки')));
    expect(find.text('Выбери картинку'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(4));
    for (final exercise in drinkExercises) {
      final prompt = find.widgetWithText(TextButton, exercise.prompt);
      await tap(prompt);
      expect(find.text('Перевод: ${exercise.answers.first}'), findsOneWidget);
      await tap(prompt);
      expect(find.text('Перевод: ${exercise.answers.first}'), findsNothing);
      await tap(find.widgetWithText(OutlinedButton, exercise.answers.first));
      await tap(find.text('Проверить'));
      expect(find.text('Верно!'), findsOneWidget);
      await tap(find.text('Далее'));
    }
    expect(find.text('Урок пройден!'), findsOneWidget);
    await tap(find.text('К маршруту'));
    expect(find.byKey(const ValueKey('locked-lesson')), findsNothing);
    expectProgress(4);
    expect(preferences.getInt('completedLessons'), 61);
    await tap(find.byKey(const ValueKey('course-sections')));
    await tap(find.text('Прогресс'));
    await tap(find.text('Изменить дневную цель'));
    await tap(find.text('10 минут в день'));
    await tap(find.byKey(const ValueKey('setup-continue')));
    expect(preferences.getInt('dailyGoal'), 10);
  });

  testWidgets('Finishes the lesson after retrying missed exercises', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({
      'dailyGoal': 5,
      'completedLessons': 61,
    });
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(UdmurtApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('Приветствие и знакомство')));
    await tester.pumpAndSettle();

    Future<void> tapText(String label) async {
      final button = find.text(label).last;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Future<void> submit(Exercise exercise, String response) async {
      if (exercise.tiles == null) {
        final field = find.byType(TextField);
        await tester.ensureVisible(field);
        await tester.enterText(field, response);
        await tester.pumpAndSettle();
      } else {
        for (final word in normalize(response).split(' ')) {
          await tapText(
            exercise.tiles!.firstWhere((tile) => normalize(tile) == word),
          );
        }
      }
      await tapText('Проверить');
    }

    await submit(exercises.first, 'тау');
    expect(find.text('Подходящий перевод — ӟечбуресь'), findsOneWidget);
    await tapText('Далее');
    for (final exercise in exercises.skip(1)) {
      final response = exercise.prompt == 'Как твои дела?'
          ? 'КЫЗЬЫ УЖЪЁСЫД'
          : exercise.answers.first;
      await submit(exercise, response);
      expect(find.text('Верно!'), findsOneWidget, reason: exercise.prompt);
      await tapText('Далее');
    }

    expect(find.text('Работа над ошибками · 1 из 1'), findsOneWidget);
    await submit(exercises.first, exercises.first.answers.first);
    await tapText('Далее');
    expect(find.text('Урок пройден!'), findsOneWidget);
  });
}
