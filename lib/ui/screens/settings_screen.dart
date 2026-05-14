import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/settings_repo.dart';
import '../../data/models/game_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("SETTINGS", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        centerTitle: true,
      ),
      body: Consumer<SettingsRepository>(
        builder: (context, repo, child) {
          final settings = repo.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader("CONTROLS"),
              _buildToggle(
                "Stop on Release",
                settings.stopOnRelease,
                (v) => repo.updateSettings(settings.copyWith(stopOnRelease: v)),
              ),
              _buildToggle(
                "Direction on Touch",
                settings.directionOnTouch,
                (v) => repo.updateSettings(settings.copyWith(directionOnTouch: v)),
              ),
              ListTile(
                title: const Text("Configure Buttons"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showButtonEditor(context, repo),
              ),
              const Divider(color: Colors.white10, height: 32),
              
              _buildSectionHeader("AUDIO"),
              _buildToggle(
                "Game Sound",
                settings.gameSound,
                (v) => repo.updateSettings(settings.copyWith(gameSound: v)),
              ),
              _buildToggle(
                "Game Music",
                settings.gameMusic,
                (v) => repo.updateSettings(settings.copyWith(gameMusic: v)),
              ),
              _buildSlider(
                "SFX Volume",
                settings.sfxVolume,
                (v) => repo.updateSettings(settings.copyWith(sfxVolume: v)),
              ),
              _buildSlider(
                "Music Volume",
                settings.musicVolume,
                (v) => repo.updateSettings(settings.copyWith(musicVolume: v)),
              ),
              const Divider(color: Colors.white10, height: 32),

              _buildSectionHeader("DISPLAY"),
              _buildToggle(
                "Show Cell Names",
                settings.showCellNames,
                (v) => repo.updateSettings(settings.copyWith(showCellNames: v)),
              ),
              _buildToggle(
                "Show Mass",
                settings.showMass,
                (v) => repo.updateSettings(settings.copyWith(showMass: v)),
              ),
              _buildToggle(
                "Show Minimap",
                settings.showMinimap,
                (v) => repo.updateSettings(settings.copyWith(showMinimap: v)),
              ),
              _buildToggle(
                "Show Leaderboard",
                settings.showLeaderboard,
                (v) => repo.updateSettings(settings.copyWith(showLeaderboard: v)),
              ),
              _buildDropdown<GraphicsQuality>(
                "Graphics Quality",
                settings.graphicsQuality,
                GraphicsQuality.values,
                (v) => repo.updateSettings(settings.copyWith(graphicsQuality: v)),
              ),
              const Divider(color: Colors.white10, height: 32),

              _buildSectionHeader("NETWORK"),
              _buildDropdown<String>(
                "Preferred Region",
                settings.preferredRegion,
                ["Auto", "North America", "Europe", "Asia"],
                (v) => repo.updateSettings(settings.copyWith(preferredRegion: v)),
              ),
              const ListTile(
                title: Text("Current Ping"),
                trailing: Text("24ms", style: TextStyle(color: Colors.greenAccent)),
              ),
              const Divider(color: Colors.white10, height: 32),

              _buildSectionHeader("ACCOUNT"),
              _buildAccountButton("Link Google Account", Icons.login, Colors.redAccent),
              _buildAccountButton("Link Facebook Account", Icons.facebook, Colors.blueAccent),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text("Privacy Policy", style: TextStyle(color: Colors.white54)),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text("Terms of Service", style: TextStyle(color: Colors.white54)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.blueAccent,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildToggle(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.blueAccent,
    );
  }

  Widget _buildSlider(String title, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title),
              Text("${(value * 100).toInt()}%"),
            ],
          ),
        ),
        Slider(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blueAccent,
        ),
      ],
    );
  }

  Widget _buildDropdown<T>(String title, T value, List<T> items, ValueChanged<T?> onChanged) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<T>(
        value: value,
        underline: Container(),
        dropdownColor: const Color(0xFF1A1A3E),
        items: items.map((e) {
          return DropdownMenuItem<T>(
            value: e,
            child: Text(e is Enum ? e.name.toUpperCase() : e.toString()),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildAccountButton(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white10,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          alignment: Alignment.centerLeft,
        ),
        onPressed: () {},
        icon: Icon(icon, color: color),
        label: Text(title),
      ),
    );
  }

  void _showButtonEditor(BuildContext context, SettingsRepository repo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => _ButtonPositionEditor(repo: repo),
    );
  }
}

class _ButtonPositionEditor extends StatefulWidget {
  final SettingsRepository repo;
  const _ButtonPositionEditor({required this.repo});

  @override
  State<_ButtonPositionEditor> createState() => _ButtonPositionEditorState();
}

class _ButtonPositionEditorState extends State<_ButtonPositionEditor> {
  late Offset splitPos;
  late Offset ejectPos;

  @override
  void initState() {
    super.initState();
    splitPos = widget.repo.settings.splitButtonPos;
    ejectPos = widget.repo.settings.ejectButtonPos;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Container(
      height: size.height * 0.9,
      child: Stack(
        children: [
          // Background "Screenshot" Placeholder
          Container(
            color: const Color(0xFF0A0A1A),
            child: GridPaper(
              color: Colors.blueAccent.withOpacity(0.1),
              child: Container(),
            ),
          ),
          
          const Center(
            child: Text("DRAG BUTTONS TO REPOSITION", 
              style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold)),
          ),

          // Draggable Split Button
          Positioned(
            left: splitPos.dx * size.width - 30,
            top: splitPos.dy * size.height * 0.9 - 30,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  splitPos = Offset(
                    (splitPos.dx * size.width + details.delta.dx) / size.width,
                    (splitPos.dy * size.height * 0.9 + details.delta.dy) / (size.height * 0.9),
                  );
                });
              },
              child: _buildEditorButton("SPLIT", Colors.orange),
            ),
          ),

          // Draggable Eject Button
          Positioned(
            left: ejectPos.dx * size.width - 30,
            top: ejectPos.dy * size.height * 0.9 - 30,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  ejectPos = Offset(
                    (ejectPos.dx * size.width + details.delta.dx) / size.width,
                    (ejectPos.dy * size.height * 0.9 + details.delta.dy) / (size.height * 0.9),
                  );
                });
              },
              child: _buildEditorButton("EJECT", Colors.blue),
            ),
          ),

          // Controls
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        splitPos = const Offset(0.85, 0.75);
                        ejectPos = const Offset(0.85, 0.55);
                      });
                    },
                    child: const Text("RESET"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.repo.updateSettings(widget.repo.settings.copyWith(
                        splitButtonPos: splitPos,
                        ejectButtonPos: ejectPos,
                      ));
                      Navigator.pop(context);
                    },
                    child: const Text("SAVE"),
                  ),
                ),
              ],
            ),
          ),
          
          Positioned(
            top: 20,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorButton(String label, Color color) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: color.withOpacity(0.3),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
