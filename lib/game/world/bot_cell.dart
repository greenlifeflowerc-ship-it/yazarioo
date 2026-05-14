import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import 'cell.dart';
import '../modes/offline_manager.dart';

enum BotState { wander, chase, flee, splitAttack, feedVirus }

class BotCell extends Cell {
  BotState state = BotState.wander;
  PositionComponent? target;
  double behaviorTimer = 0;
  Vector2? targetPosition;
  
  // Reference to other pieces if bot splits
  final List<BotCell> botGroup;

  BotCell({
    required Vector2 position,
    required double mass,
    required Color color,
    required String name,
    required int splitGroup,
    required this.botGroup,
  }) : super(
          position: position,
          mass: mass,
          color: color,
          name: name,
          splitGroup: splitGroup,
        ) {
    if (!botGroup.contains(this)) {
      botGroup.add(this);
    }
  }

  @override
  void update(double dt) {
    // The actual state switching and target selection is handled by BotAISystem
    // but the individual movement execution is here.
    
    _executeMovement(dt);
    super.update(dt);
    
    behaviorTimer += dt;
    
    // Handle internal group collisions (drift/merge) similar to PlayerCell
    _handleGroupInteractions(dt);
  }

  void _executeMovement(double dt) {
    if (targetPosition != null) {
      Vector2 direction = (targetPosition! - position).normalized();
      velocity = direction * speed;
    } else {
      // If no target, slow down or keep moving in wander direction
      if (velocity.length == 0) {
        velocity = Vector2(1, 0) * speed; // Default direction
      }
    }
  }

  void _handleGroupInteractions(double dt) {
    for (final other in botGroup) {
      if (other == this) continue;

      double dist = position.distanceTo(other.position);
      double combinedRadius = radius + other.radius;

      if (canMerge(other)) {
        if (dist < radius) {
          if (mass >= other.mass) {
            absorbMass(other.mass);
            other.removeFromParent();
          }
        } else {
          Vector2 attraction = (other.position - position).normalized();
          position.add(attraction * speed * 0.5 * dt);
        }
      } else {
        if (dist < combinedRadius) {
          Vector2 push = (position - other.position).normalized();
          position.add(push * speed * 0.2 * dt);
        }
      }
    }
  }

  @override
  void onRemove() {
    botGroup.remove(this);
    if (botGroup.isEmpty && !gameRef.isOnline) {
      final offlineManager = gameRef.findByKey<OfflineManager>(ComponentKey.str('offline_manager'));
      offlineManager?.notifyBotDeath(splitGroup);
    }
    super.onRemove();
  }
  
  @override
  void render(Canvas canvas) {
    // Similar to PlayerCell, show name only on largest piece
    bool isLargest = botGroup.every((cell) => cell.mass <= mass);
    if (isLargest) {
      super.render(canvas);
    } else {
       _renderBody(canvas);
    }
  }

  void _renderBody(Canvas canvas) {
    final double r = radius;
    final center = Offset(r, r);

    final fillPaint = Paint()
      ..color = color.withOpacity(0.95)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, r, fillPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (timeSinceSplit < 1.0) ? 4.0 : 2.0;
    canvas.drawCircle(center, r, borderPaint);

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
}
