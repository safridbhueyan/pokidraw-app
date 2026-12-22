import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Friendly custom-painted mascot ("Pip the Paint Fox") for Little Artist.
class MascotWidget extends StatelessWidget {
  const MascotWidget({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MascotPainter()),
    );
  }
}

class _MascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final outline = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.04
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Ears
    final leftEar = Path()
      ..moveTo(s * 0.18, s * 0.42)
      ..lineTo(s * 0.24, s * 0.14)
      ..lineTo(s * 0.44, s * 0.28)
      ..close();
    final rightEar = Path()
      ..moveTo(s * 0.82, s * 0.42)
      ..lineTo(s * 0.76, s * 0.14)
      ..lineTo(s * 0.56, s * 0.28)
      ..close();

    final furPaint = Paint()..color = AppColors.tangerine;
    final creamPaint = Paint()..color = const Color(0xFFFFF3E0);
    final innerEarPaint = Paint()..color = AppColors.bubblegum;

    canvas.drawPath(leftEar, furPaint);
    canvas.drawPath(rightEar, furPaint);
    canvas.drawPath(leftEar, outline);
    canvas.drawPath(rightEar, outline);

    final innerLeft = Path()
      ..moveTo(s * 0.24, s * 0.36)
      ..lineTo(s * 0.27, s * 0.21)
      ..lineTo(s * 0.38, s * 0.30)
      ..close();
    final innerRight = Path()
      ..moveTo(s * 0.76, s * 0.36)
      ..lineTo(s * 0.73, s * 0.21)
      ..lineTo(s * 0.62, s * 0.30)
      ..close();
    canvas.drawPath(innerLeft, innerEarPaint);
    canvas.drawPath(innerRight, innerEarPaint);

    // Face circle
    final faceRect = Rect.fromCenter(
      center: Offset(s * 0.5, s * 0.56),
      width: s * 0.72,
      height: s * 0.64,
    );
    canvas.drawOval(faceRect, furPaint);

    // Cheeks cream
    final cheekLeft = Path()
      ..moveTo(s * 0.16, s * 0.58)
      ..quadraticBezierTo(s * 0.34, s * 0.56, s * 0.5, s * 0.86)
      ..quadraticBezierTo(s * 0.22, s * 0.86, s * 0.16, s * 0.58)
      ..close();
    final cheekRight = Path()
      ..moveTo(s * 0.84, s * 0.58)
      ..quadraticBezierTo(s * 0.66, s * 0.56, s * 0.5, s * 0.86)
      ..quadraticBezierTo(s * 0.78, s * 0.86, s * 0.84, s * 0.58)
      ..close();
    canvas.drawPath(cheekLeft, creamPaint);
    canvas.drawPath(cheekRight, creamPaint);
    canvas.drawOval(faceRect, outline);

    // Cute painter beret
    final beret = Path()
      ..moveTo(s * 0.28, s * 0.28)
      ..quadraticBezierTo(s * 0.5, s * 0.04, s * 0.76, s * 0.26)
      ..quadraticBezierTo(s * 0.52, s * 0.32, s * 0.28, s * 0.28)
      ..close();
    canvas.drawPath(beret, Paint()..color = AppColors.lavender);
    canvas.drawPath(beret, outline);
    canvas.drawCircle(
      Offset(s * 0.52, s * 0.11),
      s * 0.045,
      Paint()..color = AppColors.accent,
    );
    canvas.drawCircle(Offset(s * 0.52, s * 0.11), s * 0.045, outline);

    // Eyes
    final eyePaint = Paint()..color = AppColors.textPrimary;
    canvas.drawCircle(Offset(s * 0.37, s * 0.54), s * 0.055, eyePaint);
    canvas.drawCircle(Offset(s * 0.63, s * 0.54), s * 0.055, eyePaint);
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(s * 0.385, s * 0.52), s * 0.02, shine);
    canvas.drawCircle(Offset(s * 0.645, s * 0.52), s * 0.02, shine);

    // Rosy cheeks
    final blush = Paint()..color = AppColors.primary.withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.28, s * 0.65), width: s * 0.12, height: s * 0.07),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.72, s * 0.65), width: s * 0.12, height: s * 0.07),
      blush,
    );

    // Nose
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.5, s * 0.66), width: s * 0.10, height: s * 0.07),
      eyePaint,
    );

    // Happy smile
    final smile = Path()
      ..moveTo(s * 0.42, s * 0.74)
      ..quadraticBezierTo(s * 0.5, s * 0.80, s * 0.58, s * 0.74);
    canvas.drawPath(smile, outline..strokeWidth = s * 0.032);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
