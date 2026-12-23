// AOS26: what a page shows until it has loaded: grey shapes (H-6), "You're
// offline", or "That didn't load" (H-7) with Try again.

import 'package:material_ui/material_ui.dart';

import '../../../utils/command.dart';
import '../command_api_error.dart';
import '../themes/app_theme.dart';
import 'empty_state.dart';

class LoadView extends StatelessWidget {
  const LoadView({super.key, required this.loading, required this.offline, required this.onRetry});

  final bool loading;

  /// It failed because the server can't be reached.
  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) return const _Loading();
    return offline
        ? EmptyState(
            icon: Icons.wifi_off_outlined,
            title: "You're offline",
            body: 'Check your internet and try again.',
            onRetry: onRetry,
          )
        : EmptyState(
            icon: Icons.warning_amber_rounded,
            title: "That didn't load",
            body: 'Something went wrong on our side. Your marks are safe.',
            onRetry: onRetry,
          );
  }
}

/// The same for a whole page opened on top of the tabs, from its [load].
class LoadPage extends StatelessWidget {
  const LoadPage({super.key, required this.load});

  final Command0<void> load;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(AppSizes.space4),
    child: switch (load.shutReason) {
      final reason? when !load.running => EmptyState(
        icon: Icons.lock_outline,
        title: "This page is shut now",
        body: reason,
      ),
      _ => LoadView(loading: load.running, offline: load.offline, onRetry: load.execute),
    },
  );
}

/// Grey shapes where the cards will be.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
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
