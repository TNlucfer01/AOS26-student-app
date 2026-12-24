// AOS26: what went wrong, in red. A screen reader says it at once.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class SpokenError extends StatelessWidget {
  const SpokenError(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) =>
      Semantics(liveRegion: true, child: Text(words, style: AppText.error));
}
