import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart' show Colors, Curves;
import '../../utils/constants.dart';
import '../agario_game.dart';
import '../../data/skin_data.dart';
import '../../data/models/skin_model.dart';

abstract class Cell extends PositionComponent with HasGameRef<AgarIoGame>, CollisionCallbacks {
  double mass;
  Color color;
  String name;
  String? skinId;
  
  Vector2 velocity = Vector2.zero();
  double mergeTimer = 0;
  int splitGroup;
  bool isBeingEaten = false;
  
  // Track time since last split for border thickness animation
  double timeSinceSplit = 100.0;

  Cell({
    required Vector2 position,
    required this.mass,
    required this.color,
    required this.name,
    this.skinId,
    required this.splitGroup,
  }) : super(position: position, anchor: Anchor.center);

  double get radius => sqrt(mass / pi) * 10;
  
  double get speed {
    double calculated = 2.2 * pow(mass, -0.439) * 130;
    return calculated.clamp(40.0, 520.0);
  }

  @override
  void onMount() {
    super.onMount();
    size = Vector2.all(radius * 2);
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (isBeingEaten) return;

    move(dt);

    // Update size and hitbox
    double currentRadius = radius;
    size = Vector2.all(currentRadius * 2);
    
    if (mergeTimer > 0) {
      mergeTimer -= dt;
    }
    
    timeSinceSplit += dt;
  }

  void move(double dt) {
    position += velocity * dt;
    
    // Clamp to map bounds
    position.x = position.x.clamp(0, MAP_SIZE);
    position.y = position.y.clamp(0, MAP_SIZE);
  }

  bool canEat(Cell other) {
    return mass >= other.mass * 1.1;
  }

  bool canMerge(Cell other) {
    return splitGroup == other.splitGroup && mergeTimer <= 0 && other.mergeTimer <= 0;
  }

  void absorbMass(double amount) {
    mass += amount;
  }

  // Performance: Cache TextPainters
  TextPainter? _namePainter;
  TextPainter? _massPainter;
  double _lastFontSize = 0;
  String _lastName = "";
  int _lastMassInt = 0;

  @override
  void render(Canvas canvas) {
    final double r = radius;
    final center = Offset(r, r);

    // 1. Draw filled circle
    final fillPaint = Paint()
      ..color = color.withOpacity(0.95)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, r, fillPaint);

    // 2. Skin
    if (skinId != null) {
      _renderSkin(canvas, r);
    }

    // Visual Polish: Pulse border red if larger cell is nearby
    bool atRisk = _checkIfAtRisk();
    Color borderColor = Colors.white;
    if (atRisk) {
      double pulse = (sin(gameRef.elapsedTime * 10) + 1) / 2;
      borderColor = Color.lerp(Colors.white, Colors.red, pulse)!;
    }

    // 3. Border
    double borderThickness = (timeSinceSplit < 1.0) ? 4.0 : 2.0;
    final borderPaint = Paint()
      ..color = borderColor.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderThickness;
    canvas.drawCircle(center, r, borderPaint);
    
