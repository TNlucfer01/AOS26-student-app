// AOS26: above a list that didn't load again, so it may be old.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';
import 'callout.dart';

class NotNewest extends StatelessWidget {
  const NotNewest(this.what, {super.key, required this.offline, this.shut});

  /// What may be different, such as "There may be newer messages."
  final String what;

  /// It failed because the server can't be reached.
  final bool offline;

  /// Why it is shut while the academy's login is paused, or null.
  final String? shut;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.space4),
    child: Semantics(
      liveRegion: true,
      child: Callout(
        icon: shut != null
            ? Icons.lock_outline
            : offline
            ? Icons.wifi_off_outlined
            : Icons.warning_amber_rounded,
        child: Text(
          shut ??
              "${offline ? "You're offline." : "That didn't load."} $what Pull down to try again.",
        ),
      ),
    ),
  );
}
