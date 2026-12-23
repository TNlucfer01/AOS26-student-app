// AOS26: the layout of a page with one main button: the pages around a test
// (the rules, the last page, Time's up, the marks) and Profile.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

/// A page with its button at the bottom, always in reach: the rest scrolls.
class PageWithButton extends StatelessWidget {
  const PageWithButton({
    super.key,
    this.title,
    required this.button,
    this.error,
    this.centered = false,
    this.onRefresh,
    required this.children,
  });

  /// The blue bar with the back arrow; none without it.
  final String? title;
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
