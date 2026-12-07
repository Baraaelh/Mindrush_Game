import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// The two slanted bars logo.
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 24, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return SizedBox(
      width: size * 1.3,
      height: size,
      child: CustomPaint(painter: _Bars(c.primary500, c.secondary400)),
    );
  }
}

class _Bars extends CustomPainter {
  _Bars(this.a, this.b);
  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // The two bars span 96% of the width; start at 2% so they are centered.
    Path bar(double x) => Path()
      ..moveTo(x + w * 0.22, 0)
      ..lineTo(x + w * 0.46, 0)
      ..lineTo(x + w * 0.24, h)
      ..lineTo(x, h)
      ..close();
    canvas
      ..drawPath(bar(w * 0.02), Paint()..color = a)
      ..drawPath(bar(w * 0.52), Paint()..color = b);
  }

  @override
  bool shouldRepaint(_Bars old) => old.a != a || old.b != b;
}
