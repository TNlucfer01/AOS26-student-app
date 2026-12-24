// AOS26: above a list that didn't load again, so it may be old.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/freshness.dart';
import '../themes/app_theme.dart';
import 'callout.dart';

class NotNewest extends StatelessWidget {
  const NotNewest(this.freshness, this.what, {super.key});

  final Freshness freshness;

  /// What may be different, such as "There may be newer messages."
  final String what;

  @override
  Widget build(BuildContext context) => switch (freshness) {
    Loading() || Fresh() || MayBeOld() => const SizedBox.shrink(),
    Shut(:final reason) => _note(Icons.lock_outline, reason),
    Offline() => _note(Icons.wifi_off_outlined, "You're offline. $what Pull down to try again."),
    LoadFailed() => _note(
      Icons.warning_amber_rounded,
      "That didn't load. $what Pull down to try again.",
    ),
  };

  static Widget _note(IconData icon, String words) => Padding(
    padding: const EdgeInsets.all(AppSizes.space4),
    child: Semantics(
      liveRegion: true,
      child: Callout(icon: icon, child: Text(words)),
    ),
  );
}
