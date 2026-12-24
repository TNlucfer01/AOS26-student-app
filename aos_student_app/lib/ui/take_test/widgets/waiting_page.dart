// AOS26: handed in without internet (SD-6): the answers wait on this phone. The
// marks take this page's place once they are sent.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/circle_icon.dart';
import '../view_models/take_test_viewmodel.dart';
import 'outcome_page.dart';

class WaitingPage extends StatelessWidget {
  const WaitingPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => OutcomePage(
    button: FilledButton(
      key: const Key('waiting-done'),
      onPressed: () => Navigator.pop(context),
      child: const Text('Done'),
    ),
    icon: const CircleIcon(
      Icons.wifi_off_outlined,
      background: AppColors.bgWarningMuted,
      colour: AppColors.textWarningStrong,
    ),
    headline: viewModel.noInternet
        ? 'Your answers will be sent when the internet is back'
        : 'Your answers are on their way',
    words: viewModel.rules.sendInTime,
  );
}
