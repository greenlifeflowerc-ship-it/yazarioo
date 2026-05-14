import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../utils/constants.dart';
import 'cell.dart';

class PlayerCell extends Cell {
  Vector2 targetPosition = Vector2.zero();
  
  // Reference to all cells belonging to this player
  final List<PlayerCell> myCells;

  PlayerCell({
    required Vector2 position,
    required double mass,
    required Color color,
    required String name,
    required int splitGroup,
    required this.myCells,
    String? skinId,
  }) : super(
          position: position,
          mass: mass,
          color: color,
          name: name,
          splitGroup: splitGroup,
          skinId: skinId,
        ) {
    if (!myCells.contains(this)) {
      myCells.add(this);
    }
  }

  double get totalMass => myCells.fold(0, (sum, cell) => sum + cell.mass);

  @override
  void update(double dt) {
    // 1. Handle Movement Direction from Joystick/Target
    if (targetPosition != Vector2.zero()) {
      Vector2 direction = (targetPosition - position).normalized();
      velocity = direction * speed;
    }

    super.update(dt);

    // 2. Attraction/Drift Logic
    _handleCellInteractions(dt);
  }

  void _handleCellInteractions(double dt) {
    for (final other in myCells) {
      if (other == this) continue;

      double dist = position.distanceTo(other.position);
      double combinedRadius = radius + other.radius;

      if (canMerge(other)) {
        // 3. Auto-merge logic: Overlapping cells merge
        if (dist < radius) {
          // Largest absorbs smaller
          if (mass >= other.mass) {
            absorbMass(other.mass);
            other.removeFromParent();
          }
        } else {
          // Attract towards each other to facilitate merging
          Vector2 attraction = (other.position - position).normalized();
          position.add(attraction * speed * 0.5 * dt);
        }
      } else {
        // 4. Drift/Avoidance logic: Cells can't merge yet but stay near
        if (dist < combinedRadius) {
          // Push away slightly to prevent total overlap while mergeTimer > 0
          Vector2 push = (position - other.position).normalized();
          position.add(push * speed * 0.2 * dt);
        }
        
        // Slight drift towards common center of mass (optional but feels better)
        // This keeps the cluster together.
      }
    }
  }

  @override
  void onRemove() {
    myCells.remove(this);
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    // Only render name on the largest cell piece
    bool isLargest = myCells.every((cell) => cell.mass <= mass);
    
    if (isLargest) {
      super.render(canvas);
    } else {
      // Render without name/mass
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

  void split() {
    if (mass < MIN_SPLIT_MASS * 2 || myCells.length >= MAX_SPLITS) return;

    double halfMass = mass / 2;
    mass = halfMass;
    timeSinceSplit = 0;

    // Create new cell piece
    // The velocity of the new piece should be boosted in the direction of movement
    Vector2 boostDir = velocity.normalized();
    if (boostDir.length == 0) boostDir = Vector2(1, 0);

    final newCell = PlayerCell(
      position: position.clone(),
      mass: halfMass,
      color: color,
      name: name,
      splitGroup: splitGroup,
      myCells: myCells,
      skinId: skinId,
    );
    
    newCell.velocity = boostDir * 800; // Initial split boost
    newCell.mergeTimer = calculateMergeTime(halfMass);
    mergeTimer = calculateMergeTime(halfMass);

    gameRef.gameWorld.addCell(newCell);
  }

  void eject() {
    if (mass < EJECT_MASS_MIN) return;
    
    // Joystick direction for ejection
    Vector2 ejectDir = gameRef.joystickDirection.clone();
    if (ejectDir.length == 0) {
      // Default to current velocity direction or right
      ejectDir = velocity.normalized();
      if (ejectDir.length == 0) ejectDir = Vector2(1, 0);
    }

    // Reduce mass by EJECT_LOSS (16), but the pellet only has EJECT_MASS (12)
    mass -= EJECT_LOSS;

    final ejected = EjectedMass(
      position: position + ejectDir * radius,
      color: color,
      velocity: ejectDir * EJECT_LAUNCH_SPEED,
    );
    
    gameRef.gameWorld.add(ejected);
    gameRef.gameWorld.ejectedMasses.add(ejected);
    
    // Sound effect
    // FlameAudio.play('eject.mp3', volume: 0.3);
  }
}
