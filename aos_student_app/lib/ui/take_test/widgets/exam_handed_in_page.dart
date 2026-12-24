// AOS26: the exam is handed in (C-5). No marks: they come for everyone at once.

import 'package:material_ui/material_ui.dart';

import '../../core/ui/circle_icon.dart';
import '../view_models/sitting_rules.dart';
import 'outcome_page.dart';

class ExamHandedInPage extends StatelessWidget {
  const ExamHandedInPage({super.key, required this.title});

  /// The Competition's name.
  final String title;

  @override
  Widget build(BuildContext context) => OutcomePage(
    title: title,
    button: FilledButton(
      key: const Key('exam-done'),
      onPressed: () => Navigator.pop(context),
      child: const Text('Done'),
    ),
    icon: const CircleIcon(Icons.check),
    headline: 'Exam handed in',
    words: SittingRules.resultsLater,
  );
}
