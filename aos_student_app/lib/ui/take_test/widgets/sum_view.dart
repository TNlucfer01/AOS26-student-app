// AOS26: a sum in big numbers. Add and subtract is a column, like on paper;
// multiply and divide is one line. A long one shrinks until it fits.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/running_test.dart';
import '../../../domain/models/wire.dart';
import '../../core/themes/app_theme.dart';

class SumView extends StatelessWidget {
  const SumView(this.question, {super.key});

  final Question question;

  @override
  Widget build(BuildContext context) {
    final numbers = question.numbers;
    return Semantics(
      label: _spoken(numbers),
      excludeSemantics: true,
      child: FittedBox(
        key: const Key('sum'),
        fit: BoxFit.scaleDown,
        child: switch (question.type) {
          QuestionType.addSub => Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [for (final row in _column(numbers)) Text(row, style: AppText.sumColumn)],
          ),
          QuestionType.multiply => Text('${numbers[0]} × ${numbers[1]}', style: AppText.huge),
          QuestionType.divide => Text('${numbers[0]} ÷ ${numbers[1]}', style: AppText.huge),
          QuestionType.unknown => const Text(updateTheApp, style: AppText.heading),
        },
      ),
    );
  }

  /// All rows get as many decimals as the longest, so the points line up.
  List<String> _column(List<num> numbers) {
    final decimals = numbers
        .map((n) => n == n.roundToDouble() ? 0 : '$n'.split('.').last.length)
        .reduce((a, b) => a > b ? a : b);
    return [for (final n in numbers) n.toStringAsFixed(decimals).replaceFirst('-', '\u2212')];
  }

  String _spoken(List<num> numbers) => switch (question.type) {
    QuestionType.addSub => [
      '${numbers.first}',
      for (final n in numbers.skip(1)) n < 0 ? 'minus ${-n}' : 'plus $n',
    ].join(', '),
    QuestionType.multiply => '${numbers[0]} times ${numbers[1]}',
    QuestionType.divide => '${numbers[0]} divided by ${numbers[1]}',
    QuestionType.unknown => updateTheApp,
  };
}
