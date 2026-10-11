import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RespirationWavePainter extends CustomPainter {
  final Color color;

  const RespirationWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.5);

    final w = size.width;
    final h = size.height;

    path.cubicTo(w * 0.15, 0, w * 0.25, h, w * 0.40, h * 0.5);
    path.cubicTo(w * 0.55, 0, w * 0.65, h, w * 0.80, h * 0.5);
    path.cubicTo(w * 0.90, h * 0.2, w * 0.95, h * 0.8, w, h * 0.5);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EcgSparklinePainter extends CustomPainter {
  final Color color;

  const EcgSparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final w = size.width;
    final h = size.height;
    final mid = h * 0.5;

    path.moveTo(0, mid);
    path.lineTo(w * 0.30, mid);
    path.lineTo(w * 0.35, mid - h * 0.45);
    path.lineTo(w * 0.42, mid + h * 0.45);
    path.lineTo(w * 0.48, mid - h * 0.25);
    path.lineTo(w * 0.53, mid + h * 0.15);
    path.lineTo(w * 0.58, mid);
    path.lineTo(w, mid);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MotionFlatlinePainter extends CustomPainter {
  final Color color;

  const MotionFlatlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final w = size.width;
    final h = size.height;
    final mid = h * 0.5;

    path.moveTo(0, mid);
    path.lineTo(w * 0.40, mid);
    path.quadraticBezierTo(w * 0.45, mid - 4, w * 0.50, mid);
    path.quadraticBezierTo(w * 0.55, mid + 3, w * 0.60, mid);
    path.lineTo(w, mid);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ThermalArcPainter extends CustomPainter {
  final double scrubHour; // 0.0 - 24.0

  ThermalArcPainter({required this.scrubHour});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Safe zone band (36.5 to 37.3°C corresponds to y: 35 to 88)
    final safeBandRect = Rect.fromLTWH(0, h * 0.28, w, h * 0.40);
    final safeBandPaint = Paint()
      ..color = LullabyColors.primaryFixed.withValues(alpha: 0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(safeBandRect, const Radius.circular(6)),
      safeBandPaint,
    );

    // Dashed boundaries for safe band
    final dashedPaint = Paint()
      ..color = LullabyColors.primaryContainer.withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    _drawDashedHorizontalLine(canvas, 0, w, h * 0.28, dashedPaint);
    _drawDashedHorizontalLine(canvas, 0, w, h * 0.68, dashedPaint);

    // Diurnal Temp Curve Area gradient
    final curvePath = Path();
    curvePath.moveTo(0, h * 0.60);
    curvePath.cubicTo(w * 0.12, h * 0.62, w * 0.25, h * 0.64, w * 0.35, h * 0.58);
    curvePath.cubicTo(w * 0.45, h * 0.50, w * 0.55, h * 0.38, w * 0.65, h * 0.36);
    curvePath.cubicTo(w * 0.75, h * 0.34, w * 0.85, h * 0.44, w * 0.92, h * 0.41);
    curvePath.lineTo(w, h * 0.42);

    final fillPath = Path.from(curvePath)
      ..lineTo(w, h * 0.95)
      ..lineTo(0, h * 0.95)
      ..close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          LullabyColors.primaryContainer.withValues(alpha: 0.45),
          LullabyColors.primaryContainer.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fillPath, gradientPaint);

    // Main line
    final linePaint = Paint()
      ..color = LullabyColors.primary
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(curvePath, linePaint);

    // Static landmark points
    _drawLandmarkDot(canvas, Offset(w * 0.33, h * 0.58), LullabyColors.primary);
    _drawLandmarkDot(canvas, Offset(w * 0.50, h * 0.40), LullabyColors.secondary);
    _drawLandmarkDot(canvas, Offset(w * 0.62, h * 0.36), LullabyColors.primary, isFilled: true);

    // Dynamic Scrub Indicator Line
    final scrubX = (scrubHour / 24.0) * w;
    final scrubLinePaint = Paint()
      ..color = LullabyColors.primary
      ..strokeWidth = 1.8;
    _drawDashedVerticalLine(canvas, scrubX, h * 0.08, h * 0.90, scrubLinePaint);

    // Knob on the scrub line
    final scrubY = _getYForHour(scrubHour, h);
    final knobPaint = Paint()..color = LullabyColors.primary;
    final ringPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(scrubX, scrubY), 6, knobPaint);
    canvas.drawCircle(Offset(scrubX, scrubY), 6, ringPaint);
  }

  double _getYForHour(double hour, double height) {
    // Approximate curve formula
    final norm = hour / 24.0;
    final sinFactor = -0.18 * (1 - (2 * (norm - 0.5)).abs());
    return height * (0.55 + sinFactor);
  }

  void _drawLandmarkDot(Canvas canvas, Offset offset, Color color,
      {bool isFilled = false}) {
    if (isFilled) {
      canvas.drawCircle(offset, 5, Paint()..color = color);
      canvas.drawCircle(
          offset,
          5,
          Paint()
            ..color = Colors.white
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke);
    } else {
      canvas.drawCircle(offset, 4, Paint()..color = Colors.white);
      canvas.drawCircle(
          offset,
          4,
          Paint()
            ..color = color
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke);
    }
  }

  void _drawDashedHorizontalLine(
      Canvas canvas, double x1, double x2, double y, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double startX = x1;
    while (startX < x2) {
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + dashWidth < x2 ? startX + dashWidth : x2, y),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  void _drawDashedVerticalLine(
      Canvas canvas, double x, double y1, double y2, Paint paint) {
    const dashHeight = 4.0;
    const dashSpace = 3.0;
    double startY = y1;
    while (startY < y2) {
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, startY + dashHeight < y2 ? startY + dashHeight : y2),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant ThermalArcPainter oldDelegate) {
    return oldDelegate.scrubHour != scrubHour;
  }
}
