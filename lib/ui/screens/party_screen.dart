import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class PartyScreen extends StatefulWidget {
  const PartyScreen({super.key});

  @override
  State<PartyScreen> createState() => _PartyScreenState();
}

class _PartyScreenState extends State<PartyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _joinCodeController = TextEditingController();
  String _generatedRoomCode = "";
  
  // Settings
  String _selectedSubMode = "Classic";
  double _botCount = 10;
  String _mapSize = "Normal";
  bool _allowJoinAfterStart = true;
  
  List<String> _recentRooms = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _generateCode();
    _loadRecentRooms();
  }

  void _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    _generatedRoomCode = String.fromCharCodes(Iterable.generate(
      6, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
    setState(() {});
  }

  Future<void> _loadRecentRooms() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentRooms = prefs.getStringList('recent_party_rooms') ?? [];
    });
  }

  Future<void> _saveRoom(String code) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> recent = prefs.getStringList('recent_party_rooms') ?? [];
    recent.remove(code);
    recent.insert(0, code);
    if (recent.length > 3) recent = recent.sublist(0, 3);
    await prefs.setStringList('recent_party_rooms', recent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("PARTY MODE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          tabs: const [
            Tab(text: "CREATE"),
            Tab(text: "JOIN"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCreateTab(),
          _buildJoinTab(),
        ],
      ),
    );
  }

  Widget _buildCreateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("ROOM CODE"),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(_generatedRoomCode, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blueAccent, letterSpacing: 4)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.white70),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _generatedRoomCode));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Code copied!")));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white70),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader("GAME SETTINGS"),
          _buildDropdown("Sub-mode", _selectedSubMode, ["Classic", "Teams", "Battle Royale", "Rush"], (v) => setState(() => _selectedSubMode = v!)),
          _buildSlider("Bot Count", _botCount, 0, 28, (v) => setState(() => _botCount = v)),
          _buildDropdown("Map Size", _mapSize, ["Small", "Normal", "Large"], (v) => setState(() => _mapSize = v!)),
          SwitchListTile(
            title: const Text("Allow join after start"),
            value: _allowJoinAfterStart,
            onChanged: (v) => setState(() => _allowJoinAfterStart = v),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                // Navigate to Lobby/Game with these settings
                _saveRoom(_generatedRoomCode);
                context.push('/party/lobby', extra: {'code': _generatedRoomCode, 'isHost': true});
              },
              child: const Text("CREATE LOBBY", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("ENTER ROOM CODE"),
          TextField(
            controller: _joinCodeController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 6,
            style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: "6-CHAR CODE",
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 32),
          if (_recentRooms.isNotEmpty) ...[
            _buildSectionHeader("RECENT ROOMS"),
            Wrap(
              spacing: 12,
              children: _recentRooms.map((code) => ActionChip(
                label: Text(code),
                onPressed: () => _joinCodeController.text = code,
              )).toList(),
            ),
            const SizedBox(height: 32),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                if (_joinCodeController.text.length == 6) {
                   _saveRoom(_joinCodeController.text);
                   context.push('/party/lobby', extra: {'code': _joinCodeController.text, 'isHost': false});
                }
              },
              child: const Text("JOIN ROOM", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: const Color(0xFF252525),
        underline: Container(),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value.toInt().toString(), style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(value: value, min: min, max: max, divisions: max.toInt(), onChanged: onChanged),
      ],
    );
  }
}
