// AOS26: at the top of a tab while the academy's login is paused (SD-10): why
// the login can open so little now, in the server's words.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';
import 'callout.dart';

class LimitedNote extends StatelessWidget {
  const LimitedNote(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Callout(icon: Icons.lock_outline, child: Text(words)),
  );
}
