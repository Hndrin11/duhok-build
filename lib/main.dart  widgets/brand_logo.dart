
import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 72});

  final double height;

  static const Color gold = Color(0xFFD6AD55);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: height,
          height: height,
          child: CustomPaint(
            painter: _BrandLogoPainter(),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 9,
                children: [
                  const Text(
                    'NERWAY',
                    style: TextStyle(
                      color: gold,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                  Text(
                    'Created by Hndrin.M.Nerway',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 8,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              const Text(
                'DUHOK BUILD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BrandLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100;

    final goldPaint = Paint()
      ..color = BrandLogo.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final buildingPaint = Paint()
      ..color = BrandLogo.gold
      ..style = PaintingStyle.fill;

    // Architectural letter D
    final dPath = Path()
      ..moveTo(24 * s, 13 * s)
      ..lineTo(24 * s, 87 * s)
      ..lineTo(51 * s, 87 * s)
      ..cubicTo(
        94 * s, 87 * s,
        94 * s, 13 * s,
        51 * s, 13 * s,
      )
      ..close();

    canvas.drawPath(dPath, goldPaint);

    // Duhok mountain peaks
    final mountain = Path()
      ..moveTo(29 * s, 48 * s)
      ..lineTo(43 * s, 31 * s)
      ..lineTo(51 * s, 40 * s)
      ..lineTo(62 * s, 25 * s)
      ..lineTo(79 * s, 48 * s);

    canvas.drawPath(
      mountain,
      Paint()
        ..color = BrandLogo.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Modern buildings
    canvas.drawRect(
      Rect.fromLTWH(36 * s, 58 * s, 10 * s, 23 * s),
      buildingPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(49 * s, 51 * s, 13 * s, 30 * s),
      buildingPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(65 * s, 62 * s, 9 * s, 19 * s),
      buildingPaint,
    );

    // Building windows
    final windowPaint = Paint()
      ..color = const Color(0xFF252525)
      ..style = PaintingStyle.fill;

    for (int x = 0; x < 2; x++) {
      for (int y = 0; y < 3; y++) {
        canvas.drawRect(
          Rect.fromLTWH(
            (52 + x * 6) * s,
            (56 + y * 7) * s,
            2 * s,
            3 * s,
          ),
          windowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
