// AOS26: the way out of a running test that can be seen (SD-27). It asks first
// (T-8), like the phone's back button.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../view_models/sitting.dart';
import '../view_models/take_test_viewmodel.dart';

class LeaveButton extends StatelessWidget {
  const LeaveButton({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final Sitting(:askingToLeave, :askingToHandIn, :showingSkipped) = viewModel.sitting;
    return Visibility.maintain(
      visible: !askingToLeave && !askingToHandIn && !showingSkipped,
      child: IconButton(
        key: const Key('leave-test'),
        onPressed: () => viewModel.askToLeave(true),
        icon: const Icon(Icons.close, color: AppColors.textSecondary),
        tooltip: 'Leave the ${viewModel.rules.noun}',
      ),
    );
  }
}
