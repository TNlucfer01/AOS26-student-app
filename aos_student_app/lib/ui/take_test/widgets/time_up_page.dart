// AOS26: the time ran out and the test was handed in (T-10).

import 'package:material_ui/material_ui.dart';

import '../../core/command_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/circle_icon.dart';
import '../../core/ui/command_button.dart';
import '../view_models/sitting.dart';
import '../view_models/take_test_viewmodel.dart';
import 'outcome_page.dart';

class TimeUpPage extends StatelessWidget {
  const TimeUpPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final rules = viewModel.rules;
    final state = viewModel.sitting.handIn;
    // No marks to wait for, so the student can go.
    final canGo = !rules.marksAtOnce && state == HandInState.waits;
    return OutcomePage(
      error: viewModel.seeMarks.errorMessage,
      button: CommandButton(
        buttonKey: const Key('see-marks'),
        label: canGo ? 'Done' : rules.timeUpButton,
        busy: state == HandInState.sending || viewModel.seeMarks.running,
        onPressed: canGo ? () => Navigator.pop(context) : viewModel.seeMarks.execute,
      ),
      icon: const CircleIcon(
        Icons.schedule,
        background: AppColors.bgAccentMuted,
        colour: AppColors.textAccentStrong,
      ),
      headline: "Time's up",
      words: switch (state) {
        HandInState.sending => 'Submitting your answers.',
        HandInState.done => viewModel.tooLate ?? rules.timeUpHandedIn,
        HandInState.waits => rules.timeUpWaits(noInternet: viewModel.noInternet),
        HandInState.notYet || HandInState.refused => rules.timeUpNotSent,
      },
    );
  }
}
