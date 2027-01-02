// AOS26: one test or exam from the rules to the marks. Each step is its own page file.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../../marks/widgets/marks_page.dart';
import '../view_models/sitting.dart';
import '../view_models/take_test_viewmodel.dart';
import 'continue_page.dart';
import 'exam_handed_in_page.dart';
import 'hand_in_panel.dart';
import 'last_page.dart';
import 'leave_panel.dart';
import 'other_phone_page.dart';
import 'question_page.dart';
import 'rules_page.dart';
import 'time_up_page.dart';
import 'waiting_page.dart';

class TakeTestScreen extends StatefulWidget {
  const TakeTestScreen({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  State<TakeTestScreen> createState() => _TakeTestScreenState();
}

class _TakeTestScreenState extends State<TakeTestScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.viewModel.running) widget.viewModel.start.execute();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final Sitting(:askingToLeave, :askingToHandIn, :showingSkipped) = viewModel.sitting;
        return PopScope(
          canPop: !viewModel.running,
          onPopInvokedWithResult: (popped, _) {
            // An open panel closes itself.
            if (popped || askingToLeave || askingToHandIn || showingSkipped) return;
            viewModel.askToLeave(true);
          },
          child: Stack(
            children: [
              _page(viewModel),
              if (askingToHandIn) HandInPanel(viewModel: viewModel),
              if (askingToLeave) LeavePanel(viewModel: viewModel),
            ],
          ),
        );
      },
    );
  }

  Widget _page(TakeTestViewModel viewModel) => switch (viewModel.step) {
    TakeTestStep.rules when viewModel.continuing => ContinuePage(viewModel: viewModel),
    TakeTestStep.rules => RulesPage(viewModel: viewModel),
    TakeTestStep.question => QuestionPage(viewModel: viewModel),
    TakeTestStep.last => LastPage(viewModel: viewModel),
    TakeTestStep.timeUp => TimeUpPage(viewModel: viewModel),
    TakeTestStep.waiting => WaitingPage(viewModel: viewModel),
    TakeTestStep.otherPhone => OtherPhonePage(viewModel: viewModel),
    TakeTestStep.marks when !viewModel.rules.marksAtOnce => ExamHandedInPage(
      title: viewModel.title,
    ),
    TakeTestStep.marks => MarksPage(
      testId: viewModel.id.paperId,
      marks: viewModel.sitting.handedIn!.marks!,
      headline: 'You finished, ${viewModel.studentName}!',
      note: switch (viewModel.tooLate) {
        final words? => Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.space4),
          child: Callout(icon: Icons.schedule, child: Text(words)),
        ),
        null => null,
      },
    ),
  };
}
