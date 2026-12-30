// AOS26: what a page shows until it has loaded: grey shapes (H-6), "No
// internet", or 'This page did not open' (H-7) with Try again.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/freshness.dart';
import '../themes/app_theme.dart';
import 'empty_state.dart';

class LoadView extends StatelessWidget {
  const LoadView(this.freshness, {super.key, required this.onRetry, this.safe});

  final Freshness freshness;
  final VoidCallback onRetry;

  /// What a family needn't worry about, such as "Your marks are safe."
  final String? safe;

  @override
  Widget build(BuildContext context) => switch (freshness) {
    Loading() => const _Loading(),
    Shut(:final reason) => EmptyState(
      icon: Icons.lock_outline,
      title: "You can't open this page now",
      body: reason,
    ),
    Offline() => EmptyState(
      icon: Icons.wifi_off_outlined,
      title: 'No internet',
      body: 'Check your internet and try again.',
      onRetry: onRetry,
    ),
    // With something loaded, the page shows that instead of this.
    LoadFailed() || Fresh() || MayBeOld() => EmptyState(
      icon: Icons.warning_amber_rounded,
      title: 'This page did not open',
      body: ['Something went wrong on our side.', ?safe].join(' '),
      onRetry: onRetry,
    ),
  };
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
