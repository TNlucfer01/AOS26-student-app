// AOS26: the time ran out and the test was handed in (T-10).

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import '../../core/ui/page_with_button.dart';

class TimeUpPage extends StatelessWidget {
  const TimeUpPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  /// No marks to wait for, so the student can go.
  bool get _canGo => !viewModel.rules.marksAtOnce && viewModel.handInWaits;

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
        label: _canGo ? 'Done' : viewModel.rules.timeUpButton,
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
            : viewModel.handedIn
            ? viewModel.rules.timeUpHandedIn
            : viewModel.handInWaits
            ? viewModel.rules.timeUpWaits
            : viewModel.rules.timeUpNotSent,
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
