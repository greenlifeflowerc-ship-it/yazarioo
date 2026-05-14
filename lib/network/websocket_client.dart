import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'packet_codec.dart';

class WebSocketClient {
  WebSocketChannel? _channel;
  final String serverUrl;
  
  final _worldUpdateController = StreamController<WorldUpdatePacket>.broadcast();
  final _leaderboardController = StreamController<LeaderboardPacket>.broadcast();
  final _deathEventController = StreamController<String>.broadcast();
  final _connectionController = StreamController<void>.broadcast();
  final _disconnectionController = StreamController<void>.broadcast();

  Stream<WorldUpdatePacket> get worldUpdates => _worldUpdateController.stream;
  Stream<LeaderboardPacket> get leaderboardUpdates => _leaderboardController.stream;
  Stream<String> get playerDiedEvents => _deathEventController.stream;
  Stream<void> get connectedEvents => _connectionController.stream;
  Stream<void> get disconnectedEvents => _disconnectionController.stream;

  bool _isConnected = false;
  int _retryCount = 0;

  WebSocketClient({required this.serverUrl});

  Future<void> connect() async {
    if (_isConnected) return;

    try {
      final uri = Uri.parse(serverUrl);
      _channel = WebSocketChannel.connect(uri);
      
      _isConnected = true;
      _retryCount = 0;
      _connectionController.add(null);

      _channel!.stream.listen(
        (message) => _handleMessage(message),
        onDone: () => _handleDisconnect(),
        onError: (error) => _handleDisconnect(),
      );
    } catch (e) {
      _handleDisconnect();
    }
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String);
      final type = data['type'];

      switch (type) {
        case 'worldUpdate':
          _worldUpdateController.add(WorldUpdatePacket.fromJson(data['payload']));
          break;
        case 'leaderboard':
          _leaderboardController.add(LeaderboardPacket.fromJson(data['payload']));
          break;
        case 'playerDied':
          _deathEventController.add(data['payload']['killerName'] ?? "Unknown");
          break;
      }
    } catch (e) {
      print("Error parsing WebSocket message: $e");
    }
  }

  void _handleDisconnect() {
    _isConnected = false;
    _channel = null;
    _disconnectionController.add(null);

    if (_retryCount < 3) {
      _retryCount++;
      Timer(Duration(seconds: pow(2, _retryCount).toInt()), () => connect());
    }
  }

  void sendDirection(double x, double y) {
    _send({'type': 'move', 'payload': {'x': x, 'y': y}});
  }

  void sendSplit() {
    _send({'type': 'split'});
  }

  void sendEject() {
    _send({'type': 'eject'});
  }

  void _send(Map<String, dynamic> data) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void disconnect() {
    _isConnected = false;
    _channel?.sink.close();
    _channel = null;
  }
}
