// AOS26: one test from the rules to the marks. Each step is its own page file.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../view_models/take_test_viewmodel.dart';
import 'last_page.dart';
import 'marks_page.dart';
import 'question_page.dart';
import 'rules_page.dart';
import 'time_up_page.dart';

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
      listenable: Listenable.merge([
        viewModel,
        viewModel.start,
        viewModel.save,
        viewModel.handIn,
        viewModel.seeMarks,
      ]),
      builder: (context, _) => switch (viewModel.step) {
        TakeTestStep.rules => RulesPage(viewModel: viewModel),
        TakeTestStep.question => QuestionPage(viewModel: viewModel),
        TakeTestStep.last => LastPage(viewModel: viewModel),
        TakeTestStep.timeUp => TimeUpPage(viewModel: viewModel),
        TakeTestStep.marks => MarksPage(viewModel: viewModel),
      },
    );
  }
}

/// A page with its button at the bottom, always in reach: the rest scrolls.
class PageWithButton extends StatelessWidget {
  const PageWithButton({
    super.key,
    this.title,
    required this.button,
    this.error,
    this.centered = false,
    required this.children,
  });

  /// The blue bar with the back arrow; none without it.
  final String? title;
  final Widget button;
  final String? error;

  /// In the middle of the page, not at the top.
  final bool centered;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final page = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: centered
                    ? Center(child: SingleChildScrollView(child: page))
                    : SingleChildScrollView(child: page),
              ),
              const SizedBox(height: AppSizes.space3),
              if (error case final error?) ...[
                Semantics(liveRegion: true, child: Text(error, style: AppText.error)),
                const SizedBox(height: AppSizes.space3),
              ],
              button,
            ],
          ),
        ),
      ),
    );
  }
}

/// An icon in a soft circle, at the top of the last page and Time's up.
class CircleIcon extends StatelessWidget {
  const CircleIcon(this.icon, {super.key, required this.background, required this.colour});

  final IconData icon;
  final Color background;
  final Color colour;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 40, color: colour),
      ),
    ),
  );
}
