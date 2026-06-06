import 'package:flutter/material.dart';
import '../theme/fleet_palette.dart';

class FleetHeroBusIllustration extends StatelessWidget {
  const FleetHeroBusIllustration({
    super.key,
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _FleetBusPainter()),
    );
  }
}

class FleetShieldMedallion extends StatelessWidget {
  const FleetShieldMedallion({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1756C7), Color(0xFF11479D)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.verified_user_outlined,
          size: 64,
          color: FleetPalette.white,
        ),
      ),
    );
  }
}

class FleetActionBackdrop extends StatelessWidget {
  const FleetActionBackdrop({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(painter: _FleetActionBackdropPainter(color)),
      ),
    );
  }
}

class _FleetActionBackdropPainter extends CustomPainter {
  _FleetActionBackdropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fillA = Paint()..color = Colors.white.withValues(alpha: 0.08);
    final fillB = Paint()..color = Colors.black.withValues(alpha: 0.06);

    final pathA = Path()
      ..moveTo(-size.width * 0.05, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.60,
        size.width * 0.84,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 1.12,
        size.height * 0.92,
        size.width * 1.02,
        size.height * 1.06,
      )
      ..lineTo(-10, size.height + 10)
      ..close();
    canvas.drawPath(pathA, fillA);

    final pathB = Path()
      ..moveTo(size.width * 0.56, size.height)
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.72,
        size.width * 1.1,
        size.height * 0.76,
      )
      ..lineTo(size.width + 10, size.height + 10)
      ..close();
    canvas.drawPath(pathB, fillB);

    final accent = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.52, size.height * 0.96),
        radius: size.width * 0.44,
      ),
      3.4,
      1.35,
      false,
      accent,
    );
  }

  @override
  bool shouldRepaint(covariant _FleetActionBackdropPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _FleetBusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.55, size.height * 0.88),
        width: size.width * 0.72,
        height: size.height * 0.12,
      ),
      shadow,
    );

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.22,
        size.width * 0.74,
        size.height * 0.50,
      ),
      Radius.circular(size.width * 0.12),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2DA5FF), Color(0xFF005DD7)],
      ).createShader(body.outerRect);
    canvas.drawRRect(body, bodyPaint);

    final sidePanel = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.56,
        size.height * 0.44,
        size.width * 0.29,
        size.height * 0.22,
      ),
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(sidePanel, Paint()..color = const Color(0xFF0E63CB));

    final roofLine = Paint()
      ..color = const Color(0xFF28BCFF)
      ..strokeWidth = size.height * 0.028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.22),
      Offset(size.width * 0.74, size.height * 0.22),
      roofLine,
    );

    final frontWindow = Path()
      ..moveTo(size.width * 0.26, size.height * 0.30)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.26,
        size.width * 0.31,
        size.height * 0.25,
      )
      ..lineTo(size.width * 0.52, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.59,
        size.height * 0.26,
        size.width * 0.60,
        size.height * 0.34,
      )
      ..lineTo(size.width * 0.60, size.height * 0.55)
      ..lineTo(size.width * 0.28, size.height * 0.55)
      ..close();
    canvas.drawPath(
      frontWindow,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xCC4F5C77), Color(0xE311182A)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final glassHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.28,
          size.height * 0.28,
          size.width * 0.05,
          size.height * 0.26,
        ),
        Radius.circular(size.width * 0.025),
      ),
      glassHighlight,
    );

    final windowPaint = Paint()..color = const Color(0xC7232E4D);
    final top = size.height * 0.30;
    final heightWindow = size.height * 0.16;
    for (var i = 0; i < 5; i++) {
      final left = size.width * (0.55 + (i * 0.063));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, size.width * 0.056, heightWindow),
          Radius.circular(size.width * 0.01),
        ),
        windowPaint,
      );
    }

    final bandPaint = Paint()..color = const Color(0xFF0A3778);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.24,
          size.height * 0.57,
          size.width * 0.23,
          size.height * 0.05,
        ),
        Radius.circular(size.width * 0.02),
      ),
      bandPaint,
    );

    final bumperPaint = Paint()..color = const Color(0xFF09306B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.18,
          size.height * 0.62,
          size.width * 0.30,
          size.height * 0.06,
        ),
        Radius.circular(size.width * 0.03),
      ),
      bumperPaint,
    );

    final mirrorPaint = Paint()..color = const Color(0xFF0B2C5E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.14,
          size.height * 0.36,
          size.width * 0.034,
          size.height * 0.11,
        ),
        Radius.circular(size.width * 0.012),
      ),
      mirrorPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.58,
          size.height * 0.36,
          size.width * 0.034,
          size.height * 0.11,
        ),
        Radius.circular(size.width * 0.012),
      ),
      mirrorPaint,
    );

    final mirrorArm = Paint()
      ..color = const Color(0xFF18489A)
      ..strokeWidth = size.height * 0.012
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.17, size.height * 0.39),
      Offset(size.width * 0.21, size.height * 0.35),
      mirrorArm,
    );
    canvas.drawLine(
      Offset(size.width * 0.58, size.height * 0.39),
      Offset(size.width * 0.54, size.height * 0.35),
      mirrorArm,
    );

    final lightPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFE4EEF8)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.22,
          size.height * 0.56,
          size.width * 0.055,
          size.height * 0.05,
        ),
        Radius.circular(size.width * 0.015),
      ),
      lightPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.46,
          size.height * 0.56,
          size.width * 0.055,
          size.height * 0.05,
        ),
        Radius.circular(size.width * 0.015),
      ),
      lightPaint,
    );

    final wheelShadow = Paint()..color = Colors.black.withValues(alpha: 0.35);
    final wheelR = size.width * 0.055;
    for (final dx in [size.width * 0.33, size.width * 0.70]) {
      canvas.drawCircle(
        Offset(dx, size.height * 0.73),
        wheelR * 1.08,
        wheelShadow,
      );
      canvas.drawCircle(
        Offset(dx, size.height * 0.72),
        wheelR,
        Paint()..color = const Color(0xFF33425F),
      );
      canvas.drawCircle(
        Offset(dx, size.height * 0.72),
        wheelR * 0.48,
        Paint()..color = const Color(0xFFD4D9E1),
      );
    }

    final accentPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = size.height * 0.016
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.20, size.height * 0.25),
      Offset(size.width * 0.23, size.height * 0.24),
      accentPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, size.height * 0.24),
      Offset(size.width * 0.42, size.height * 0.235),
      accentPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.51, size.height * 0.24),
      Offset(size.width * 0.535, size.height * 0.24),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
