// AOS26: the layout of a page with one main button: the pages around a test
// (the rules, the last page, Time's up, the marks) and Profile.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';
import 'spoken_error.dart';

/// A page with its button at the bottom, always in reach: the rest scrolls.
class PageWithButton extends StatelessWidget {
  const PageWithButton({
    super.key,
    this.title,
    this.top,
    required this.button,
    this.error,
    this.centered = false,
    this.onRefresh,
    required this.children,
  });

  /// The blue bar with the back arrow; none without it.
  final String? title;

  /// Above what scrolls, at the start of the line.
  final Widget? top;
  final Widget button;
  final String? error;

  /// In the middle of the page, not at the top.
  final bool centered;

  /// Pulling down loads again; not for a [centered] page.
  final Future<void> Function()? onRefresh;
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
              if (top case final top?)
                Align(alignment: AlignmentDirectional.centerStart, child: top),
              Expanded(
                child: centered
                    ? Center(child: SingleChildScrollView(child: page))
                    : switch (onRefresh) {
                        null => SingleChildScrollView(child: page),
                        final onRefresh => RefreshIndicator(
                          onRefresh: onRefresh,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: page,
                          ),
                        ),
                      },
              ),
              const SizedBox(height: AppSizes.space3),
              if (error case final error?) ...[
                SpokenError(error),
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
