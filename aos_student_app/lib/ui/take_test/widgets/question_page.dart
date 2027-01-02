// AOS26: one sum with the number pad and the time left (T-4 to T-6).

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/bead.dart';
import '../../core/ui/command_button.dart';
import '../../core/ui/settled_button.dart';
import '../../core/ui/time_left.dart';
import '../view_models/take_test_viewmodel.dart';
import 'leave_button.dart';
import 'no_internet_note.dart';
import 'number_pad.dart';
import 'skipped_sums.dart';
import 'sum_view.dart';

class QuestionPage extends StatelessWidget {
  const QuestionPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final sitting = viewModel.sitting;
    final typed = sitting.typed.text;
    // A small phone: the sum gets the room of the progress line and the gaps.
    final short = MediaQuery.sizeOf(context).height < 700;
    final page = Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.space4,
            vertical: short ? AppSizes.space1 : AppSizes.space2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  LeaveButton(viewModel: viewModel),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${sitting.questionNumber} of ${sitting.questionCount}',
                        style: AppText.heading,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.space2),
                  Expanded(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        children: [
                          if (sitting.skippedNumbers.length case final count when count > 0) ...[
                            _SkippedButton(
                              count,
                              // Not while an answer is on its way.
                              onOpen: viewModel.save.running
                                  ? null
                                  : () => viewModel.showSkipped(true),
                            ),
                            const SizedBox(width: AppSizes.space2),
                          ],
                          _TimePill(viewModel.secondsLeft),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (!short) ...[
                const SizedBox(height: AppSizes.space2),
                ExcludeSemantics(
                  child: CustomPaint(
                    size: const Size(double.infinity, 28),
                    painter: _ProgressPainter(sitting.questionNumber / sitting.questionCount),
                  ),
                ),
              ],
              if (viewModel.noInternet) ...[
                const SizedBox(height: AppSizes.space2),
                NoInternetNote(
                  short ? viewModel.rules.noInternetShort : viewModel.rules.noInternet,
                  short: short,
                ),
              ],
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: short ? AppSizes.space1 : AppSizes.space3,
                  ),
                  child: Center(child: SumView(sitting.question)),
                ),
              ),
              _AnswerBox(typed, height: short ? 48 : 64),
              SizedBox(height: short ? AppSizes.space2 : AppSizes.space3),
              NumberPad(
                onKey: viewModel.press,
                onBackspace: viewModel.backspace,
                withPoint: sitting.hasPointKey,
              ),
              SizedBox(height: short ? AppSizes.space2 : AppSizes.space3),
              SettledButton(
                key: ValueKey(sitting.questionNumber),
                builder: (settled) => _MainButton(viewModel: viewModel, settled: settled),
              ),
            ],
          ),
        ),
      ),
    );
    // The sum, the pad and the button must all fit without scrolling, so very
    // large letters grow only a little here. The numbers are big already.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Stack(
        children: [
          page,
          if (sitting.showingSkipped) SkippedPanel(viewModel: viewModel),
        ],
      ),
    );
  }
}

/// Save when something is typed. With nothing typed: Skip, or on a Skipped sum
/// the way back.
class _MainButton extends StatelessWidget {
  const _MainButton({required this.viewModel, required this.settled});

  final TakeTestViewModel viewModel;

  /// Skip can't be undone; Save can't be pressed by mistake.
  final VoidCallback? Function(VoidCallback?) settled;

  @override
  Widget build(BuildContext context) {
    final TakeTestViewModel(:save, :sitting) = viewModel;
    if (save.running || sitting.typed.text.isNotEmpty) {
      return CommandButton(
        buttonKey: const Key('save-next'),
        label: sitting.goingBack ? 'Save & go back' : 'Save & next',
        busy: save.running,
        // Nothing typed any more: the next sum is there, but not drawn yet.
        onPressed: () {
          if (sitting.typed.text.isNotEmpty) save.execute();
        },
      );
    }
    if (sitting.goingBack) {
      return OutlinedButton(
        key: const Key('leave-skipped'),
        style: _white,
        onPressed: () => viewModel.leaveSkipped(),
        child: Text(backToWords(sitting.returnNumber)),
      );
    }
    return OutlinedButton(
      key: const Key('skip'),
      style: _white,
      onPressed: settled(save.execute),
      child: const Text('Skip'),
    );
  }

  static final _white = OutlinedButton.styleFrom(backgroundColor: AppColors.bgSurface);
}

class _SkippedButton extends StatelessWidget {
  const _SkippedButton(this.count, {required this.onOpen});

  final int count;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: const Key('skipped'),
    style: OutlinedButton.styleFrom(
      backgroundColor: AppColors.bgAccentMuted,
      foregroundColor: AppColors.textAccentStrong,
      // The same look, so it doesn't blink at every Save & next.
      disabledBackgroundColor: AppColors.bgAccentMuted,
      disabledForegroundColor: AppColors.textAccentStrong,
      side: const BorderSide(color: AppColors.bgAccent),
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space3),
      textStyle: AppText.label,
    ),
    onPressed: onOpen,
    child: Text('Skipped ($count)'),
  );
}

class _TimePill extends StatelessWidget {
  const _TimePill(this.seconds);

  final int seconds;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.space3, vertical: 6),
    decoration: BoxDecoration(
      color: seconds < TimeLeft.lastMinute ? AppColors.bgDangerMuted : AppColors.bgBrandMuted,
      borderRadius: BorderRadius.circular(AppSizes.radiusPill),
    ),
    child: TimeLeft(seconds),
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
      // Smaller when the box is, so it never touches the edge.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: typed.isEmpty
            ? Text('Your answer', style: AppText.heading.copyWith(color: AppColors.textMuted))
            : Text(typed, style: AppText.answer),
      ),
    ),
  );
}
