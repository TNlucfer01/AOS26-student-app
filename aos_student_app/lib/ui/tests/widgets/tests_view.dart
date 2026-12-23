// AOS26: the scrolling page Home and the Tests tab share. It shows [builder]'s
// page once tests are loaded, and before that the loading, offline or failed
// look. Pull down to load again.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../../core/ui/empty_state.dart';
import '../view_models/tests_viewmodel.dart';

class TestsView extends StatelessWidget {
  const TestsView({
    super.key,
    required this.viewModel,
    required this.builder,
    this.header,
    this.footer,
  });

  final TestsViewModel viewModel;
  final List<Widget> Function(StudentTests tests) builder;

  /// Scrolls with the page, edge to edge.
  final Widget Function()? header;

  /// Under the page, whether it loaded or not.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) => RefreshIndicator(
      onRefresh: viewModel.load.execute,
      // shortcut: builds every row at once, use a lazy list when students
      // have hundreds of finished tests.
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?header?.call(),
                Padding(
                  padding: const EdgeInsets.all(AppSizes.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _content(viewModel.tests),
                  ),
                ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content(StudentTests? tests) {
    if (tests != null) {
      return [
        if (viewModel.mayBeOld) _old(),
        for (final name in viewModel.lostAnswersIn) _lost(name),
        ...builder(tests),
      ];
    }
    if (!viewModel.failed || viewModel.load.running) return const [_Loading()];
    return [
      viewModel.offline
          ? EmptyState(
              icon: Icons.wifi_off_outlined,
              title: "You're offline",
              body: 'Check your internet and try again.',
              onRetry: viewModel.load.execute,
            )
          : EmptyState(
              icon: Icons.warning_amber_rounded,
              title: "That didn't load",
              body: 'Something went wrong on our side. Your marks are safe.',
              onRetry: viewModel.load.execute,
            ),
    ];
  }

  /// The test went on on another phone (SD-11).
  Widget _lost(String name) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Semantics(
      liveRegion: true,
      child: Callout(
        icon: Icons.smartphone,
        child: Text("$name moved to another phone. Answers that this phone hadn't sent are lost."),
      ),
    ),
  );

  /// Above tests that may be old (H-5).
  Widget _old() {
    final offline = viewModel.offline;
    final failed = viewModel.failed;
    final from = 'This is from ${formatAgo(viewModel.loadedAt!, DateTime.now())}.';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.space4),
      child: Semantics(
        liveRegion: true,
        child: Callout(
          icon: offline
              ? Icons.wifi_off_outlined
              : failed
              ? Icons.warning_amber_rounded
              : Icons.schedule,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offline
                    ? "You're offline. $from"
                    : failed
                    ? "That didn't load. $from"
                    : 'Getting the latest. $from',
              ),
              if (failed && !offline)
                TextButton(
                  key: const Key('load-retry'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: viewModel.load.running ? null : viewModel.load.execute,
                  child: const Text('Try again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grey shapes where the cards will be (H-6).
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      key: const Key('tests-loading'),
      children: [
        for (final height in const [165.0, 77.0, 87.0])
          Container(
            height: height,
            margin: const EdgeInsets.only(bottom: AppSizes.space4),
            decoration: BoxDecoration(
              color: AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            ),
          ),
      ],
    ),
  );
}
