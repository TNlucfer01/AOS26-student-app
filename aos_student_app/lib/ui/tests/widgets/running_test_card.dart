// AOS26: a test the student is inside (H-2): the time left, where they stopped
// and Continue test.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/countdown.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';
import '../../core/ui/time_left.dart';
import '../../core/ui/title_row.dart';
import '../view_models/tests_viewmodel.dart';
import 'test_cards.dart';

class RunningTestCard extends StatefulWidget {
  const RunningTestCard(this.test, {super.key, required this.viewModel});

  final TestToTake test;
  final TestsViewModel viewModel;

  @override
  State<RunningTestCard> createState() => _RunningTestCardState();
}

class _RunningTestCardState extends State<RunningTestCard> {
  late Countdown _countdown = _start();

  /// Only draws the seconds. At 0 the list loads again by itself, and the marks
  /// take this card's place.
  Countdown _start() => Countdown(
    widget.test.secondsLeft!,
    since: widget.viewModel.loadedAt,
    onTick: () => setState(() {}),
    onEnd: () {},
  );

  @override
  void didUpdateWidget(RunningTestCard old) {
    super.didUpdateWidget(old);
    if (widget.test == old.test) return;
    // The server answered again, with new seconds.
    _countdown.stop();
    _countdown = _start();
  }

  @override
  void dispose() {
    _countdown.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final test = widget.test;
    final secondsLeft = _countdown.secondsLeft;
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
            _ when widget.viewModel.answersWait(test) =>
              'Your answers are saved on this phone. ${widget.viewModel.waitingWords(test)}',
            _ when secondsLeft == 0 => 'The time is up. Every answer you saved counts.',
            null => 'You went through all ${test.questionCount} questions. Your answers are saved.',
            final next =>
              'You stopped at question $next of ${test.questionCount}. Your answers are saved.',
          }, style: AppText.body),
          const SizedBox(height: AppSizes.space4),
          FilledButton(
            key: Key('continue-test-${test.id}'),
            onPressed: canOpen ? () => openTest(context, test) : null,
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

/// Handed in: it is still on this phone, or the list is older than the hand-in.
class HandedInTestCard extends StatelessWidget {
  const HandedInTestCard(this.test, {super.key, required this.viewModel});

  final TestToTake test;
  final TestsViewModel viewModel;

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
        Text(
          viewModel.whatNow(test) == WhatNow.handInWaits
              ? 'Your answers are saved on this phone. ${viewModel.waitingWords(test)}'
              : 'Your marks show here soon.',
          style: AppText.body,
        ),
      ],
    ),
  );
}
