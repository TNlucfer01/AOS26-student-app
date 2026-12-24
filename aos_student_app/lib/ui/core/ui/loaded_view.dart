// AOS26: the page of one loaded list, in every state: loading, offline or
// failed until it is there, then a note when it may be old, and the page
// itself. Pull down to load again, also when the page is short.

import 'package:material_ui/material_ui.dart';

import '../loaded_viewmodel.dart';
import '../themes/app_theme.dart';
import 'load_view.dart';
import 'old_note.dart';

class LoadedView<T> extends StatelessWidget {
  const LoadedView({
    super.key,
    required this.viewModel,
    required this.builder,
    this.header,
    this.mayDiffer,
    this.safe,
    this.edgeToEdge = false,
  });

  final LoadedViewModel<T> viewModel;
  final List<Widget> Function(T value) builder;

  /// Scrolls with the page, edge to edge, and shows before the first load too.
  final Widget Function()? header;

  /// What may be different while the page is old.
  final String? mayDiffer;

  /// What a family needn't worry about when it didn't load.
  final String? safe;

  /// The rows of the page touch its sides.
  final bool edgeToEdge;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => RefreshIndicator(
      onRefresh: viewModel.load.execute,
      // shortcut: builds every row at once, use a lazy list when students
      // have hundreds of rows.
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [?header?.call(), ..._content()],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() {
    const sides = EdgeInsets.all(AppSizes.space4);
    final value = viewModel.value;
    if (value == null) {
      return [
        Padding(
          padding: sides,
          child: LoadView(viewModel.freshness, onRetry: viewModel.load.execute, safe: safe),
        ),
      ];
    }
    if (edgeToEdge) {
      return [OldNote(viewModel, mayDiffer: mayDiffer, padding: sides), ...builder(value)];
    }
    return [
      Padding(
        padding: sides,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OldNote(viewModel, mayDiffer: mayDiffer),
            ...builder(value),
          ],
        ),
      ),
    ];
  }
}