    // ... rest of render
    _renderShine(canvas, r, center);
    _renderCellText(canvas, r);
  }

  bool _checkIfAtRisk() {
    // Only for player cells or bots to show warning
    final nearbyCells = gameRef.gameWorld.cells;
    for (final other in nearbyCells) {
      if (other == this || other.splitGroup == splitGroup) continue;
      if (other.mass > mass * 1.1 && position.distanceTo(other.position) < radius + other.radius + 100) {
        return true;
      }
    }
    return false;
  }

  void _renderShine(Canvas canvas, double r, Offset center) {
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * 0.6, r * 0.6),
        width: r * 0.8,
        height: r * 0.5,
      ),
      shinePaint,
    );
  }

  void _renderCellText(Canvas canvas, double r) {
    double fontSize = (r * 0.4).clamp(11.0, 32.0);
    
    // Performance: Only rebuild TextPainter when name or size changes
    if (_namePainter == null || _lastName != name || _lastFontSize != fontSize) {
      _lastName = name;
      _lastFontSize = fontSize;
      _namePainter = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            shadows: [const Shadow(blurRadius: 2, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    
    _namePainter!.paint(
      canvas,
      Offset(r - _namePainter!.width / 2, r - _namePainter!.height / 2),
    );

    if (mass > 200) {
      int massInt = mass.toInt();
      if (_massPainter == null || _lastMassInt != massInt || _lastFontSize != fontSize) {
        _lastMassInt = massInt;
        _massPainter = TextPainter(
          text: TextSpan(
            text: massInt.toString(),
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize * 0.7,
              shadows: [const Shadow(blurRadius: 2, color: Colors.black)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
      }
      _massPainter!.paint(
        canvas,
        Offset(r - _massPainter!.width / 2, r + _namePainter!.height / 2),
      );
    }
  }

  void _renderSkin(Canvas canvas, double r) {
    final skin = SkinData.getSkin(skinId);
    if (skin == null) return;

    final center = Offset(r, r);
    final path = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    canvas.save();
    canvas.clipPath(path);

    switch (skin.type) {
      case SkinType.color:
        // Already filled by the main circle, but we can override if skin specifies
        if (skin.primaryColor != null) {
          canvas.drawCircle(center, r, Paint()..color = skin.primaryColor!);
        }
        break;
      case SkinType.pattern:
        _drawPattern(canvas, r, skin);
        break;
      case SkinType.image:
        if (skin.imagePath != null) {
          final sprite = gameRef.images.fromCache(skin.imagePath!);
          canvas.drawImageRect(
            sprite,
            Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
            Rect.fromCircle(center: center, radius: r),
            Paint(),
          );
        }
        break;
      case SkinType.special:
        _drawSpecial(canvas, r, skin);
        break;
    }

    canvas.restore();
  }

  void _drawPattern(Canvas canvas, double r, SkinModel skin) {
    final primary = skin.primaryColor ?? color;
    final secondary = skin.secondaryColor ?? Colors.white;
    final center = Offset(r, r);

    if (skin.id == 'dots') {
      canvas.drawCircle(center, r, Paint()..color = primary);
      final dotPaint = Paint()..color = secondary.withOpacity(0.5);
      final spacing = r * 0.4;
      for (double x = 0; x < r * 2; x += spacing) {
        for (double y = 0; y < r * 2; y += spacing) {
          canvas.drawCircle(Offset(x, y), r * 0.05, dotPaint);
        }
      }
    } else if (skin.id == 'stripes') {
      canvas.drawCircle(center, r, Paint()..color = primary);
      final stripePaint = Paint()
        ..color = secondary.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.15;
      
      for (double i = -r; i < r * 3; i += r * 0.4) {
        canvas.drawLine(Offset(i, 0), Offset(i - r * 2, r * 2), stripePaint);
      }
    } else if (skin.id == 'gradient' || skin.type == SkinType.pattern) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [primary, secondary],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    }
  }

  void _drawSpecial(Canvas canvas, double r, SkinModel skin) {
    final center = Offset(r, r);
    if (skin.id == 'rainbow') {
      final paint = Paint()
        ..shader = SweepGradient(
          colors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple, Colors.red],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    } else if (skin.id == 'checkered') {
      final primary = skin.primaryColor ?? Colors.white;
      final secondary = skin.secondaryColor ?? Colors.black;
      final size = r * 0.3;
      for (double x = 0; x < r * 2; x += size) {
        for (double y = 0; y < r * 2; y += size) {
          final paint = Paint()..color = ((x / size).floor() + (y / size).floor()) % 2 == 0 ? primary : secondary;
          canvas.drawRect(Rect.fromLTWH(x, y, size, size), paint);
        }
      }
    }
    // Crown/Star would usually be an overlay/imageSkin
  }

}
