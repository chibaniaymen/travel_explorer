import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/quiz_question.dart';

/// The travel quiz: guess the country from its flag or its capital.
/// The game logic lives here (not in the screen) so it can be unit tested
/// with a seeded [Random].
class QuizProvider extends ChangeNotifier {
  QuizProvider({Random? random}) : _random = random ?? Random();

  static const optionsPerQuestion = 4;

  final Random _random;

  QuizKind kind = QuizKind.flag;
  QuizDifficulty difficulty = QuizDifficulty.easy;

  List<QuizQuestion> questions = [];
  int index = 0;
  int score = 0;
  int streak = 0;
  int bestStreak = 0;
  Country? picked; // the answer chosen for the current question

  final Map<String, int> _best = {};

  String get _bestKey => 'quiz_best_${kind.name}_${difficulty.name}';

  int get bestScore => _best[_bestKey] ?? 0;
  bool get answered => picked != null;
  bool get finished => questions.isNotEmpty && index >= questions.length;
  bool get running => questions.isNotEmpty && !finished;
  QuizQuestion? get current => running ? questions[index] : null;

  /// Enough countries to build a question with 4 options.
  bool canStart(List<Country> pool) =>
      _eligible(pool).length >= optionsPerQuestion;

  Future<void> loadBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in QuizKind.values) {
        for (final d in QuizDifficulty.values) {
          final key = 'quiz_best_${k.name}_${d.name}';
          _best[key] = prefs.getInt(key) ?? 0;
        }
      }
    } catch (_) {
      // no saved best scores: start from 0
    }
    notifyListeners();
  }

  void setKind(QuizKind value) {
    if (running) return;
    kind = value;
    notifyListeners();
  }

  void setDifficulty(QuizDifficulty value) {
    if (running) return;
    difficulty = value;
    notifyListeners();
  }

  /// Countries that can be used for the current kind of quiz.
  List<Country> _eligible(List<Country> pool) => pool
      .where((c) => kind == QuizKind.capital ? c.capital != null : true)
      .toList();

  void start(List<Country> pool, {int rounds = 10}) {
    final eligible = _eligible(pool);
    if (eligible.length < optionsPerQuestion) return;

    final answers = List<Country>.from(eligible)..shuffle(_random);
    final built = <QuizQuestion>[];

    for (final answer in answers.take(min(rounds, answers.length))) {
      built.add(QuizQuestion(
        kind: kind,
        answer: answer,
        options: _optionsFor(answer, eligible),
      ));
    }

    questions = built;
    index = 0;
    score = 0;
    streak = 0;
    bestStreak = 0;
    picked = null;
    notifyListeners();
  }

  /// The answer + 3 wrong options, shuffled.
  /// Hard: the wrong options come from the same region when possible.
  List<Country> _optionsFor(Country answer, List<Country> eligible) {
    final others = eligible.where((c) => c.code != answer.code);
    var candidates = others.toList();

    if (difficulty == QuizDifficulty.hard) {
      final sameRegion =
          others.where((c) => c.region == answer.region).toList();
      if (sameRegion.length >= optionsPerQuestion - 1) candidates = sameRegion;
    }

    candidates.shuffle(_random);
    final options = <Country>[answer];
    for (final c in candidates) {
      if (options.length == optionsPerQuestion) break;
      // two countries with the same capital would be ambiguous
      final clash =
          kind == QuizKind.capital && options.any((o) => o.capital == c.capital);
      if (!clash) options.add(c);
    }
    options.shuffle(_random);
    return options;
  }

  /// The player picks an option. Ignored once the question is answered.
  void pick(Country choice) {
    final question = current;
    if (question == null || answered) return;

    picked = choice;
    if (choice.code == question.answer.code) {
      score++;
      streak++;
      if (streak > bestStreak) bestStreak = streak;
    } else {
      streak = 0;
    }
    notifyListeners();
  }

  /// Next question, or the end of the game.
  Future<void> next() async {
    if (!running || !answered) return;
    index++;
    picked = null;

    if (finished && score > bestScore) {
      _best[_bestKey] = score;
      notifyListeners();
      await _saveBest();
      return;
    }
    notifyListeners();
  }

  /// Back to the setup screen.
  void reset() {
    questions = [];
    index = 0;
    score = 0;
    streak = 0;
    bestStreak = 0;
    picked = null;
    notifyListeners();
  }

  Future<void> _saveBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestKey, _best[_bestKey] ?? 0);
    } catch (_) {
      // the best score stays in memory until the app is closed
    }
  }
}
