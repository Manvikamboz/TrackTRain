import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/habit.dart';

class TrainWidget extends StatefulWidget {
  final TrainType trainType;
  final Color themeColor;
  final int streak;
  final bool isAnimated;
  final double height;

  const TrainWidget({
    super.key,
    required this.trainType,
    required this.themeColor,
    required this.streak,
    this.isAnimated = true,
    this.height = 120.0,
  });

  @override
  State<TrainWidget> createState() => _TrainWidgetState();
}

class _TrainWidgetState extends State<TrainWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.isAnimated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant TrainWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimated && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isAnimated && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Width of the train container:
    // Engine is roughly 110px. Couplers are 15px.
    // Each car is roughly 80px + 15px coupler.
    // Plus padding.
    final double trainWidth = 140.0 + (widget.streak * 95.0);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(trainWidth, widget.height),
          painter: TrainPainter(
            trainType: widget.trainType,
            themeColor: widget.themeColor,
            streak: widget.streak,
            animationValue: _controller.value,
          ),
        );
      },
    );
  }
}

class TrainPainter extends CustomPainter {
  final TrainType trainType;
  final Color themeColor;
  final int streak;
  final double animationValue;

  TrainPainter({
    required this.trainType,
    required this.themeColor,
    required this.streak,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double groundY = size.height - 25;
    
    // 1. Draw Track
    _drawTrack(canvas, size, groundY);

    // Calculate position from right to left (engine at right)
    // The engine's front bumper is at size.width - 15.
    final double engineFrontX = size.width - 20;
    final double engineWidth = 100.0;
    final double engineX = engineFrontX - engineWidth;

    // Bobbing offset to simulate movement
    final double bobbing = math.sin(animationValue * 2 * math.pi) * 1.5;
    
    // 2. Draw Engine
    _drawEngine(canvas, engineX, groundY, bobbing);

    // 3. Draw Cars
    double currentCarX = engineX - 15; // Starting point for first car coupler
    for (int i = 0; i < streak; i++) {
      final double carWidth = 80.0;
      final double carX = currentCarX - carWidth;
      
      // Coupler linking previous element to this car
      _drawCoupler(canvas, currentCarX, groundY - 10);
      
      // Individual car bobbing offset slightly out of phase for realism
      final double carBobbing = math.sin((animationValue + (i * 0.15)) * 2 * math.pi) * 1.5;
      _drawCar(canvas, carX, groundY, carBobbing, i);
      
      currentCarX = carX - 15; // Set up next coupler point
    }
  }

  void _drawTrack(Canvas canvas, Size size, double groundY) {
    final Paint railPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final Paint sleeperPaint = Paint()
      ..color = Colors.brown[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    // Draw sleepers (wooden ties)
    const double sleeperSpacing = 20.0;
    for (double x = 0; x < size.width; x += sleeperSpacing) {
      canvas.drawLine(
        Offset(x, groundY),
        Offset(x + 5, groundY + 8),
        sleeperPaint,
      );
    }

    // Top rail
    canvas.drawLine(
      Offset(0, groundY),
      Offset(size.width, groundY),
      railPaint,
    );

    // Bottom rail (parallel)
    canvas.drawLine(
      Offset(0, groundY + 4),
      Offset(size.width, groundY + 4),
      railPaint..strokeWidth = 2.0..color = Colors.grey[600]!,
    );
  }

  void _drawCoupler(Canvas canvas, double startX, double y) {
    final Paint couplerPaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Draw a small link chain/bar
    canvas.drawLine(Offset(startX, y), Offset(startX - 15, y), couplerPaint);
    canvas.drawCircle(Offset(startX - 7.5, y), 3.0, Paint()..color = Colors.grey[600]!);
  }

  void _drawEngine(Canvas canvas, double x, double groundY, double bobbing) {
    final double engineY = groundY - 35 + bobbing;
    final double engineWidth = 100.0;
    final double engineHeight = 35.0;

    final Paint bodyPaint = Paint()
      ..color = themeColor
      ..style = PaintingStyle.fill;

    final Paint darkPaint = Paint()
      ..color = Colors.grey[900]!
      ..style = PaintingStyle.fill;

    final Paint highlightPaint = Paint()
      ..color = themeColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    switch (trainType) {
      case TrainType.steam:
        // Boiler (cylinder)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 25, engineY + 8, 65, 22),
            const Radius.circular(4),
          ),
          bodyPaint,
        );
        // Cabin (back)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 5, engineY - 5, 25, 35),
            const Radius.circular(3),
          ),
          bodyPaint,
        );
        // Cabin Window
        canvas.drawRect(
          Rect.fromLTWH(x + 10, engineY + 0, 15, 12),
          Paint()..color = Colors.cyan[100]!,
        );
        // Cabin Roof
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 2, engineY - 8, 31, 4),
            const Radius.circular(1),
          ),
          darkPaint,
        );
        // Smokestack (chimney)
        canvas.drawRect(
          Rect.fromLTWH(x + 75, engineY - 3, 8, 12),
          darkPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 73, engineY - 6, 12, 3),
          bodyPaint,
        );
        // Cowcatcher (grill on front)
        final Path cowcatcher = Path()
          ..moveTo(x + 90, engineY + 28)
          ..lineTo(x + 100, engineY + 28)
          ..lineTo(x + 95, engineY + 18)
          ..close();
        canvas.drawPath(cowcatcher, darkPaint);

        // Smoke particles (animated puffs)
        _drawSmokePuffs(canvas, x + 79, engineY - 6);

        // Wheels (Steam has large wheels)
        final double wheelY = groundY - 8;
        final double wheelRotationAngle = animationValue * 2 * math.pi;

        _drawWheel(canvas, x + 20, wheelY, 12.0, wheelRotationAngle);
        _drawWheel(canvas, x + 48, wheelY, 12.0, wheelRotationAngle);
        _drawWheel(canvas, x + 76, wheelY, 8.0, wheelRotationAngle * 1.5);
        
        // Connecting rod
        final double rodYOffset = math.sin(wheelRotationAngle) * 5;
        final double rodXOffset = math.cos(wheelRotationAngle) * 5;
        canvas.drawLine(
          Offset(x + 20 + rodXOffset, wheelY + rodYOffset),
          Offset(x + 48 + rodXOffset, wheelY + rodYOffset),
          Paint()
            ..color = Colors.grey[300]!
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
        break;

      case TrainType.diesel:
        // Main blocky body
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 5, engineY - 3, 90, 33),
            const Radius.circular(5),
          ),
          bodyPaint,
        );
        // Windshield (facing forward/right)
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 75, engineY + 2, 15, 10),
            const Radius.circular(1),
          ),
          Paint()..color = Colors.cyan[100]!,
        );
        // Top cooling vents
        canvas.drawRect(Rect.fromLTWH(x + 20, engineY - 5, 20, 3), darkPaint);
        canvas.drawRect(Rect.fromLTWH(x + 50, engineY - 5, 15, 3), darkPaint);
        // Yellow warning stripes on nose
        final Paint stripePaint = Paint()
          ..color = Colors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5;
        canvas.drawLine(Offset(x + 90, engineY + 12), Offset(x + 95, engineY + 17), stripePaint);
        canvas.drawLine(Offset(x + 90, engineY + 18), Offset(x + 95, engineY + 23), stripePaint);
        
        // Front Headlight (glowing yellow circle)
        canvas.drawCircle(
          Offset(x + 94, engineY + 8),
          3.0,
          Paint()..color = Colors.yellow[300]!,
        );
        // Light cone beam (semi-transparent yellow path)
        final Path lightBeam = Path()
          ..moveTo(x + 94, engineY + 8)
          ..lineTo(x + 120, engineY - 2)
          ..lineTo(x + 120, engineY + 22)
          ..close();
        canvas.drawPath(lightBeam, Paint()..color = Colors.yellow.withOpacity(0.15));

        // Bogie wheels (Diesel has 2-axle trucks)
        _drawWheel(canvas, x + 18, groundY - 6, 7.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 34, groundY - 6, 7.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 66, groundY - 6, 7.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 82, groundY - 6, 7.0, animationValue * 2 * math.pi);
        break;

      case TrainType.bullet:
        // Aerodynamic streamlined nose body
        final Path bulletPath = Path()
          ..moveTo(x + 5, engineY + 30) // back bottom
          ..lineTo(x + 5, engineY + 2) // back top
          ..lineTo(x + 65, engineY + 2) // roof mid
          ..quadraticBezierTo(x + 85, engineY + 3, x + 93, engineY + 15) // nose curve top
          ..quadraticBezierTo(x + 98, engineY + 22, x + 99, engineY + 28) // nose curve bottom
          ..lineTo(x + 95, engineY + 30) // front bottom lip
          ..close();
        canvas.drawPath(bulletPath, bodyPaint);
        
        // Sleek horizontal stripe
        canvas.drawRect(
          Rect.fromLTWH(x + 5, engineY + 18, 70, 4),
          Paint()..color = Colors.white.withOpacity(0.7),
        );
        // Wrap windshield
        final Path glassPath = Path()
          ..moveTo(x + 70, engineY + 4)
          ..lineTo(x + 80, engineY + 4)
          ..lineTo(x + 85, engineY + 10)
          ..lineTo(x + 72, engineY + 10)
          ..close();
        canvas.drawPath(glassPath, Paint()..color = Colors.grey[800]!);

        // Side Skirt (covers wheels for aerodynamics)
        canvas.drawRect(
          Rect.fromLTWH(x + 10, engineY + 26, 75, 4),
          darkPaint,
        );

        // Small wheels peaking through skirts
        _drawWheel(canvas, x + 22, groundY - 5, 5.0, animationValue * 3 * math.pi);
        _drawWheel(canvas, x + 35, groundY - 5, 5.0, animationValue * 3 * math.pi);
        _drawWheel(canvas, x + 65, groundY - 5, 5.0, animationValue * 3 * math.pi);
        _drawWheel(canvas, x + 78, groundY - 5, 5.0, animationValue * 3 * math.pi);
        break;

      case TrainType.maglev:
        // Floating body - drawn higher off the ground, NO wheels
        final double maglevY = engineY - 5;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 5, maglevY, 90, 28),
            const Radius.circular(8),
          ),
          bodyPaint,
        );
        // Futuristic cockpit windshield
        final Path maglevWindshield = Path()
          ..moveTo(x + 72, maglevY + 3)
          ..lineTo(x + 88, maglevY + 3)
          ..lineTo(x + 93, maglevY + 14)
          ..lineTo(x + 76, maglevY + 14)
          ..close();
        canvas.drawPath(maglevWindshield, Paint()..color = Colors.cyanAccent.withOpacity(0.6));

        // Neon side lighting tube
        final double glowPulse = (math.sin(animationValue * 4 * math.pi) + 1.0) / 2.0; // Faster pulse
        final Paint neonGlow = Paint()
          ..color = themeColor.withOpacity(0.3 + (glowPulse * 0.4))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;
        canvas.drawLine(Offset(x + 10, maglevY + 20), Offset(x + 75, maglevY + 20), neonGlow);
        canvas.drawLine(
          Offset(x + 10, maglevY + 20),
          Offset(x + 75, maglevY + 20),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );

        // Magnetic Guide Rail and Levitation Sparks/Glow underneath
        canvas.drawRect(
          Rect.fromLTWH(x + 8, groundY - 8, 84, 4),
          darkPaint,
        );
        // Levitation glow
        final Rect levitationGlowRect = Rect.fromLTWH(x + 12, groundY - 14, 76, 6);
        final Paint levitationPaint = Paint()
          ..shader = LinearGradient(
            colors: [
              themeColor.withOpacity(0.0),
              themeColor.withOpacity(0.5 * (0.6 + glowPulse * 0.4)),
              themeColor.withOpacity(0.0)
            ],
          ).createShader(levitationGlowRect);
        canvas.drawRect(levitationGlowRect, levitationPaint);
        break;

      case TrainType.cyberpunk:
        // Custom cyber chassis with exposed pipes & batteries
        final double cyberY = engineY - 2;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 8, cyberY, 84, 30),
            const Radius.circular(4),
          ),
          darkPaint,
        );
        // Neon structural armor plates
        canvas.drawRect(Rect.fromLTWH(x + 15, cyberY + 2, 40, 10), bodyPaint);
        canvas.drawRect(Rect.fromLTWH(x + 60, cyberY + 2, 28, 24), bodyPaint);

        // Holographic windshield
        canvas.drawRect(
          Rect.fromLTWH(x + 74, cyberY + 6, 12, 10),
          Paint()..color = Colors.redAccent.withOpacity(0.7),
        );
        
        // Exposed engine core at the back/mid
        canvas.drawCircle(
          Offset(x + 35, cyberY + 18),
          6.0,
          Paint()..color = Colors.greenAccent[400]!,
        );
        // Core glow ring
        final double corePulse = (math.sin(animationValue * 5 * math.pi) + 1.0) / 2.0;
        canvas.drawCircle(
          Offset(x + 35, cyberY + 18),
          8.0 + corePulse * 3.0,
          Paint()
            ..color = Colors.greenAccent.withOpacity(0.25 * (1 - corePulse))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );

        // Cyberwheels (heavy futuristic hubless rims)
        _drawHublessWheel(canvas, x + 25, groundY - 7, 9.0);
        _drawHublessWheel(canvas, x + 70, groundY - 7, 9.0);
        break;
    }
  }

  void _drawSmokePuffs(Canvas canvas, double startX, double startY) {
    // 3 animated smoke puffs drifting up and left (backwards)
    final double anim = animationValue;
    for (int i = 0; i < 3; i++) {
      // Offset phase for each puff
      final double phase = (anim + (i / 3.0)) % 1.0;
      
      final double puffX = startX - (phase * 35);
      final double puffY = startY - (phase * 25) - (math.sin(phase * math.pi) * 5);
      final double puffRadius = 3.0 + (phase * 8.0);
      final double opacity = (1.0 - phase) * 0.5;

      final Paint puffPaint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(puffX, puffY), puffRadius, puffPaint);
    }
  }

  void _drawWheel(Canvas canvas, double cx, double cy, double radius, double rotationAngle) {
    final Paint metalPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.fill;

    final Paint rimPaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Tire
    canvas.drawCircle(Offset(cx, cy), radius, metalPaint);
    // Rim
    canvas.drawCircle(Offset(cx, cy), radius - 1.5, rimPaint);
    // Hub cap (center pin)
    canvas.drawCircle(Offset(cx, cy), radius * 0.3, Paint()..color = Colors.grey[600]!);

    // Spokes (drawn based on rotation angle to show spin)
    final Paint spokePaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final int numSpokes = radius > 10.0 ? 6 : 4;
    for (int i = 0; i < numSpokes; i++) {
      final double spokeAngle = rotationAngle + (i * (2 * math.pi / numSpokes));
      final double sx = cx + math.cos(spokeAngle) * (radius - 1.5);
      final double sy = cy + math.sin(spokeAngle) * (radius - 1.5);
      canvas.drawLine(Offset(cx, cy), Offset(sx, sy), spokePaint);
    }
  }

  void _drawHublessWheel(Canvas canvas, double cx, double cy, double radius) {
    // Cyberpunk style wheel (hollow center with outer glowing rim)
    final Paint tirePaint = Paint()
      ..color = Colors.grey[900]!
      ..style = PaintingStyle.fill;

    final Paint glowPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(Offset(cx, cy), radius, tirePaint);
    canvas.drawCircle(Offset(cx, cy), radius - 2.5, glowPaint);
    canvas.drawCircle(Offset(cx, cy), radius - 5.5, Paint()..color = Colors.transparent); // Hollow look
  }

  void _drawCar(Canvas canvas, double x, double groundY, double bobbing, int index) {
    final double carY = groundY - 32 + bobbing;
    final double carWidth = 80.0;
    final double carHeight = 22.0;

    final Paint bodyPaint = Paint()
      ..color = themeColor.withOpacity(0.85)
      ..style = PaintingStyle.fill;

    final Paint darkPaint = Paint()
      ..color = Colors.grey[900]!
      ..style = PaintingStyle.fill;

    // We alternate car design styles to make the train look lively
    final int carStyle = index % 3;

    switch (trainType) {
      case TrainType.steam:
        // Vintage Passenger Coach or Cargo Wagon
        if (carStyle == 0) {
          // Passenger coach: rounded top, multiple windows
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 2, carY - 4, carWidth - 4, carHeight + 6),
              const Radius.circular(4),
            ),
            bodyPaint,
          );
          // Roof
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 0, carY - 6, carWidth, 3),
              const Radius.circular(1),
            ),
            darkPaint,
          );
          // Windows
          final Paint windowPaint = Paint()..color = Colors.amber[100]!;
          canvas.drawRect(Rect.fromLTWH(x + 10, carY + 2, 10, 10), windowPaint);
          canvas.drawRect(Rect.fromLTWH(x + 25, carY + 2, 10, 10), windowPaint);
          canvas.drawRect(Rect.fromLTWH(x + 40, carY + 2, 10, 10), windowPaint);
          canvas.drawRect(Rect.fromLTWH(x + 55, carY + 2, 10, 10), windowPaint);
        } else if (carStyle == 1) {
          // Coal tender (first car behind steam engine usually, but we repeat it)
          canvas.drawPath(
            Path()
              ..moveTo(x + 5, carY + 24)
              ..lineTo(x + 75, carY + 24)
              ..lineTo(x + 75, carY + 2)
              ..lineTo(x + 55, carY + 2)
              ..lineTo(x + 45, carY + 8)
              ..lineTo(x + 5, carY + 8)
              ..close(),
            bodyPaint,
          );
          // Coal pile (black bumps on top)
          final Paint coalPaint = Paint()..color = Colors.grey[850]!;
          canvas.drawCircle(Offset(x + 20, carY + 6), 7.0, coalPaint);
          canvas.drawCircle(Offset(x + 35, carY + 4), 8.0, coalPaint);
          canvas.drawCircle(Offset(x + 48, carY + 6), 6.0, coalPaint);
        } else {
          // Caboose (vintage guard car with cupola on top)
          canvas.drawRect(Rect.fromLTWH(x + 8, carY - 2, carWidth - 16, carHeight + 8), bodyPaint);
          // Cupola (top cabin)
          canvas.drawRect(Rect.fromLTWH(x + 28, carY - 8, 24, 7), bodyPaint);
          canvas.drawRect(Rect.fromLTWH(x + 32, carY - 6, 16, 4), Paint()..color = Colors.cyan[100]!);
          // End balconies (handrails)
          final Paint railPaint = Paint()
            ..color = Colors.grey[400]!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawLine(Offset(x + 2, carY + 12), Offset(x + 8, carY + 12), railPaint);
          canvas.drawLine(Offset(x + 8, carY + 12), Offset(x + 8, carY + 24), railPaint);
          canvas.drawLine(Offset(x + 72, carY + 12), Offset(x + 78, carY + 12), railPaint);
          canvas.drawLine(Offset(x + 72, carY + 12), Offset(x + 72, carY + 24), railPaint);
        }

        // Classic spoke wheels
        _drawWheel(canvas, x + 16, groundY - 6, 7.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 64, groundY - 6, 7.0, animationValue * 2 * math.pi);
        break;

      case TrainType.diesel:
        // Industrial Cargo Cars
        if (carStyle == 0) {
          // Boxcar (freight storage)
          canvas.drawRect(Rect.fromLTWH(x + 3, carY - 2, carWidth - 6, carHeight + 8), bodyPaint);
          // Sliding doors indicator lines
          canvas.drawRect(
            Rect.fromLTWH(x + 28, carY + 2, 24, carHeight + 3),
            darkPaint..style = PaintingStyle.stroke..strokeWidth = 1.5,
          );
          // Ribbed lines on boxcar sides
          final Paint ribPaint = Paint()
            ..color = Colors.white.withOpacity(0.15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;
          for (double lx = x + 8; lx < x + 72; lx += 8) {
            if (lx < x + 28 || lx > x + 52) {
              canvas.drawLine(Offset(lx, carY), Offset(lx, carY + carHeight + 5), ribPaint);
            }
          }
        } else if (carStyle == 1) {
          // Liquid Tanker car
          // Cylindrical body
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 8, carY + 1, carWidth - 16, carHeight + 3),
              const Radius.circular(10),
            ),
            bodyPaint,
          );
          // Metal straps wrapping cylinder
          final Paint strapPaint = Paint()
            ..color = Colors.grey[400]!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;
          canvas.drawLine(Offset(x + 22, carY + 1), Offset(x + 22, carY + carHeight + 4), strapPaint);
          canvas.drawLine(Offset(x + 40, carY + 1), Offset(x + 40, carY + carHeight + 4), strapPaint);
          canvas.drawLine(Offset(x + 58, carY + 1), Offset(x + 58, carY + carHeight + 4), strapPaint);
          // Top hatch dome
          canvas.drawRect(Rect.fromLTWH(x + 35, carY - 3, 10, 4), darkPaint);
        } else {
          // Gondola car (open top carrying cargo)
          canvas.drawRect(Rect.fromLTWH(x + 4, carY + 6, carWidth - 8, carHeight), bodyPaint);
          // Wood planks/ore inside
          final Paint cargoPaint = Paint()..color = Colors.brown[400]!;
          canvas.drawOval(Rect.fromLTWH(x + 12, carY, 20, 10), cargoPaint);
          canvas.drawOval(Rect.fromLTWH(x + 28, carY - 2, 24, 12), cargoPaint..color = Colors.brown[300]!);
          canvas.drawOval(Rect.fromLTWH(x + 48, carY + 1, 20, 8), cargoPaint..color = Colors.brown[400]!);
        }

        // Heavy bogie wheels
        _drawWheel(canvas, x + 14, groundY - 5, 5.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 24, groundY - 5, 5.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 56, groundY - 5, 5.0, animationValue * 2 * math.pi);
        _drawWheel(canvas, x + 66, groundY - 5, 5.0, animationValue * 2 * math.pi);
        break;

      case TrainType.bullet:
        // Sleek aerodynamic passenger cars
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 2, carY + 1, carWidth - 4, carHeight + 4),
            const Radius.circular(4),
          ),
          bodyPaint,
        );
        // Roof line
        canvas.drawRect(Rect.fromLTWH(x + 2, carY - 1, carWidth - 4, 2), darkPaint);
        
        // Continuous dark tinted window glass strip
        canvas.drawRect(
          Rect.fromLTWH(x + 8, carY + 5, carWidth - 16, 6),
          Paint()..color = Colors.grey[900]!,
        );
        // Divider stripes inside window strip to represent individual windows
        final Paint panePaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        for (double wx = x + 18; wx < x + carWidth - 16; wx += 12) {
          canvas.drawLine(Offset(wx, carY + 5), Offset(wx, carY + 11), panePaint);
        }

        // Wheel cover skirt
        canvas.drawRect(Rect.fromLTWH(x + 8, carY + 21, carWidth - 16, 3), darkPaint);
        _drawWheel(canvas, x + 18, groundY - 5, 4.0, animationValue * 3 * math.pi);
        _drawWheel(canvas, x + 62, groundY - 5, 4.0, animationValue * 3 * math.pi);
        break;

      case TrainType.maglev:
        // Floating Pod Cars
        final double maglevY = carY - 4;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 4, maglevY, carWidth - 8, carHeight + 2),
            const Radius.circular(6),
          ),
          bodyPaint,
        );
        // Rounded oval futuristic window panels
        final Paint podWindow = Paint()..color = Colors.cyanAccent.withOpacity(0.3);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 12, maglevY + 4, 14, 8), const Radius.circular(3)), podWindow);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 33, maglevY + 4, 14, 8), const Radius.circular(3)), podWindow);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 54, maglevY + 4, 14, 8), const Radius.circular(3)), podWindow);

        // Lower magnetic strip
        canvas.drawRect(Rect.fromLTWH(x + 8, groundY - 8, carWidth - 16, 3), darkPaint);
        
        // Under-glow line
        final double glowPulse = (math.sin(animationValue * 4 * math.pi + (index * 0.5)) + 1.0) / 2.0;
        canvas.drawRect(
          Rect.fromLTWH(x + 12, groundY - 13, carWidth - 24, 3),
          Paint()..color = themeColor.withOpacity(0.3 + (glowPulse * 0.4)),
        );
        break;

      case TrainType.cyberpunk:
        // Glowing Neon Freight containers
        final double cyberY = carY - 1;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 4, cyberY, carWidth - 8, carHeight + 5),
            const Radius.circular(3),
          ),
          darkPaint,
        );

        if (carStyle == 0) {
          // Tech cargo (glowing circuit traces)
          final Paint tracePaint = Paint()
            ..color = themeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;
          canvas.drawRect(Rect.fromLTWH(x + 12, cyberY + 4, carWidth - 24, carHeight - 3), tracePaint);
          canvas.drawLine(Offset(x + 25, cyberY + 4), Offset(x + 35, cyberY + 12), tracePaint);
          canvas.drawLine(Offset(x + 35, cyberY + 12), Offset(x + 55, cyberY + 12), tracePaint);
        } else if (carStyle == 1) {
          // Plasma energy core cylinder
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 12, cyberY + 3, carWidth - 24, carHeight - 1),
              const Radius.circular(6),
            ),
            Paint()..color = Colors.blueGrey[850]!,
          );
          // Glowing liquid/plasma bar
          final double plasmaPulse = (math.sin(animationValue * 5 * math.pi + index) + 1.0) / 2.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 18, cyberY + 6, carWidth - 36, carHeight - 7),
              const Radius.circular(3),
            ),
            Paint()..color = themeColor.withOpacity(0.4 + plasmaPulse * 0.5),
          );
        } else {
          // Drone launcher deck
          canvas.drawRect(Rect.fromLTWH(x + 8, cyberY + 10, carWidth - 16, carHeight - 5), bodyPaint);
          // Tiny drone icon or wings on deck
          final Paint dronePaint = Paint()..color = Colors.orangeAccent;
          canvas.drawCircle(Offset(x + 40, cyberY + 6), 3.0, dronePaint);
          canvas.drawLine(Offset(x + 32, cyberY + 6), Offset(x + 48, cyberY + 6), dronePaint..strokeWidth = 1.0);
        }

        // Cyber hubless wheels
        _drawHublessWheel(canvas, x + 20, groundY - 7, 7.5);
        _drawHublessWheel(canvas, x + 60, groundY - 7, 7.5);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant TrainPainter oldDelegate) {
    return oldDelegate.trainType != trainType ||
        oldDelegate.themeColor != themeColor ||
        oldDelegate.streak != streak ||
        oldDelegate.animationValue != animationValue;
  }
}
