import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/models/quiz_question.dart';
import 'package:travel_explorer/providers/quiz_provider.dart';

import 'helpers.dart';

/// 6 countries in Africa + 6 in Europe.
final pool = <Country>[
  for (var i = 0; i < 6; i++) country('A$i', 'Africa'),
  for (var i = 0; i < 6; i++) country('E$i', 'Europe'),
];

QuizProvider make() => QuizProvider(random: Random(7));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('builds 10 questions with 4 different options including the answer', () {
    final quiz = make()..start(pool);

    expect(quiz.questions.length, 10);
    for (final q in quiz.questions) {
      expect(q.options.length, 4);
      expect(q.options.map((c) => c.code).toSet().length, 4);
      expect(q.options.map((c) => c.code), contains(q.answer.code));
    }
  });

  test('hard mode: every wrong answer comes from the same region', () {
    final quiz = make()
      ..setDifficulty(QuizDifficulty.hard)
      ..start(pool);

    for (final q in quiz.questions) {
      expect(q.options.every((c) => c.region == q.answer.region), true);
    }
  });

  test('score and streak', () {
    final quiz = make()..start(pool);

    quiz.pick(quiz.current!.answer); // right
    expect(quiz.score, 1);
    expect(quiz.streak, 1);

    // a second tap on the same question is ignored
    final other = quiz.current!.options.firstWhere(
        (c) => c.code != quiz.current!.answer.code);
    quiz.pick(other);
    expect(quiz.score, 1);
  });

  test('a wrong answer resets the streak but keeps the best streak', () async {
    final quiz = make()..start(pool);

    quiz.pick(quiz.current!.answer);
    await quiz.next();
    quiz.pick(quiz.current!.answer);
    await quiz.next();
    expect(quiz.streak, 2);

    final wrong = quiz.current!.options
        .firstWhere((c) => c.code != quiz.current!.answer.code);
    quiz.pick(wrong);

    expect(quiz.streak, 0);
    expect(quiz.bestStreak, 2);
    expect(quiz.score, 2);
  });

  test('next() does nothing before the question is answered', () async {
    final quiz = make()..start(pool);
    await quiz.next();
    expect(quiz.index, 0);
  });

  test('a perfect game finishes and the best score is saved', () async {
    final quiz = make()..start(pool);

    while (quiz.running) {
      quiz.pick(quiz.current!.answer);
      await quiz.next();
    }

    expect(quiz.finished, true);
    expect(quiz.score, 10);
    expect(quiz.bestScore, 10);

    final reopened = make();
    await reopened.loadBest();
    expect(reopened.bestScore, 10);
  });

  test('capital quiz ignores countries without a capital', () {
    final quiz = make()..setKind(QuizKind.capital);
    final tiny = [
      country('A', 'Africa', capital: 'One'),
      country('B', 'Africa', capital: 'Two'),
      country('C', 'Africa', capital: 'Three'),
    ];

    expect(quiz.canStart(tiny), false); // only 3, 4 are needed
    expect(quiz.canStart([...tiny, country('D', 'Africa', capital: 'Four')]),
        true);
  });

  test('the settings cannot change during a game', () {
    final quiz = make()..start(pool);
    quiz.setKind(QuizKind.capital);
    expect(quiz.kind, QuizKind.flag);
  });

  test('reset goes back to the setup screen', () {
    final quiz = make()..start(pool);
    quiz.reset();
    expect(quiz.running, false);
    expect(quiz.finished, false);
  });
}
