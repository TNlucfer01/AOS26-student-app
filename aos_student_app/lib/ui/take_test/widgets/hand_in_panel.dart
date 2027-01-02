// AOS26: "Submit with 3 sums skipped?" (SD-27). Handing in can't be undone, and
// Submit comes where Skip was.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/bottom_panel.dart';
import '../../core/ui/settled_button.dart';
import '../view_models/take_test_viewmodel.dart';
import 'skipped_sums.dart';

class HandInPanel extends StatelessWidget {
  const HandInPanel({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    void goBack() => viewModel.askToHandIn(false);
    return BottomPanel(
      onClose: goBack,
      title: 'Submit with ${sumsWords(viewModel.sitting.skippedNumbers.length)} skipped?',
      body: const [
        Text(
          "Skipped sums get no marks. You can't change answers after you submit.",
          style: AppText.body,
        ),
      ],
      buttons: [
        FilledButton(key: const Key('hand-in-no'), onPressed: goBack, child: const Text('Go back')),
        // It lies over the Submit that opened this panel.
        SettledButton(
          builder: (settled) => OutlinedButton(
            key: const Key('hand-in-yes'),
            onPressed: settled(() {
              goBack();
              viewModel.handIn.execute();
            }),
            child: const Text('Submit'),
          ),
        ),
      ],
    );
  }
}
