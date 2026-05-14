import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'world/game_world.dart';
import 'world/player_cell.dart';
import 'systems/bot_ai_system.dart';
import 'systems/collision_system.dart';
import 'systems/camera_system.dart';
import '../network/websocket_client.dart';

enum GameModeType { ffa, teams, battleRoyale, party, solo, rush }

class AgarIoGame extends FlameGame with HasCollisionDetection, PanDetector, TapDetector {
  final GameModeType gameMode;
  final bool isOnline;
  final String? roomCode;
  
  late PlayerCell localPlayer;
  late GameWorld gameWorld;
  
  // Game State
  double elapsedTime = 0;
  List<MapEntry<String, double>> leaderboardData = [];
  
  // Joystick Input State
  Vector2 joystickDirection = Vector2.zero();
  double joystickSpeedMultiplier = 0.0;

  final BotAISystem botAISystem = BotAISystem();
  final CollisionSystem collisionSystem = CollisionSystem();
  final CameraSystem cameraSystem = CameraSystem();
  final WebSocketClient? socketClient;
  late final OfflineManager offlineManager;

  AgarIoGame({
    this.gameMode = GameModeType.ffa,
    this.isOnline = false,
    this.roomCode,
    this.socketClient,
  }) {
    if (!isOnline) {
      offlineManager = OfflineManager()..key = ComponentKey.str('offline_manager');
    }
  }

  @override
  Future<void> onLoad() async {
    // Set up world
    gameWorld = GameWorld();
    world.add(gameWorld);
    
    if (!isOnline) {
      add(offlineManager);
    }
    
    // Create camera
    camera.viewfinder.zoom = 1.0;
    camera.viewfinder.anchor = Anchor.center;

    // Spawn initial entities via game world
    await gameWorld.spawnInitialEntities();
    
    // The player is spawned inside spawnInitialEntities and should be assigned to localPlayer
    // For simplicity in this step, let's ensure gameWorld.player is accessible
    localPlayer = gameWorld.player;
    camera.follow(localPlayer);

    // Setup HUD overlays
    overlays.add('Leaderboard');
    overlays.add('Minimap');
    overlays.add('GameHUD');

    if (isOnline && socketClient != null) {
      socketClient!.connect();
    }
  }

  @override
  void update(double dt) {
    if (paused) return;
    super.update(dt);
    
    elapsedTime += dt;
    
    // Systems update
    // Note: In a real implementation, gameMode might be a strategy object.
    // For now we just check the enum.
    _updateGameModeLogic(dt);
    
    botAISystem.update(dt, this);
    collisionSystem.update(dt, this);
    cameraSystem.update(dt, localPlayer, camera);
    
    // Merge timer logic for split cells is handled in Cell.update
  }

  void _updateGameModeLogic(double dt) {
    if (gameWorld.currentMode.isGameOver()) {
      _handleGameOver();
    }
  }

  void _handleGameOver() {
    paused = true;
    overlays.add('GameOver');
    // Save progress, etc.
  }

  @override
  void onRemove() {
    if (isOnline) {
      socketClient?.disconnect();
    }
    super.onRemove();
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        resumeEngine();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        pauseEngine();
        break;
      case AppLifecycleState.hidden:
        pauseEngine();
        break;
    }
  }
}
