// AOS26: the student's Level as beads on an abacus rod (H-1): one bead for
// each Level, Pre-level to Level 8. White beads are done, the amber one is
// now, and the dark ones wait on the right.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';

class LevelRod extends StatelessWidget {
  const LevelRod({super.key, required this.level});

  final int level;

  // The Level is written above it, so a screen reader skips the drawing.
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: const Size(double.infinity, 36), painter: _RodPainter(level)),
  );
}

class _RodPainter extends CustomPainter {
  const _RodPainter(this.level);

  final int level;

  static const _beads = 9;
  static const _step = 25.0;
  static const _beadWidth = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rod = Paint()
      ..color = AppColors.bgBrandMuted
      ..strokeWidth = 3;
    canvas.drawLine(Offset(3, size.height / 2), Offset(size.width - 3, size.height / 2), rod);

    for (var i = 0; i < _beads; i++) {
      final left = i <= level
          ? 9 + i * _step
          : size.width - 9 - _beadWidth - (_beads - 1 - i) * _step;
      final colour = i < level
          ? AppColors.bgSurface
          : i == level
          ? AppColors.bgAccent
          : AppColors.bgBrandHover;
      _bead(canvas, left, size.height, colour);
    }

    rod.strokeWidth = 4;
    for (final x in [3.0, size.width - 3]) {
      canvas.drawLine(Offset(x, 2), Offset(x, size.height - 2), rod);
    }
  }

  void _bead(Canvas canvas, double left, double height, Color colour) {
    const slope = 6.2;
    final bead = Path()
      ..addPolygon([
        Offset(left + slope, 4),
        Offset(left + _beadWidth - slope, 4),
        Offset(left + _beadWidth, height / 2),
        Offset(left + _beadWidth - slope, height - 4),
        Offset(left + slope, height - 4),
        Offset(left, height / 2),
      ], true);
    canvas.drawPath(bead, Paint()..color = colour);
    canvas.drawPath(
      bead,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RodPainter old) => old.level != level;
}
