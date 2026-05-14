import 'dart:async';
import 'package:flame/components.dart';
import '../game/agario_game.dart';
import '../game/world/player_cell.dart';
import 'websocket_client.dart';
import 'packet_codec.dart';

class GameServerClient extends Component with HasGameRef<AgarIoGame> {
  final WebSocketClient socket;
  Timer? _inputTimer;

  GameServerClient(this.socket);

  @override
  Future<void> onLoad() async {
    // Listen to world updates
    socket.worldUpdates.listen(_onWorldUpdate);
    
    // Send input at 20Hz (50ms)
    _inputTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (gameRef.localPlayer.myCells.isNotEmpty) {
        final dir = gameRef.joystickDirection;
        socket.sendDirection(dir.x, dir.y);
      }
    });
  }

  void _onWorldUpdate(WorldUpdatePacket packet) {
    final world = gameRef.gameWorld;

    // 1. Reconcile Pellets
    // (Simple: clear and rebuild or use IDs to update)
    // For performance in high-fidelity, we use IDs.

    // 2. Reconcile Cells (Other players and Bots)
    for (final cellData in packet.cells) {
      final isLocal = gameRef.localPlayer.myCells.any((c) => c.name == cellData.name); // Simplified check
      
      if (isLocal) {
        _reconcileLocalCell(cellData);
      } else {
        _updateRemoteCell(cellData);
      }
    }
  }

  void _reconcileLocalCell(CellData data) {
    // Find matching local cell piece
    // If distance > 20px, snap or lerp to server position
    // Client-side prediction handles the rest
  }

  void _updateRemoteCell(CellData data) {
    // Smoothly interpolate remote cells
    // find cell in world, if not exists, create it
    // then cell.targetPosition = Vector2(data.x, data.y)
  }

  @override
  void onRemove() {
    _inputTimer?.cancel();
    socket.disconnect();
    super.onRemove();
  }
}
