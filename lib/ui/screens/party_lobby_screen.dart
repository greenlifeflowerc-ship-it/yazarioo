import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PartyLobbyScreen extends StatefulWidget {
  final String code;
  final bool isHost;

  const PartyLobbyScreen({super.key, required this.code, required this.isHost});

  @override
  State<PartyLobbyScreen> createState() => _PartyLobbyScreenState();
}

class _PartyLobbyScreenState extends State<PartyLobbyScreen> {
  List<Map<String, dynamic>> players = [
    {'name': 'You', 'isReady': false, 'isHost': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text("ROOM: ${widget.code}"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];
                return Card(
                  color: Colors.white10,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Text(player['name'][0].toUpperCase()),
                    ),
                    title: Text(player['name']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (player['isHost'])
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(Icons.star, color: Colors.amber, size: 16),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: player['isReady'] ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            player['isReady'] ? "READY" : "NOT READY",
                            style: TextStyle(
                              color: player['isReady'] ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      setState(() {
                        players[0]['isReady'] = !players[0]['isReady'];
                      });
                    },
                    child: Text(players[0]['isReady'] ? "CANCEL READY" : "READY UP"),
                  ),
                ),
                if (widget.isHost) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: players.any((p) => !p['isReady'] && !p['isHost']) ? null : () {
                        // Start game
                      },
                      child: const Text("START GAME", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
