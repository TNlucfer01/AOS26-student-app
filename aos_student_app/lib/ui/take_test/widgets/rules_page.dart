// AOS26: the page before a test (T-3): how many questions, the minutes, when
// it ends, and the rules. The timer starts with Start test, not before.

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/command_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/command_button.dart';
import '../../core/ui/page_with_button.dart';
import '../../core/ui/rule_row.dart';
import '../view_models/take_test_viewmodel.dart';

class RulesPage extends StatelessWidget {
  const RulesPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final test = viewModel.test;
    return PageWithButton(
      title: viewModel.title,
      error: viewModel.start.errorMessage,
      button: CommandButton(
        buttonKey: const Key('start-test'),
        label: 'Start test',
        busy: viewModel.start.running,
        onPressed: viewModel.start.execute,
        settles: true,
      ),
      children: [
        if (test != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Fact('${test.questionCount}', 'sums')),
                const SizedBox(width: AppSizes.space2),
                Expanded(child: _Fact('${test.minutes}', 'min', say: 'minutes')),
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
        ...takingRules,
        RuleRow(
          Icons.wifi_off_outlined,
          'If the internet stops, keep going. ${viewModel.rules.sendInTime}',
        ),
        const RuleRow(Icons.check, 'You see your marks as soon as you submit.'),
      ],
    );
  }

  Widget _ends(DateTime endsAt) {
    return isToday(endsAt)
        ? _Fact(formatTime(endsAt), 'ends today')
        : _Fact(formatDayMonth(endsAt), 'ends at ${formatTime(endsAt)}');
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.number, this.words, {this.say});

  final String number;
  final String words;

  /// The same for a screen reader, when [words] is cut short.
  final String? say;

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
          Text(words, semanticsLabel: say, style: AppText.secondary, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
