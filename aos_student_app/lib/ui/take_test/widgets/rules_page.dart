// AOS26: the page before a test (T-3): how many questions, the minutes, when
// it ends, and the rules. The timer starts with Start test, not before.

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import 'page_with_button.dart';

class RulesPage extends StatelessWidget {
  const RulesPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final test = viewModel.test;
    return PageWithButton(
      title: test?.name ?? 'Test',
      error: viewModel.start.errorMessage,
      button: FilledButton(
        key: const Key('start-test'),
        onPressed: viewModel.start.running ? null : viewModel.start.execute,
        child: BusyLabel(busy: viewModel.start.running, label: 'Start test'),
      ),
      children: [
        if (test != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Fact('${test.questionCount}', 'questions')),
                const SizedBox(width: AppSizes.space2),
                Expanded(child: _Fact('${test.minutes}', 'minutes')),
                if (test.endsAt case final endsAt?) ...[
                  const SizedBox(width: AppSizes.space2),
                  Expanded(child: _ends(endsAt)),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSizes.space6),
        const Text('How it works', style: AppText.heading),
        const SizedBox(height: AppSizes.space4),
        const _Rule(
          Icons.assignment_outlined,
          'One sum at a time. Type the answer, then press Save & next.',
        ),
        const _Rule(
          Icons.chevron_right,
          'Too hard? Press Skip. Press Skipped at the top to come back to it.',
        ),
        const _Rule(Icons.schedule, 'The timer keeps running, even if you close the app.'),
        const _Rule(
          Icons.wifi_off_outlined,
          'If the internet stops, keep going. Get back online within 10 minutes after the time '
          'ends, so your answers count.',
        ),
        const _Rule(Icons.check, 'You see your marks as soon as you hand in.'),
      ],
    );
  }

  Widget _ends(DateTime endsAt) {
    final (:clock, :half) = timeParts(endsAt);
    return isSameDay(endsAt, DateTime.now())
        ? _Fact(clock, '$half, ends')
        : _Fact(formatDayMonth(endsAt), '${formatTime(endsAt)}, ends');
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.number, this.words);

  final String number;
  final String words;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.space4, horizontal: AppSizes.space1),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(number, style: AppText.title.copyWith(color: AppColors.textBrand)),
          ),
          Text(words, style: AppText.secondary, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.words);

  final IconData icon;
  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.textBrand),
        const SizedBox(width: AppSizes.space3),
        Expanded(child: Text(words, style: AppText.body)),
      ],
    ),
  );
}
