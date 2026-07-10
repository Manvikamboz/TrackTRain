import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiParticle {
  double x;
  double y;
  double vx;
  double vy;
  double angle;
  double spin;
  double scale;
  final Color color;
  final int shapeType; // 0: square, 1: circle, 2: triangle, 3: star

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.angle,
    required this.spin,
    required this.scale,
    required this.color,
    required this.shapeType,
  });

  void update(double gravity, double friction) {
    x += vx;
    y += vy;
    vy += gravity;
    vx *= friction;
    vy *= friction;
    angle += spin;
  }
}

class ConfettiBlastWidget extends StatefulWidget {
  final Widget child;
  final bool trigger;
  final Color blastColor;

  const ConfettiBlastWidget({
    super.key,
    required this.child,
    required this.trigger,
    this.blastColor = Colors.deepPurpleAccent,
  });

  @override
  State<ConfettiBlastWidget> createState() => _ConfettiBlastWidgetState();
}

class _ConfettiBlastWidgetState extends State<ConfettiBlastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  final List<ConfettiParticle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animController.addListener(() {
      _updateParticles();
    });
  }

  @override
  void didUpdateWidget(covariant ConfettiBlastWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _spawnBlast();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _spawnBlast() {
    _particles.clear();
    
    // Vibrant, neon-themed colors for confetti
    final List<Color> colors = [
      widget.blastColor,
      Colors.pinkAccent,
      Colors.cyanAccent,
      Colors.yellowAccent,
      Colors.orangeAccent,
      Colors.greenAccent,
      Colors.purpleAccent,
    ];

    // Spawn 35 particles radiating outwards
    for (int i = 0; i < 35; i++) {
      final double angle = _random.nextDouble() * 2 * math.pi;
      final double speed = 3.0 + _random.nextDouble() * 7.0;
      
      _particles.add(
        ConfettiParticle(
          x: 0.0, // center
          y: 0.0, // center
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 2.0, // bias slightly upward
          angle: _random.nextDouble() * 2 * math.pi,
          spin: (_random.nextDouble() - 0.5) * 0.4,
          scale: 0.5 + _random.nextDouble() * 0.7,
          color: colors[_random.nextInt(colors.length)],
          shapeType: _random.nextInt(4),
        ),
      );
    }

    _animController.forward(from: 0.0);
  }

  void _updateParticles() {
    // Gravity pulls down, air friction slows down expansion
    const double gravity = 0.28;
    const double friction = 0.96;

    for (var particle in _particles) {
      particle.update(gravity, friction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        if (_animController.isAnimating)
          IgnorePointer(
            child: CustomPaint(
              painter: ConfettiPainter(
                particles: _particles,
                progress: _animController.value,
              ),
            ),
          ),
      ],
    );
  }
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double progress;

  ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double opacity = 1.0 - progress;

    for (var p in particles) {
      final Paint paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.angle);
      canvas.scale(p.scale);

      final double sz = 8.0;

      switch (p.shapeType) {
        case 0:
          // Square/Rectangle
          canvas.drawRect(Rect.fromLTWH(-sz / 2, -sz / 2, sz, sz), paint);
          break;
        case 1:
          // Circle
          canvas.drawCircle(Offset.zero, sz / 2, paint);
          break;
        case 2:
          // Triangle
          final Path triangle = Path()
            ..moveTo(0, -sz / 2)
            ..lineTo(sz / 2, sz / 2)
            ..lineTo(-sz / 2, sz / 2)
            ..close();
          canvas.drawPath(triangle, paint);
          break;
        case 3:
          // Star (simple 4-point spark)
          final Path spark = Path()
            ..moveTo(0, -sz)
            ..quadraticBezierTo(0, 0, sz, 0)
            ..quadraticBezierTo(0, 0, 0, sz)
            ..quadraticBezierTo(0, 0, -sz, 0)
            ..quadraticBezierTo(0, 0, 0, -sz)
            ..close();
          canvas.drawPath(spark, paint);
          break;
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
