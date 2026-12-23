// AOS26: the time ran out and the test was handed in (T-10).

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import '../../core/ui/page_with_button.dart';
import 'waiting_page.dart';

class TimeUpPage extends StatelessWidget {
  const TimeUpPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  /// An exam has no marks to wait for, so the student can go.
  bool get _canGo => viewModel.isExam && viewModel.handInWaits;

  @override
  Widget build(BuildContext context) => PageWithButton(
    centered: true,
    error: viewModel.seeMarks.errorMessage,
    button: FilledButton(
      key: const Key('see-marks'),
      onPressed: _canGo
          ? () => Navigator.pop(context)
          : viewModel.seeMarks.running || viewModel.handingIn
          ? null
          : viewModel.seeMarks.execute,
      child: BusyLabel(
        busy: viewModel.seeMarks.running || viewModel.handingIn,
        label: _canGo
            ? 'Done'
            : viewModel.isExam
            ? 'Continue'
            : 'See my marks',
      ),
    ),
    children: [
      const CircleIcon(
        Icons.schedule,
        background: AppColors.bgAccentMuted,
        colour: AppColors.textAccentStrong,
      ),
      const SizedBox(height: AppSizes.space5),
      Semantics(
        liveRegion: true,
        child: const Text("Time's up", style: AppText.title, textAlign: TextAlign.center),
      ),
      const SizedBox(height: AppSizes.space3),
      Text(
        viewModel.handingIn
            ? 'Handing in your answers.'
            : viewModel.isExam
            ? 'Every answer that reached us in time counts.'
            : viewModel.handedIn
            ? 'Your answers were handed in for you.'
            : viewModel.handInWaits
            ? 'Your answers will be sent when the internet is back. $sendInTimeWords'
            : 'Every answer you saved counts. Press See my marks to try again.',
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
