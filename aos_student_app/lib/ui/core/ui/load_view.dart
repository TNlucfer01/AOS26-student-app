// AOS26: what a page shows until it has loaded: grey shapes (H-6), "You're
// offline", or "That didn't load" (H-7) with Try again.

import 'package:material_ui/material_ui.dart';

import '../../../utils/command.dart';
import '../command_api_error.dart';
import '../themes/app_theme.dart';
import 'empty_state.dart';

class LoadView extends StatelessWidget {
  const LoadView({
    super.key,
    required this.loading,
    required this.offline,
    required this.onRetry,
    this.shut,
  });

  final bool loading;

  /// It failed because the server can't be reached.
  final bool offline;
  final VoidCallback onRetry;

  /// Why it is shut while the academy's login is paused, or null.
  final String? shut;

  @override
  Widget build(BuildContext context) {
    if (loading) return const _Loading();
    if (shut case final reason?) {
      return EmptyState(icon: Icons.lock_outline, title: 'This page is shut now', body: reason);
    }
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
    child: LoadView(
      loading: load.running,
      offline: load.offline,
      shut: load.shutReason,
      onRetry: load.execute,
    ),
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
