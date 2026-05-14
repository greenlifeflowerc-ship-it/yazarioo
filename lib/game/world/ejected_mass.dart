import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';
import 'virus.dart';

class EjectedMass extends PositionComponent with HasGameRef<AgarIoGame>, CollisionCallbacks {
  final Color color;
  final Vector2 velocity;
  final int ownerId;
  double mass = EJECT_MASS;
  double _lifeTime = 0;
  bool _isMoving = true;

  EjectedMass({
    required Vector2 position,
    required this.color,
    required this.velocity,
    required this.ownerId,
  }) : super(
          position: position,
          size: Vector2.all(massToRadius(EJECT_MASS) * 2),
          anchor: Anchor.center,
        );

  @override
  void onMount() {
    super.onMount();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lifeTime += dt;

    if (_lifeTime > 30.0) {
      removeFromParent();
      return;
    }

    if (_isMoving) {
      // Deceleration: velocity *= 0.88 (per frame behavior at 60fps)
      velocity.scale(pow(0.88, dt * 60)); 
      
      if (velocity.length < 5.0) {
        velocity.setZero();
        _isMoving = false;
      } else {
        position.add(velocity * dt);
      }
    }

    // Keep within map bounds
    position.x = position.x.clamp(0, MAP_SIZE);
    position.y = position.y.clamp(0, MAP_SIZE);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    
    if (other is Virus) {
      // Virus feeding logic
      other.consumeEjectedMass(velocity.normalized());
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final double r = massToRadius(mass);
    final paint = Paint()..color = color;
    canvas.drawCircle(Offset(r, r), r, paint);
    
    // White shine dot
    final shinePaint = Paint()..color = const Color(0x99FFFFFF);
    canvas.drawCircle(Offset(r * 0.7, r * 0.7), r * 0.25, shinePaint);
  }
}
