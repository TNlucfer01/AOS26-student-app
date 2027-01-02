// AOS26: every question of a finished test with the student's answer, and the
// right answers once the test has ended for everyone (T-12, T-14).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/test_review.dart';
import '../../../domain/models/wire.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/loaded_view.dart';
import '../../core/ui/pill.dart';
import '../view_models/every_question_viewmodel.dart';

class EveryQuestionScreen extends StatefulWidget {
  const EveryQuestionScreen({super.key, required this.viewModel});

  final EveryQuestionViewModel viewModel;

  @override
  State<EveryQuestionScreen> createState() => _EveryQuestionScreenState();
}

class _EveryQuestionScreenState extends State<EveryQuestionScreen> {
  late final AppLifecycleListener _lifecycle;
  EveryQuestionViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    // Coming back to the app: the right answers may be there now.
    _lifecycle = AppLifecycleListener(onResume: viewModel.load.execute);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text(viewModel.name)),
      body: LoadedView(
        viewModel: viewModel,
        edgeToEdge: true,
        mayDiffer: viewModel.value?.answersOpen ?? false
            ? null
            : 'The right answers may be here now.',
        safe: 'Your marks are safe.',
        builder: (review) => [
          if (!review.answersOpen) _AnswersLater(review.answersExpectedAt),
          _Chips(viewModel: viewModel),
          if (viewModel.questions.isEmpty) _Nothing(viewModel),
          for (final question in viewModel.questions) _QuestionRow(question),
        ],
      ),
    ),
  );
}

/// When the right answers will show (T-12).
class _AnswersLater extends StatelessWidget {
  const _AnswersLater(this.expectedAt);

  final DateTime? expectedAt;

  @override
  Widget build(BuildContext context) {
    final at = expectedAt;
    final when = at == null
        ? ''
        : ', soon after ${formatTime(at)} '
              '${isToday(at) ? 'today' : 'on ${formatDayMonth(at)}'}';
    return Container(
      color: AppColors.bgBrandSubtle,
      padding: const EdgeInsets.all(AppSizes.space4),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: AppColors.textBrandStrong),
          const SizedBox(width: AppSizes.space3),
          Expanded(
            child: Text(
              'Right answers show here when everyone has finished$when.',
              style: AppText.label.copyWith(color: AppColors.textBrandStrong),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.viewModel});

  final EveryQuestionViewModel viewModel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.space3),
    child: Wrap(
      spacing: AppSizes.space2,
      runSpacing: AppSizes.space2,
      children: [
        for (final (only, words) in const [
          (null, 'All'),
          (QuestionResult.wrong, 'Wrong'),
          (QuestionResult.skipped, 'Skipped'),
        ])
          ChoiceChip(
            key: Key('show-${words.toLowerCase()}'),
            label: Text('$words (${viewModel.count(only)})'),
            selected: viewModel.only == only,
            onSelected: (_) => viewModel.show(only),
          ),
      ],
    ),
  );
}

class _Nothing extends StatelessWidget {
  const _Nothing(this.viewModel);

  final EveryQuestionViewModel viewModel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.space6),
    child: Text(
      viewModel.count(null) == 0
          ? 'The sums of this test were not kept.' // sent before the server kept them
          : viewModel.only == QuestionResult.wrong
          ? 'Nothing wrong. Every sum you answered is right.'
          : 'Nothing skipped. You answered every sum.',
      style: AppText.secondary,
      textAlign: TextAlign.center,
    ),
  );
}

class _QuestionRow extends StatelessWidget {
  _QuestionRow(this.question) : super(key: Key('question-${question.number}'));

  final ReviewedQuestion question;

  @override
  Widget build(BuildContext context) {
    final ReviewedQuestion(:number, :sum, :answerGiven, :result, :rightAnswer) = question;
    final wrong = result == QuestionResult.wrong;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.space4),
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: AppSizes.space8),
              child: Text(
                '$number ',
                style: AppText.secondary.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              // The right answer goes under the sum when there is no room.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSizes.space2,
                runSpacing: AppSizes.space1,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sum, style: AppText.label),
                      const SizedBox(height: AppSizes.space1),
                      Text(
                        answerGiven == null ? 'Skipped' : 'You wrote ${formatNumber(answerGiven)}',
                        style: wrong
                            ? AppText.secondary.copyWith(color: AppColors.textDanger)
                            : AppText.secondary,
                      ),
                    ],
                  ),
                  // A right one is what the student wrote.
                  if (rightAnswer != null && result != QuestionResult.right)
                    Pill('Right answer: ${formatNumber(rightAnswer)}', tone: PillTone.success),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.space3),
            switch (result) {
              QuestionResult.right => const Icon(
                Icons.check,
                color: AppColors.textSuccess,
                semanticLabel: 'right',
              ),
              QuestionResult.wrong => const Icon(
                Icons.close,
                color: AppColors.textDanger,
                semanticLabel: 'wrong',
              ),
              QuestionResult.skipped => const Icon(
                Icons.remove,
                color: AppColors.textSecondary,
                semanticLabel: 'skipped',
              ),
              QuestionResult.unknown => const Icon(
                Icons.system_update,
                color: AppColors.textSecondary,
                semanticLabel: updateTheApp,
              ),
            },
          ],
        ),
      ),
    );
  }
}
