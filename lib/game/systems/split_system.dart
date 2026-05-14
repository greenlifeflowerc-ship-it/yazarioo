import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';

class SplitSystem {
  void performSplit(PlayerCell playerPiece, Vector2 direction) {
    final game = playerPiece.gameRef;
    final myCells = playerPiece.myCells;

    // 1. Get eligible cells (mass >= 35.0)
    final eligibleCells = myCells.where((c) => c.mass >= MIN_SPLIT_MASS).toList();
    
    // Sort largest first
    eligibleCells.sort((a, b) => b.mass.compareTo(a.mass));

    for (final parent in eligibleCells) {
      // 2. Max cells limit (16)
      if (myCells.length >= MAX_SPLITS) break;

      final originalMass = parent.mass;
      final newMass = (originalMass / 2).floorToDouble();
      final remainingMass = (originalMass / 2).ceilToDouble();

      // a. Divide mass
      parent.mass = remainingMass;
      parent.timeSinceSplit = 0; // Trigger thicker border

      // b. Create new cell
      final spawnOffset = direction * parent.radius;
      final newCell = PlayerCell(
        position: parent.position + spawnOffset,
        mass: newMass,
        color: parent.color,
        name: parent.name,
        splitGroup: parent.splitGroup,
        myCells: myCells,
        skinId: parent.skinId,
      );

      // velocity = direction * SPLIT_LAUNCH_SPEED (730 units/sec)
      newCell.velocity = direction * SPLIT_LAUNCH_SPEED;
      
      // mergeTimer = 30 + (newMass * 0.02)
      final mTimer = calculateMergeTime(newMass);
      newCell.mergeTimer = mTimer;
      parent.mergeTimer = mTimer; // Reset parent merge timer too

      // c. Original cell: slight boost
      parent.velocity += direction * 200;

      // Add to world
      game.gameWorld.addCell(newCell);

      // Animations
      // White flash on parent
      parent.add(
        OpacityEffect.to(
          1.0,
          EffectController(duration: 0.1),
        )..onComplete = () {
           // This is just a placeholder logic for flash
        }
      );
      
      // Launched cell: scale bounce 1.2 -> 1.0
      newCell.scale = Vector2.all(1.2);
      newCell.add(ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.3, curve: Curves.elasticOut)));

      // 4. Play sound
      FlameAudio.play('split.mp3', volume: 0.5);
    }
  }

  void update(double dt, AgarIoGame game) {
    // We only handle merge logic here for the local player's group
    // In a real game, this might run for all split groups (bots, etc.)
    final player = game.localPlayer;
    final myCells = player.myCells;

    for (int i = 0; i < myCells.length; i++) {
      final cellA = myCells[i];
      
      for (int j = i + 1; j < myCells.length; j++) {
        final cellB = myCells[j];

        double dist = cellA.position.distanceTo(cellB.position);
        
        // Merge Logic
        if (cellA.mergeTimer <= 0 && cellB.mergeTimer <= 0) {
          double combinedRadius = cellA.radius + cellB.radius;
          // Overlap check (distance < larger.radius is quite aggressive, usually use a ratio)
          double overlapThreshold = max(cellA.radius, cellB.radius);
          
          if (dist < overlapThreshold) {
            // Larger absorbs smaller
            if (cellA.mass >= cellB.mass) {
              _merge(cellA, cellB);
            } else {
              _merge(cellB, cellA);
            }
            // Since we removed a cell, we need to break or adjust indices. 
            // Simple approach: restart or return and let next frame handle more
            return; 
          }
        } else {
          // Attraction logic (if can't merge yet)
          // attractionForce = normalize(other.position - self.position) * 0.05 * dt * mass
          _applyAttraction(cellA, cellB, dt);
          _applyAttraction(cellB, cellA, dt);
        }
      }
    }
  }

  void _merge(PlayerCell winner, PlayerCell loser) {
    winner.absorbMass(loser.mass);
    loser.removeFromParent();
    
    // Merge animation: pulse 1.0 -> 1.1 -> 1.0
    winner.add(
      SequenceEffect([
        ScaleEffect.to(Vector2.all(1.1), EffectController(duration: 0.2)),
        ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.2)),
      ])
    );

    FlameAudio.play('merge.mp3', volume: 0.4);
  }

  void _applyAttraction(PlayerCell self, PlayerCell other, double dt) {
    Vector2 dir = (other.position - self.position).normalized();
    // attractionForce = dir * 0.05 * dt * mass (Simplified from prompt to fit physics)
    self.position.add(dir * (0.05 * self.mass * dt));
  }
}
