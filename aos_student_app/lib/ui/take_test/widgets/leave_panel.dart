// AOS26: "Leave the test?" (T-8). Leaving is fine, but the timer runs on.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/bottom_panel.dart';
import '../view_models/take_test_viewmodel.dart';

class LeavePanel extends StatelessWidget {
  const LeavePanel({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    void stay() => viewModel.askToLeave(false);
    return BottomPanel(
      onClose: stay,
      title: Semantics(
        liveRegion: true,
        child: Text('Leave the ${viewModel.isExam ? 'exam' : 'test'}?', style: AppText.title),
      ),
      body: [
        Text(
          viewModel.isExam
              ? 'The timer keeps running, and you can come back until the time ends. Answers count '
                    'only if they reach us before that.'
              : 'The timer keeps running. Your answers are saved, and you can come back until the '
                    'time ends.',
          style: AppText.body,
        ),
      ],
      buttons: [
        FilledButton(key: const Key('stay'), onPressed: stay, child: const Text('Keep going')),
        OutlinedButton(
          key: const Key('leave'),
          onPressed: () => Navigator.pop(context),
          child: const Text('Leave'),
        ),
      ],
    );
  }
}
