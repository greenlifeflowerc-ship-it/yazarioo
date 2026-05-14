import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../game/agario_game.dart';
import '../../game/hud/joystick.dart'; // Assume this exists
import '../../game/hud/leaderboard_overlay.dart';
import '../../game/hud/minimap_overlay.dart';
import '../../game/hud/game_hud.dart';

class GameScreen extends StatefulWidget {
  final String mode;
  final bool isOnline;

  const GameScreen({
    super.key,
    required this.mode,
    required this.isOnline,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late AgarIoGame _game;

  @override
  void initState() {
    super.initState();
    _game = AgarIoGame(
      gameMode: _parseMode(widget.mode),
      isOnline: widget.isOnline,
      roomCode: widget.mode.toLowerCase() == 'party' ? (context.read<ProfileRepository>().player.name + "_room") : null, // Logic placeholder
    );
  }

  GameModeType _parseMode(String mode) {
    switch (mode.toLowerCase()) {
      case 'teams': return GameModeType.teams;
      case 'battle_royale': return GameModeType.battleRoyale;
      case 'rush': return GameModeType.rush;
      default: return GameModeType.ffa;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WillPopScope(
        onWillPop: () async {
          _game.pauseEngine();
          final quit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF1A1A3E),
              title: const Text("QUIT GAME?"),
              content: const Text("You will lose current progress and potential rewards."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("CONTINUE"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  child: const Text("QUIT"),
                ),
              ],
            ),
          );
          if (quit == true) {
            return true;
          } else {
            _game.resumeEngine();
            return false;
          }
        },
        child: Stack(
          children: [
            // 1. Flame Game Engine
            GameWidget(game: _game),

            // 2. HUD Elements (Wrapped in RepaintBoundary for performance)
            RepaintBoundary(
              child: Stack(
                children: [
                  // Top Left: Connection & Stats
                  Positioned(
                    top: 40,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.isOnline)
                          const Row(
                            children: [
                              CircleAvatar(radius: 4, backgroundColor: Colors.greenAccent),
                              SizedBox(width: 8),
                              Text("ONLINE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        const GameHUD(),
                      ],
                    ),
                  ),

                  // Top Right: Leaderboard
                  const Positioned(
                    top: 40,
                    right: 20,
                    child: LeaderboardOverlay(),
                  ),

                  // Bottom Right: Minimap & Action Buttons
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const MinimapOverlay(),
                        const SizedBox(height: 20),
                        _buildActionButtons(),
                      ],
                    ),
                  ),

                  // Bottom Left: Joystick
                  const Positioned(
                    bottom: 40,
                    left: 40,
                    child: GameJoystick(),
                  ),
                ],
              ),
            ),
            
            // 3. Loading Overlay
            ValueListenableBuilder<bool>(
              valueListenable: ValueNotifier(false), // Logic to check game.isLoaded
              builder: (context, isLoading, _) {
                if (!_game.isLoaded) {
                  return Container(
                    color: const Color(0xFF0A0A1A),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: Colors.blueAccent),
                          const SizedBox(height: 24),
                          Text("GROWING YOUR CELL...", 
                            style: TextStyle(color: Colors.blueAccent.withOpacity(0.5), letterSpacing: 2)),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _CircleButton(
          label: "SPLIT",
          color: Colors.orange,
          onPressed: () => _game.localPlayer.split(),
        ),
        const SizedBox(width: 16),
        _CircleButton(
          label: "EJECT",
          color: Colors.blue,
          onPressed: () => _game.localPlayer.eject(),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _CircleButton({required this.label, required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onPressed(),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: color.withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
        ),
        child: Center(
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
    );
  }
}
