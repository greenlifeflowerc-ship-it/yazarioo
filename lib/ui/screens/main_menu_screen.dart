import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../widgets/animated_background.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  final TextEditingController _nameController = TextEditingController(text: "Player");
  Color playerColor = Colors.blue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo/Title
                Text(
                  'YAZARIOO',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.black,
                    color: Colors.white,
                    letterSpacing: 8,
                    shadows: [
                      Shadow(color: Colors.cyan.withOpacity(0.5), blurRadius: 20),
                    ],
                  ),
                ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.2),
                
                const Spacer(),

                // Avatar and Name Input
                Center(
                  child: Column(
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: () => context.push('/skins'),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: playerColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: playerColor.withOpacity(0.5), blurRadius: 20, spreadRadius: 5),
                            ],
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Center(
                            child: Text(
                              _nameController.text.isNotEmpty ? _nameController.text[0].toUpperCase() : "?",
                              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                       .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds),

                      const SizedBox(height: 30),

                      // Name Input styled as a Cell
                      Container(
                        width: 280,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: TextField(
                          controller: _nameController,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter Name",
                            hintStyle: TextStyle(color: Colors.white38),
                          ),
                          onChanged: (val) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Play Button
                GestureDetector(
                  onTap: () => context.push('/modes'),
                  child: Container(
                    width: 220,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF33FF88), Color(0xFF11AA55)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(35),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF33FF88).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "PLAY",
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.black, letterSpacing: 2),
                      ),
                    ),
                  ),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                 .shimmer(duration: 3.seconds, color: Colors.white30)
                 .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), curve: Curves.easeInOut),

                const Spacer(),

                // Bottom Navigation Bar
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavIcon(Icons.emoji_events_outlined, "Ranks"),
                      _buildNavIcon(Icons.shopping_cart_outlined, "Shop"),
                      _buildNavIcon(Icons.person_outline, "Profile"),
                      _buildNavIcon(Icons.settings_outlined, "Settings"),
                      _buildNavIcon(Icons.newspaper_outlined, "News"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}
