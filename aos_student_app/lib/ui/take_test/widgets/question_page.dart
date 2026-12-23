// AOS26: one sum with the number pad and the time left (T-4 to T-6).

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/bead.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import 'number_pad.dart';
import 'sum_view.dart';

class QuestionPage extends StatelessWidget {
  const QuestionPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final saving = viewModel.save.running;
    final typed = viewModel.typed;
    // A small phone: the sum gets the room of the progress line and the gaps.
    final short = MediaQuery.sizeOf(context).height < 700;
    // The sum, the pad and the button must all fit without scrolling, so very
    // large letters grow only a little here. The numbers are big already.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.space4,
              vertical: AppSizes.space2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${viewModel.questionNumber} of ${viewModel.questionCount}',
                        style: AppText.heading,
                      ),
                    ),
                    _TimeLeft(viewModel.secondsLeft),
                  ],
                ),
                if (!short) ...[
                  const SizedBox(height: AppSizes.space2),
                  ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size(double.infinity, 28),
                      painter: _ProgressPainter(viewModel.questionNumber / viewModel.questionCount),
                    ),
                  ),
                ],
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: short ? AppSizes.space1 : AppSizes.space3,
                    ),
                    child: Center(child: SumView(viewModel.question)),
                  ),
                ),
                if (viewModel.save.errorMessage case final message?) ...[
                  Semantics(liveRegion: true, child: Text(message, style: AppText.error)),
                  const SizedBox(height: AppSizes.space2),
                ],
                _AnswerBox(typed, height: short ? 48 : 64),
                const SizedBox(height: AppSizes.space3),
                NumberPad(
                  onKey: viewModel.press,
                  onBackspace: viewModel.backspace,
                  withPoint: viewModel.hasPointKey,
                ),
                const SizedBox(height: AppSizes.space3),
                FilledButton(
                  key: const Key('save-next'),
                  onPressed: saving || typed.isEmpty ? null : viewModel.save.execute,
                  child: BusyLabel(busy: saving, label: 'Save & next'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeLeft extends StatelessWidget {
  const _TimeLeft(this.seconds);

  final int seconds;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${seconds ~/ 60} minutes ${seconds % 60} seconds left',
    excludeSemantics: true,
    child: Container(
      key: const Key('time-left'),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgBrandMuted,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 20, color: AppColors.textBrandStrong),
          const SizedBox(width: AppSizes.space2),
          Text(
            formatMinutesSeconds(seconds),
            style: AppText.heading.copyWith(
              color: AppColors.textBrandStrong,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );
}

/// A line with a bead that moves right with each question.
class _ProgressPainter extends CustomPainter {
  const _ProgressPainter(this.done);

  /// 0 to 1.
  final double done;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final x = 11 + (size.width - 22) * done;
    final line = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.borderDefault;
    canvas.drawLine(Offset(2, y), Offset(size.width - 2, y), line);
    canvas.drawLine(Offset(2, y), Offset(x, y), line..color = AppColors.bgBrand);
    paintBead(canvas, Offset(x, y), AppColors.bgBrand);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.done != done;
}

class _AnswerBox extends StatelessWidget {
  const _AnswerBox(this.typed, {required this.height});

  final String typed;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Your answer',
    value: typed,
    liveRegion: true,
    excludeSemantics: true,
    child: Container(
      key: const Key('answer'),
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border.all(color: AppColors.bgBrand, width: 2),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: typed.isEmpty
          ? Text('Your answer', style: AppText.heading.copyWith(color: AppColors.textMuted))
          : Text(typed, style: AppText.answer),
    ),
  );
}
