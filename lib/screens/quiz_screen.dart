import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/quiz_question.dart';
import '../providers/countries_provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/flag_image.dart';

/// Travel quiz: guess the country from its flag or its capital.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final countries = context.watch<CountriesProvider>();

    final Widget body;
    if (countries.status != Status.done) {
      body = Center(
        child: Text(countries.status == Status.loading
            ? 'The countries are loading...'
            : 'The quiz needs the countries list.'),
      );
    } else if (quiz.finished) {
      body = _Result(quiz: quiz, pool: countries.countries);
    } else if (quiz.running) {
      body = _Question(quiz: quiz);
    } else {
      body = _Setup(quiz: quiz, pool: countries.countries);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel quiz'),
        actions: [
          if (quiz.running || quiz.finished)
            IconButton(
              tooltip: 'Quit',
              icon: const Icon(Icons.close),
              onPressed: () => context.read<QuizProvider>().reset(),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _Setup extends StatelessWidget {
  const _Setup({required this.quiz, required this.pool});

  final QuizProvider quiz;
  final List<Country> pool;

  @override
  Widget build(BuildContext context) {
    final read = context.read<QuizProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('10 questions. Build a streak and beat your best score.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 24),
        Text('Guess from', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<QuizKind>(
          segments: const [
            ButtonSegment(
                value: QuizKind.flag, label: Text('Flags'), icon: Icon(Icons.flag)),
            ButtonSegment(
                value: QuizKind.capital,
                label: Text('Capitals'),
                icon: Icon(Icons.location_city)),
          ],
          selected: {quiz.kind},
          onSelectionChanged: (s) => read.setKind(s.first),
        ),
        const SizedBox(height: 24),
        Text('Difficulty', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<QuizDifficulty>(
          segments: const [
            ButtonSegment(value: QuizDifficulty.easy, label: Text('Easy')),
            ButtonSegment(value: QuizDifficulty.hard, label: Text('Hard')),
          ],
          selected: {quiz.difficulty},
          onSelectionChanged: (s) => read.setDifficulty(s.first),
        ),
        const SizedBox(height: 8),
        Text(
          quiz.difficulty == QuizDifficulty.hard
              ? 'Hard: the wrong answers come from the same region.'
              : 'Easy: the wrong answers are random.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        Text('Best score: ${quiz.bestScore} / 10'),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: quiz.canStart(pool) ? () => read.start(pool) : null,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start'),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.quiz});

  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final question = quiz.current!;
    final answer = question.answer;
    final picked = quiz.picked;
    final scheme = Theme.of(context).colorScheme;
    final isLast = quiz.index == quiz.questions.length - 1;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LinearProgressIndicator(value: quiz.index / quiz.questions.length),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('Question ${quiz.index + 1} / ${quiz.questions.length}'),
            const Spacer(),
            Chip(
              avatar: const Icon(Icons.star, size: 16),
              label: Text('${quiz.score}'),
            ),
            const SizedBox(width: 8),
            Chip(
              avatar: const Icon(Icons.local_fire_department, size: 16),
              label: Text('${quiz.streak}'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (question.kind == QuizKind.flag) ...[
          Text('Which country has this flag?',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 3 / 2,
                  child: FlagImage(url: answer.flagUrl, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ] else ...[
          Text('${answer.capital} is the capital of...',
              style: Theme.of(context).textTheme.titleLarge),
        ],
        const SizedBox(height: 16),
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                disabledForegroundColor: scheme.onSurface,
                backgroundColor: picked == null
                    ? null
                    : option.code == answer.code
                        ? Colors.green.withAlpha(70)
                        : option.code == picked.code
                            ? Colors.red.withAlpha(70)
                            : null,
              ),
              onPressed: quiz.answered
                  ? null
                  : () => context.read<QuizProvider>().pick(option),
              child: Text(option.name),
            ),
          ),
        if (picked != null) ...[
          const SizedBox(height: 8),
          Text(
            picked.code == answer.code
                ? 'Correct!'
                : 'Not quite: it was ${answer.name}.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<QuizProvider>().next(),
            child: Text(isLast ? 'Finish' : 'Next'),
          ),
        ],
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.quiz, required this.pool});

  final QuizProvider quiz;
  final List<Country> pool;

  String get _message {
    final ratio = quiz.score / quiz.questions.length;
    if (ratio == 1) return 'Perfect! A true globetrotter.';
    if (ratio >= 0.7) return 'Great trip!';
    if (ratio >= 0.4) return 'Not bad, keep exploring.';
    return 'Time to pack your atlas.';
  }

  @override
  Widget build(BuildContext context) {
    final read = context.read<QuizProvider>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${quiz.score} / ${quiz.questions.length}',
                style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(_message, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Text('Best streak: ${quiz.bestStreak}'),
            Text('Best score: ${quiz.bestScore} / 10'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => read.start(pool),
              icon: const Icon(Icons.replay),
              label: const Text('Play again'),
            ),
            TextButton(
              onPressed: read.reset,
              child: const Text('Change settings'),
            ),
          ],
        ),
      ),
    );
  }
}
