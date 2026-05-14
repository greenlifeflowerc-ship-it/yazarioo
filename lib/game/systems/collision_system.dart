import 'dart:math';
import 'package:flame/components.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';
import '../world/cell.dart';
import '../world/player_cell.dart';
import '../world/pellet.dart';
import '../world/virus.dart';
import '../world/ejected_mass.dart';
import '../modes/teams_mode.dart';

class CollisionSystem with HasGameRef<AgarIoGame> {
  // Spatial hash: divide map into 200x200 cells
  static const double gridSize = MAP_SIZE / 200.0; 
  final Map<String, List<Component>> _grid = {};

  double _leaderboardTimer = 0;

  void update(double dt, AgarIoGame game) {
    _updateSpatialHash(game);
    _handleCollisions(game);
    
    _leaderboardTimer += dt;
    if (_leaderboardTimer >= 0.5) {
      _updateLeaderboard(game);
      _leaderboardTimer = 0;
    }
  }

  void _updateSpatialHash(AgarIoGame game) {
    _grid.clear();
    final world = game.gameWorld;

    void addToGrid(PositionComponent comp) {
      // For spatial hash, we add to all cells that the component's radius covers
      double radius = 0;
      if (comp is Cell) radius = comp.radius;
      else if (comp is Virus) radius = VIRUS_RADIUS;
      else if (comp is Pellet) radius = 5.0;
      else if (comp is EjectedMass) radius = massToRadius(EJECT_MASS);

      int minX = ((comp.position.x - radius) / gridSize).floor();
      int maxX = ((comp.position.x + radius) / gridSize).floor();
      int minY = ((comp.position.y - radius) / gridSize).floor();
      int maxY = ((comp.position.y + radius) / gridSize).floor();

      for (int x = minX; x <= maxX; x++) {
        for (int y = minY; y <= maxY; y++) {
          final key = "$x,$y";
          _grid.putIfAbsent(key, () => []).add(comp);
        }
      }
    }

    // Process all entities
    for (var pellet in world.pellets) addToGrid(pellet);
    for (var virus in world.viruses) addToGrid(virus);
    for (var ejected in world.ejectedMasses) addToGrid(ejected);
    for (var cell in world.cells) addToGrid(cell);
  }

  void _handleCollisions(AgarIoGame game) {
    final world = game.gameWorld;
    
    for (final cell in world.cells) {
      if (cell.isBeingEaten || cell.isRemoved) continue;

      final key = "${(cell.position.x / gridSize).floor()},${(cell.position.y / gridSize).floor()}";
      final potentialColliders = _grid[key];
      if (potentialColliders == null) continue;

      for (final other in potentialColliders) {
        if (other == cell || (other is PositionComponent && other.isRemoved)) continue;

        if (other is Pellet) {
          _checkPelletCollision(cell, other);
        } else if (other is EjectedMass) {
          _checkEjectedMassCollision(cell, other);
        } else if (other is Virus) {
          _checkVirusCollision(cell, other);
        } else if (other is Cell) {
          _checkCellCollision(cell, other);
        }
      }
    }
  }

  void _checkPelletCollision(Cell cell, Pellet pellet) {
    if (pellet.isEaten) return;
    double dist = cell.position.distanceTo(pellet.position);
    // Cell eats pellet if: cell.radius > pellet.radius AND overlap
    if (dist < cell.radius) {
      cell.absorbMass(pellet.massValue);
      pellet.eat();
    }
  }

  void _checkEjectedMassCollision(Cell cell, EjectedMass ejected) {
    if (ejected.isRemoved) return;
    double dist = cell.position.distanceTo(ejected.position);
    // Cell eats ejected mass if: cell.mass >= ejectedMass.mass * 1.1
    if (dist < cell.radius && cell.mass >= ejected.mass * EAT_THRESHOLD) {
      cell.absorbMass(ejected.mass);
      ejected.removeFromParent();
    }
  }

  void _checkVirusCollision(Cell cell, Virus virus) {
    double dist = cell.position.distanceTo(virus.position);
    // Virus damages cell if: cell.mass > 10000 AND overlap
    if (dist < (cell.radius + VIRUS_RADIUS)) { // Bounding circle check
      // For precise overlap in Agar.io, it's usually when center enters the virus or vice versa
      if (dist < cell.radius && cell.mass > 320 && cell is PlayerCell) {
         virus.popCell(cell);
      }
    }
  }

  void _checkCellCollision(Cell cell, Cell other) {
    if (other.isBeingEaten || other.splitGroup == cell.splitGroup) return;

    // Team check for Offline Teams mode
    if (gameRef.gameWorld.currentMode.hasTeams && cell.team == other.team) {
       return;
    }

    double dist = cell.position.distanceTo(other.position);
    
    // Rule: cell.mass >= other.mass * 1.1 AND overlap by 50% of smaller cell's radius
    if (cell.mass >= other.mass * EAT_THRESHOLD) {
      double overlapRequired = other.radius * 0.5;
      if (dist < (cell.radius + other.radius - overlapRequired)) {
        cell.absorbMass(other.mass);
        other.isBeingEaten = true;
        other.removeFromParent();
      }
    }
  }

  void _updateLeaderboard(AgarIoGame game) {
    final Map<String, double> scores = {};
    for (final cell in game.gameWorld.cells) {
      scores[cell.name] = (scores[cell.name] ?? 0) + cell.mass;
    }

    final sortedEntries = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
      
    game.leaderboardData = sortedEntries.take(10).toList();
  }
}
