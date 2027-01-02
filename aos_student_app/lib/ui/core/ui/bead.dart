// AOS26: the abacus bead, drawn on the Level rod and on a test's progress line.

import 'package:material_ui/material_ui.dart';

/// Draws a bead 22 wide, with its middle at [center]. With an [outline] it is
/// an empty one.
void paintBead(Canvas canvas, Offset center, Color colour, {Color? outline}) {
  const slope = 6.2;
  final bead = Path()
    ..addPolygon([
      center + const Offset(-11 + slope, -14),
      center + const Offset(11 - slope, -14),
      center + const Offset(11, 0),
      center + const Offset(11 - slope, 14),
      center + const Offset(-11 + slope, 14),
      center + const Offset(-11, 0),
    ], true);
  canvas.drawPath(bead, Paint()..color = colour);
  // The outline rounds the corners.
  canvas.drawPath(
    bead,
    Paint()
      ..color = outline ?? colour
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2,
  );
}
