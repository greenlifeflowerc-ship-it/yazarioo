import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<BGCell> _cells = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    // Initialize random cells
    for (int i = 0; i < 12; i++) {
      _cells.add(BGCell(
        position: Offset(_random.nextDouble() * 400, _random.nextDouble() * 800),
        velocity: Offset(_random.nextDouble() * 2 - 1, _random.nextDouble() * 2 - 1) * 30,
        radius: 20 + _random.nextDouble() * 40,
        color: Colors.primaries[_random.nextInt(Colors.primaries.length)].withOpacity(0.3),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: BackgroundPainter(_cells, MediaQuery.of(context).size),
          size: Size.infinite,
        );
      },
    );
  }
}

class BGCell {
  Offset position;
  Offset velocity;
  double radius;
  Color color;

  BGCell({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.color,
  });

  void update(Size size, double dt) {
    position += velocity * dt;

    if (position.dx < -radius) position = Offset(size.width + radius, position.dy);
    if (position.dx > size.width + radius) position = Offset(-radius, position.dy);
    if (position.dy < -radius) position = Offset(position.dx, size.height + radius);
    if (position.dy > size.height + radius) position = Offset(position.dx, -radius);
  }
}

class BackgroundPainter extends CustomPainter {
  final List<BGCell> cells;
  final Size screenSize;
  static DateTime _lastTime = DateTime.now();

  BackgroundPainter(this.cells, this.screenSize);

  @override
  void paint(Canvas canvas, Size size) {
    final now = DateTime.now();
    final dt = now.difference(_lastTime).inMicroseconds / 1000000.0;
    _lastTime = now;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0A0A1A), Color(0xFF1A1A3E)],
      ).createShader(Offset.zero & size);
    
    canvas.drawRect(Offset.zero & size, bgPaint);

    for (var cell in cells) {
      cell.update(size, dt);
      final paint = Paint()..color = cell.color;
      canvas.drawCircle(cell.position, cell.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
