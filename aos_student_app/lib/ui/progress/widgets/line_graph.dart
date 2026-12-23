// AOS26: one line over a few tests, with 3 grid lines and the first and last
// day under it (P-1). The newest test has the bigger dot.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';

class LineGraph extends StatelessWidget {
  const LineGraph({
    super.key,
    required this.values,
    required this.bottom,
    required this.top,
    required this.words,
    required this.colour,
    required this.from,
    required this.to,
  });

  /// Oldest first, each from [bottom] to [top].
  final List<int> values;
  final int bottom;
  final int top;

  /// A value as the grid lines show it.
  final String Function(int value) words;
  final Color colour;

  /// Under the first and the last dot.
  final String from;
  final String to;

  static const _height = 104.0;

  @override
  Widget build(BuildContext context) {
    final small = AppText.caption.copyWith(color: AppColors.textSecondary);
    // The card says the newest value in words of any size, and Marks lists all.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final value in [top, (top + bottom) ~/ 2, bottom])
                  Text(words(value), style: small),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.space2),
          Expanded(
            child: Column(
              children: [
                CustomPaint(
                  size: const Size(double.infinity, _height),
                  painter: _LinePainter([
                    for (final v in values) (v - bottom) / (top - bottom),
                  ], colour),
                ),
                const SizedBox(height: AppSizes.space1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(from, style: small),
                    Text(to, style: small),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.heights, this.colour);

  /// 0 is the bottom grid line, 1 the top one.
  final List<double> heights;
  final Color colour;

  /// Half a line of small letters, so the grid lines meet their words.
  static const _edge = 8.0;
  static const _side = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double height) => size.height - _edge - height * (size.height - 2 * _edge);
    final grid = Paint()..color = AppColors.borderSubtle;
    for (final height in [0.0, 0.5, 1.0]) {
      canvas.drawLine(Offset(0, y(height)), Offset(size.width, y(height)), grid);
    }

    final step = heights.length == 1 ? 0.0 : (size.width - 2 * _side) / (heights.length - 1);
    final dots = [for (final (i, h) in heights.indexed) Offset(_side + i * step, y(h))];
    canvas.drawPath(
      Path()..addPolygon(dots, false),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    for (final dot in dots) {
      final radius = dot == dots.last ? 6.0 : 4.0;
      canvas.drawCircle(dot, radius + 1, Paint()..color = AppColors.bgSurface);
      canvas.drawCircle(dot, radius, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.heights != heights || old.colour != colour;
}
