import 'dart:math';
import 'package:flutter/material.dart';

class FireworksAnimation extends StatefulWidget {
  const FireworksAnimation({super.key});

  @override
  State<FireworksAnimation> createState() => _FireworksAnimationState();
}

class _FireworksAnimationState extends State<FireworksAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Firework> _fireworks = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _controller.addListener(_updateFireworks);
  }

  void _updateFireworks() {
    if (_random.nextDouble() < 0.1) {
      _fireworks.add(
        Firework(
          Offset(
            _random.nextDouble() * 300 + 50,
            _random.nextDouble() * 300 + 50,
          ),
          _randomColor(),
        ),
      );
    }

    for (var firework in _fireworks) {
      firework.update();
    }

    _fireworks.removeWhere((f) => f.isDead);
    setState(() {});
  }

  Color _randomColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.cyan,
      const Color(0xFFFFD700), // Gold
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: FireworksPainter(_fireworks),
      size: Size.infinite,
    );
  }
}

class Firework {
  final Offset position;
  final Color color;
  final List<Particle> particles = [];
  bool isDead = false;
  int lifetime = 0;

  Firework(this.position, this.color) {
    for (int i = 0; i < 30; i++) {
      particles.add(Particle(position, color));
    }
  }

  void update() {
    lifetime++;
    for (var p in particles) {
      p.update();
    }
    if (lifetime > 50) {
      isDead = true;
    }
  }
}

class Particle {
  Offset position;
  Offset velocity;
  final Color color;
  double opacity = 1.0;
  final double size;

  Particle(this.position, this.color)
    : velocity = Offset(
        (Random().nextDouble() - 0.5) * 8,
        (Random().nextDouble() - 0.5) * 8,
      ),
      size = Random().nextDouble() * 4 + 2;

  void update() {
    position += velocity;
    velocity = Offset(velocity.dx, velocity.dy + 0.1); // Gravity
    opacity -= 0.02;
    if (opacity < 0) opacity = 0;
  }
}

class FireworksPainter extends CustomPainter {
  final List<Firework> fireworks;

  FireworksPainter(this.fireworks);

  @override
  void paint(Canvas canvas, Size size) {
    for (var firework in fireworks) {
      for (var p in firework.particles) {
        if (p.opacity <= 0) continue;
        final paint = Paint()
          ..color = p.color.withValues(alpha: p.opacity)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p.position, p.size, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}




