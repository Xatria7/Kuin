import 'package:material_ui/material_ui.dart';

/// Kotak memanjang dengan ujung lancip (khas kuis Millionaire).
class LozengeBox extends StatelessWidget {
  const LozengeBox({
    super.key,
    required this.child,
    required this.fillColor,
    required this.borderColor,
    this.borderWidth = 2,
    this.minHeight = 56,
    this.padding = const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
  });

  final Widget child;
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LozengePainter(fillColor, borderColor, borderWidth),
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: padding,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _LozengePainter extends CustomPainter {
  const _LozengePainter(this.fill, this.border, this.borderWidth);

  final Color fill;
  final Color border;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.height / 2 < 22 ? size.height / 2 : 22.0;
    final half = borderWidth / 2;
    final w = size.width - half;
    final h = size.height - half;
    final path = Path()
      ..moveTo(inset, half)
      ..lineTo(w - inset, half)
      ..lineTo(w, size.height / 2)
      ..lineTo(w - inset, h)
      ..lineTo(inset, h)
      ..lineTo(half, size.height / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LozengePainter old) =>
      old.fill != fill ||
      old.border != border ||
      old.borderWidth != borderWidth;
}
