import 'dart:math' as math;
import 'package:flutter/material.dart';

class ThemeBackground extends StatelessWidget {
  final String themeId;
  final Widget child;

  const ThemeBackground({
    super.key,
    required this.themeId,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: BackgroundPainter(themeId: themeId),
          ),
        ),
        child,
      ],
    );
  }
}

class BackgroundPainter extends CustomPainter {
  final String themeId;

  BackgroundPainter({required this.themeId});

  @override
  void paint(Canvas canvas, Size size) {
    switch (themeId) {
      case 'neon_city':
        _paintNeonCity(canvas, size);
        break;
      case 'desert':
        _paintDesert(canvas, size);
        break;
      case 'space':
        _paintSpace(canvas, size);
        break;
      case 'mountains':
      default:
        _paintMountains(canvas, size);
        break;
    }
  }

  void _paintMountains(Canvas canvas, Size size) {
    // 1. Sky Gradient (Sunset)
    final Rect skyRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1A1B4B), // Midnight blue
          Color(0xFF352B5F), // Deep violet
          Color(0xFF5A2A75), // Plum
          Color(0xFFB54F5F), // Warm sunset rose
          Color(0xFFF2913D), // Sunset orange
        ],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. Glowing Sun
    final Paint sunPaint = Paint()
      ..color = const Color(0xFFFFE082).withOpacity(0.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.4), 45, sunPaint);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.4), 35, Paint()..color = Colors.white.withOpacity(0.9));

    // 3. Back Mountains (Silhouette)
    final Path backMtn = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.65)
      ..lineTo(size.width * 0.25, size.height * 0.45)
      ..lineTo(size.width * 0.45, size.height * 0.58)
      ..lineTo(size.width * 0.7, size.height * 0.4)
      ..lineTo(size.width * 0.85, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.38)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backMtn,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF452458), // Deep purple
            Color(0xFF26113A),
          ],
        ).createShader(skyRect),
    );

    // 4. Front Mountains
    final Path frontMtn = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.78)
      ..lineTo(size.width * 0.15, size.height * 0.62)
      ..lineTo(size.width * 0.38, size.height * 0.72)
      ..lineTo(size.width * 0.58, size.height * 0.54)
      ..lineTo(size.width * 0.8, size.height * 0.68)
      ..lineTo(size.width, size.height * 0.58)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      frontMtn,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2C133C),
            Color(0xFF140722), // Ground shadow
          ],
        ).createShader(skyRect),
    );

    // 5. Pine Trees Silhouettes (drawn simplified at bottom)
    final Paint treePaint = Paint()..color = const Color(0xFF0F0418);
    for (double x = 10; x < size.width; x += 35) {
      final double treeH = 15.0 + (x % 3 == 0 ? 10.0 : 4.0);
      final double y = size.height - 25; // ground level
      final Path tree = Path()
        ..moveTo(x, y)
        ..lineTo(x - 6, y)
        ..lineTo(x - 3, y - treeH * 0.4)
        ..lineTo(x - 5, y - treeH * 0.4)
        ..lineTo(x - 2, y - treeH * 0.7)
        ..lineTo(x - 4, y - treeH * 0.7)
        ..lineTo(x, y - treeH)
        ..lineTo(x + 4, y - treeH * 0.7)
        ..lineTo(x + 2, y - treeH * 0.7)
        ..lineTo(x + 5, y - treeH * 0.4)
        ..lineTo(x + 3, y - treeH * 0.4)
        ..lineTo(x + 6, y)
        ..close();
      canvas.drawPath(tree, treePaint);
    }
  }

  void _paintNeonCity(canvas, Size size) {
    // 1. Synthwave Sky Grid Gradient
    final Rect skyRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0A0314), // Dark space
          Color(0xFF140526),
          Color(0xFF2C023D), // Synthwave magenta
          Color(0xFF150A2F),
        ],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. Retro Grid Sun (Large orange/magenta sun with scan lines)
    final Offset sunCenter = Offset(size.width * 0.5, size.height * 0.45);
    const double sunRadius = 60.0;
    
    final Paint sunPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFF0055), // Hot pink
          Color(0xFFFF9900), // Neon orange
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius));
    
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);

    // Draw horizontal black grid slits to create the scan-line look
    final Paint slitPaint = Paint()..color = const Color(0xFF0A0314);
    for (double sy = sunCenter.dy - sunRadius + 20; sy < sunCenter.dy + sunRadius; sy += 10) {
      final double widthFactor = (sy - sunCenter.dy).abs() / sunRadius;
      final double slitHeight = 1.0 + (widthFactor * 4.0); // Slits wider near bottom
      canvas.drawRect(Rect.fromLTWH(sunCenter.dx - sunRadius, sy, sunRadius * 2, slitHeight), slitPaint);
    }

    // 3. Cyberpunk Skyscraper Silhouettes
    final Paint bldgPaint = Paint()..color = const Color(0xFF0B0418);
    final Paint windowPaint = Paint()..color = Colors.cyanAccent.withOpacity(0.5);

    final List<Map<String, double>> buildings = [
      {'x': 10, 'w': 35, 'h': 120},
      {'x': 50, 'w': 45, 'h': 180},
      {'x': 105, 'w': 30, 'h': 140},
      {'x': 140, 'w': 50, 'h': 210},
      {'x': 200, 'w': 40, 'h': 160},
      {'x': 245, 'w': 35, 'h': 110},
      {'x': 285, 'w': 55, 'h': 200},
      {'x': 345, 'w': 45, 'h': 150},
    ];

    // Scale buildings positions to fill the screen width
    final double scaleX = size.width / 400.0;

    for (var b in buildings) {
      final double bx = b['x']! * scaleX;
      final double bw = b['w']! * scaleX;
      final double bh = b['h']!;
      final double by = size.height - 25 - bh;

      // Draw building
      canvas.drawRect(Rect.fromLTWH(bx, by, bw, bh), bldgPaint);

      // Accent border neon light
      final Paint neonLine = Paint()
        ..color = (bx.toInt() % 2 == 0) ? Colors.pinkAccent : Colors.cyanAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset(bx, by), Offset(bx + bw, by), neonLine);

      // Draw windows (glowing grid)
      if (bh > 130) {
        for (double wx = bx + 4; wx < bx + bw - 4; wx += 8) {
          for (double wy = by + 10; wy < by + bh - 10; wy += 14) {
            if ((wx.toInt() + wy.toInt()) % 3 != 0) { // Random windows on
              canvas.drawRect(Rect.fromLTWH(wx, wy, 3, 5), windowPaint);
            }
          }
        }
      }
    }
  }

  void _paintDesert(Canvas canvas, Size size) {
    // 1. Desert Night Sky
    final Rect skyRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF020921), // Midnight sky
          Color(0xFF0F1A3C),
          Color(0xFF2A1C3C), // Warm horizon dust
        ],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. Stars
    final Paint starPaint = Paint()..color = Colors.white.withOpacity(0.6);
    final math.Random random = math.Random(77);
    for (int i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * 0.55),
        random.nextDouble() * 1.5,
        starPaint,
      );
    }

    // 3. Moon
    final Offset moonCenter = Offset(size.width * 0.2, size.height * 0.25);
    canvas.drawCircle(moonCenter, 20, Paint()..color = const Color(0xFFFFFDE7));
    // Moon shadow mask to make it crescent
    canvas.drawCircle(Offset(moonCenter.dx + 6, moonCenter.dy - 3), 18, Paint()..color = const Color(0xFF020921));

    // 4. Distant Sand Dunes
    final Path backDune = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.58, size.width * 0.65, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.78, size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(backDune, Paint()..color = const Color(0xFF1F102C));

    // 5. Front Sand Dunes
    final Path frontDune = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.86, size.width * 0.5, size.height * 0.76)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.65, size.width, size.height * 0.8)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontDune, Paint()..color = const Color(0xFF13061C));

    // 6. Cactus Silhouettes
    final Paint cactusPaint = Paint()..color = const Color(0xFF08020D);
    final List<Offset> cacti = [
      Offset(size.width * 0.15, size.height * 0.8),
      Offset(size.width * 0.78, size.height * 0.71),
    ];
    for (var pos in cacti) {
      final double cx = pos.dx;
      final double cy = pos.dy;
      // Main trunk
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 3, cy - 30, 6, 30), const Radius.circular(3)), cactusPaint);
      // Left arm
      canvas.drawPath(
        Path()
          ..moveTo(cx - 3, cy - 18)
          ..lineTo(cx - 10, cy - 18)
          ..lineTo(cx - 10, cy - 26)
          ..lineTo(cx - 7, cy - 26)
          ..lineTo(cx - 7, cy - 21)
          ..lineTo(cx - 3, cy - 21)
          ..close(),
        cactusPaint,
      );
      // Right arm
      canvas.drawPath(
        Path()
          ..moveTo(cx + 3, cy - 12)
          ..lineTo(cx + 8, cy - 12)
          ..lineTo(cx + 8, cy - 22)
          ..lineTo(cx + 5, cy - 22)
          ..lineTo(cx + 5, cy - 15)
          ..lineTo(cx + 3, cy - 15)
          ..close(),
        cactusPaint,
      );
    }
  }

  void _paintSpace(Canvas canvas, Size size) {
    // 1. Nebula gradient
    final Rect skyRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF03030A),
          Color(0xFF080B26),
          Color(0xFF1F0525), // Violet nebula
          Color(0xFF051C2C), // Teal nebula
          Color(0xFF03030A),
        ],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // 2. Stars & Clusters
    final math.Random random = math.Random(101);
    final Paint starPaint = Paint()..color = Colors.white;
    for (int i = 0; i < 50; i++) {
      final double radius = random.nextDouble() * 1.8;
      final double opacity = 0.2 + random.nextDouble() * 0.8;
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * 0.7),
        radius,
        starPaint..color = Colors.white.withOpacity(opacity),
      );
    }

    // Glowing space particles (nebula clouds)
    for (int i = 0; i < 3; i++) {
      final double cloudX = random.nextDouble() * size.width;
      final double cloudY = random.nextDouble() * size.height * 0.4;
      final double cloudR = 40.0 + random.nextDouble() * 50.0;
      final Color cloudColor = i % 2 == 0 ? Colors.purpleAccent : Colors.cyanAccent;
      
      canvas.drawCircle(
        Offset(cloudX, cloudY),
        cloudR,
        Paint()
          ..color = cloudColor.withOpacity(0.04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      );
    }

    // 3. Giant Planet with Rings
    final Offset planetCenter = Offset(size.width * 0.8, size.height * 0.22);
    final Paint planetPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF00E5FF), // Cyan core
          Color(0xFF12053D), // Deep indigo
        ],
      ).createShader(Rect.fromCircle(center: planetCenter, radius: 25));
    canvas.drawCircle(planetCenter, 22, planetPaint);

    // Ring (drawn as skewed oval path)
    final Paint ringPaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.save();
    canvas.translate(planetCenter.dx, planetCenter.dy);
    canvas.rotate(-math.pi / 8);
    canvas.drawOval(const Rect.fromLTRB(-38, -6, 38, 6), ringPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) {
    return oldDelegate.themeId != themeId;
  }
}
