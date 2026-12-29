// AOS26: above a page that may be old: why, how old it is, and what may be
// different (H-5). Shows nothing on the newest one.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/freshness.dart';
import '../../../utils/dates.dart';
import '../loaded_viewmodel.dart';
import '../themes/app_theme.dart';
import 'callout.dart';

class OldNote extends StatelessWidget {
  const OldNote(this.viewModel, {super.key, this.mayDiffer, this.padding = _below});

  static const _below = EdgeInsets.only(bottom: AppSizes.space4);

  final LoadedViewModel<Object?> viewModel;

  /// Such as "There may be newer messages."
  final String? mayDiffer;

  /// Around the note, and gone with it.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final freshness = viewModel.freshness;
    final (icon, why) = switch (freshness) {
      Loading() || Fresh() => (null, ''),
      MayBeOld() => (Icons.schedule, 'Getting the latest.'),
      Offline() => (Icons.wifi_off_outlined, 'No internet.'),
      Shut(:final reason) => (Icons.lock_outline, reason),
      LoadFailed() => (Icons.warning_amber_rounded, 'This page did not update.'),
    };
    final at = viewModel.loadedAt;
    if (icon == null || at == null) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Semantics(
        liveRegion: true,
        child: Callout(
          icon: icon,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // The server's reason says enough by itself.
                freshness is Shut
                    ? why
                    : [why, 'Last updated ${formatAgo(at, phoneNow())}.', ?mayDiffer].join(' '),
              ),
              if (freshness is LoadFailed)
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
