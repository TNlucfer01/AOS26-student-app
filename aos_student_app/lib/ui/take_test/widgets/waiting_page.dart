// AOS26: handed in without internet (SD-6): the answers wait on this phone. The
// marks take this page's place once they are sent.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/take_test_viewmodel.dart';

class WaitingPage extends StatelessWidget {
  const WaitingPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => PageWithButton(
    centered: true,
    button: FilledButton(
      key: const Key('waiting-done'),
      onPressed: () => Navigator.pop(context),
      child: const Text('Done'),
    ),
    children: [
      const CircleIcon(
        Icons.wifi_off_outlined,
        background: AppColors.bgWarningMuted,
        colour: AppColors.textWarningStrong,
      ),
      const SizedBox(height: AppSizes.space5),
      Semantics(
        liveRegion: true,
        child: const Text(
          'Your answers will be sent when the internet is back',
          style: AppText.title,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: AppSizes.space3),
      Text(
        viewModel.rules.sendInTime,
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
