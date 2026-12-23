// AOS26: the scrolling page Home, Tests and Progress share. It shows [builder]'s
// page once tests are loaded, and before that the loading, offline or failed
// look. Pull down to load again.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../../core/ui/load_view.dart';
import '../view_models/tests_viewmodel.dart';

class TestsView extends StatelessWidget {
  const TestsView({super.key, required this.viewModel, required this.builder, this.header});

  final TestsViewModel viewModel;
  final List<Widget> Function(StudentTests tests) builder;

  /// Scrolls with the page, edge to edge.
  final Widget Function()? header;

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
        if (tests.limited case final words?) _limited(words),
        if (viewModel.mayBeOld) _old(),
        for (final name in viewModel.lostAnswersIn) _lost(name),
        ...builder(tests),
      ];
    }
    return [
      LoadView(
        loading: !viewModel.failed || viewModel.load.running,
        offline: viewModel.offline,
        onRetry: viewModel.load.execute,
      ),
    ];
  }

  /// The academy's login is paused (SD-10).
  Widget _limited(String words) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Callout(icon: Icons.lock_outline, child: Text(words)),
  );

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
