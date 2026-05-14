import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';
import 'pellet.dart';
import 'virus.dart';
import 'cell.dart';
import 'ejected_mass.dart';
import 'player_cell.dart';

import '../modes/base_game_mode.dart';
import '../modes/ffa_mode.dart';
import '../modes/teams_mode.dart';
import '../modes/battle_royale_mode.dart';
import '../modes/solo_mode.dart';
import '../modes/rush_mode.dart';
import '../modes/party_mode.dart';
import '../modes/offline_manager.dart';

class GameWorld extends World with HasGameRef<AgarIoGame> {
  late BaseGameMode currentMode;
  final List<Pellet> pellets = [];
  final List<Virus> viruses = [];
  final List<Cell> cells = [];
  final List<EjectedMass> ejectedMasses = [];

  late PlayerCell player;
  final Random _random = Random();
  
  double _virusSpawnTimer = 0;
  bool _isSpawningVirus = false;

  // Performance: drawAtlas for Pellets
  late Image _pelletSheet;
  bool _sheetLoaded = false;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _sheetLoaded = true;

    // Initialize Game Mode based on settings
    final gameModeType = gameRef.gameMode;
    switch (gameModeType) {
      case GameModeType.ffa:
        currentMode = FFAMode(this);
        break;
      case GameModeType.teams:
        currentMode = TeamsMode(this);
        break;
      case GameModeType.battleRoyale:
        currentMode = BattleRoyaleMode(this);
        break;
      case GameModeType.solo:
        currentMode = SoloMode(this);
        break;
      case GameModeType.rush:
        currentMode = RushMode(this);
        break;
      case GameModeType.party:
        currentMode = PartyMode(this, gameRef.roomCode ?? '');
        break;
    }
  }

  void _spawnPellet() {
    final pellet = Pellet(
      position: Vector2(
        _random.nextDouble() * MAP_SIZE,
        _random.nextDouble() * MAP_SIZE,
      ),
    );
    pellets.add(pellet);
    add(pellet);
  }

  void _spawnVirus() {
    final virus = Virus(
      position: Vector2(
        _random.nextDouble() * MAP_SIZE,
        _random.nextDouble() * MAP_SIZE,
      ),
    );
    viruses.add(virus);
    add(virus);
  }

  Future<void> spawnInitialEntities() async {
    // This is called from AgarIoGame.onLoad
    // Player and Bots are added here
    player = PlayerCell(
      position: Vector2(MAP_SIZE / 2, MAP_SIZE / 2),
      mass: 20.0,
      color: Colors.blue,
      name: 'Player',
      splitGroup: 0,
      myCells: [],
    );
    addCell(player);
    
    currentMode.onStart(this);
    
    if (!gameRef.isOnline) {
       final offline = gameRef.findByKey<OfflineManager>(ComponentKey.str('offline_manager'));
       offline?.onStart();
    }
  }

  void addCell(Cell cell) {
    cells.add(cell);
    add(cell);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Respawn Pellets: up to 10 per tick if < 2000
    if (pellets.length < PELLET_COUNT) {
      int toSpawn = min(10, PELLET_COUNT - pellets.length);
      for (int i = 0; i < toSpawn; i++) {
        _spawnPellet();
      }
    }

    // Respawn Viruses: if < 50, spawn after 10s delay
    if (viruses.length < VIRUS_COUNT) {
      if (!_isSpawningVirus) {
        _isSpawningVirus = true;
        _virusSpawnTimer = 0;
      }
      
      _virusSpawnTimer += dt;
      if (_virusSpawnTimer >= 10.0) {
        _spawnVirus();
        _isSpawningVirus = false;
      }
    }

    // Cleanup removed components from our lists
    pellets.removeWhere((p) => p.isRemoved);
    viruses.removeWhere((v) => v.isRemoved);
    cells.removeWhere((c) => c.isRemoved);
    ejectedMasses.removeWhere((e) => e.isRemoved);
    
    currentMode.update(dt, this);

    // Efficient rendering: Culling is handled by Flame's Camera if configured, 
    // but we can manually set `renderable` property for extra performance
    _applyCulling();
  }

  void _applyCulling() {
    final viewport = gameRef.camera.visibleWorldRect;
    final paddedViewport = viewport.inflate(500); // 500px buffer as requested

    for (var component in children) {
      if (component is PositionComponent) {
        // Flame's camera handles rendering culling, but we can disable updates
        // for distant pellets to save CPU.
        if (component is Pellet) {
           component.renderable = paddedViewport.overlaps(component.toRect());
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // 1. Draw Background
    canvas.drawColor(const Color(0xFF111827), BlendMode.srcOver);

    // 2. Draw Grid (Optimized: only in viewport)
    _drawGrid(canvas);

    // 3. Performance: Batch Render Pellets using drawCircle (or drawAtlas if using sprites)
    // For many small circles, we still want to cull
    final viewport = gameRef.camera.visibleWorldRect.inflate(100);
    final pelletPaint = Paint()..style = PaintingStyle.fill;
    
    for (final pellet in pellets) {
      if (!pellet.isEaten && viewport.contains(pellet.position.toOffset())) {
        pelletPaint.color = pellet.color;
        canvas.drawCircle(pellet.position.toOffset(), pellet.baseRadius * pellet.scale.x, pelletPaint);
      }
    }

    // 4. Draw Border
    final borderPaint = Paint()
      ..color = const Color(0xFF4A9EFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    
    Rect borderRect = const Rect.fromLTWH(0, 0, MAP_SIZE, MAP_SIZE);
    
    // Battle Royale zone rendering
    if (currentMode is BattleRoyaleMode) {
      final brMode = currentMode as BattleRoyaleMode;
      double limit = brMode.currentMapLimit;
      double offset = (MAP_SIZE - limit) / 2;
      borderRect = Rect.fromLTWH(offset, offset, limit, limit);
      
      // Draw red outer zone
      final dangerPaint = Paint()..color = Colors.red.withOpacity(0.2);
      canvas.drawRect(const Rect.fromLTWH(0, 0, MAP_SIZE, MAP_SIZE), dangerPaint);
    }

    canvas.drawRect(borderRect, borderPaint);

    super.render(canvas);
  }

  void _drawGrid(Canvas canvas) {
    final viewport = gameRef.camera.visibleWorldRect;
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1.0;

    double startX = (viewport.left / 50).floor() * 50.0;
    double endX = (viewport.right / 50).ceil() * 50.0;
    double startY = (viewport.top / 50).floor() * 50.0;
    double endY = (viewport.bottom / 50).ceil() * 50.0;

    for (double x = startX; x <= endX; x += 50) {
      if (x < 0 || x > MAP_SIZE) continue;
      canvas.drawLine(Offset(x, max(0, viewport.top)), Offset(x, min(MAP_SIZE, viewport.bottom)), gridPaint);
    }
    for (double y = startY; y <= endY; y += 50) {
      if (y < 0 || y > MAP_SIZE) continue;
      canvas.drawLine(Offset(max(0, viewport.left), y), Offset(min(MAP_SIZE, viewport.right), y), gridPaint);
    }
  }
}
