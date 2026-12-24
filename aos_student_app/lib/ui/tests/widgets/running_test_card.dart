// AOS26: a test the student is inside (H-2): the time left, where they stopped
// and Continue test.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';
import '../../core/ui/time_left.dart';
import '../../core/ui/title_row.dart';
import '../view_models/tests_viewmodel.dart';
import 'test_cards.dart';

const _savedHere =
    'Your answers are saved on this phone. They will be sent when the internet is back.';

class RunningTestCard extends StatefulWidget {
  const RunningTestCard(this.test, {super.key, required this.viewModel});

  final TestToTake test;
  final TestsViewModel viewModel;

  @override
  State<RunningTestCard> createState() => _RunningTestCardState();
}

class _RunningTestCardState extends State<RunningTestCard> {
  late final Timer _timer;

  /// The test whose end was already told to the server, so it asks only once
  /// for each answer it gets.
  TestToTake? _askedFor;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    setState(() {});
    if (widget.viewModel.secondsLeftOf(widget.test) > 0 || _askedFor == widget.test) return;
    // Time is up: the server hands it in, and the marks take this card's place.
    _askedFor = widget.test;
    widget.viewModel.load.execute();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final test = widget.test;
    final secondsLeft = widget.viewModel.secondsLeftOf(test);
    final canOpen = widget.viewModel.whatNow(test).canOpen;
    return AppCard(
      color: AppColors.bgWarningSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleRow(
            title: Text(test.name, style: AppText.title),
            end: TimeLeft(secondsLeft, words: ' left', colour: AppColors.textWarningStrong),
          ),
          const SizedBox(height: AppSizes.space2),
          Text(switch (test.nextQuestion) {
            _ when widget.viewModel.hasUnsent(test) => _savedHere,
            _ when secondsLeft == 0 => 'The time is up. Every answer you saved counts.',
            null => 'You went through all ${test.questionCount} questions. Your answers are saved.',
            final next =>
              'You stopped at question $next of ${test.questionCount}. Your answers are saved.',
          }, style: AppText.body),
          const SizedBox(height: AppSizes.space4),
          FilledButton(
            key: Key('continue-test-${test.id}'),
            onPressed: canOpen ? () => openTest(context, widget.viewModel, test) : null,
            child: Text(
              !canOpen
                  ? "Continue when you're online"
                  : secondsLeft == 0
                  ? 'See my marks'
                  : 'Continue test',
            ),
          ),
        ],
      ),
    );
  }
}

/// Handed in without internet: it is sent by itself later.
class HandedInTestCard extends StatelessWidget {
  const HandedInTestCard(this.test, {super.key});

  final TestToTake test;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.bgWarningSubtle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TitleRow(
          title: Text(test.name, style: AppText.title),
          end: const Pill('Handed in'),
        ),
        const SizedBox(height: AppSizes.space2),
        const Text(_savedHere, style: AppText.body),
      ],
    ),
  );
}
