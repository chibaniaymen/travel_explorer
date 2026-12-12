import 'country.dart';

enum QuizKind { flag, capital }

/// Easy: random wrong answers. Hard: wrong answers from the same region.
enum QuizDifficulty { easy, hard }

class QuizQuestion {
  const QuizQuestion({
    required this.kind,
    required this.answer,
    required this.options,
  });

  final QuizKind kind;
  final Country answer;
  final List<Country> options; // includes the answer, already shuffled
}
