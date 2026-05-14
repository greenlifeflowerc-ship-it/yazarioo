import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../widgets/animated_background.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                      const Expanded(
                        child: Text(
                          'SELECT MODE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.black,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Spacer for centering
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    padding: const EdgeInsets.all(20),
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.85,
                    children: [
                      _ModeCard(
                        title: "CLASSIC",
                        description: "The original Agar.io experience.",
                        icon: Icons.blur_on,
                        gradient: const [Color(0xFF4A9EFF), Color(0xFF003366)],
                        onTap: () => _startGame(context, "ffa"),
                      ),
                      _ModeCard(
                        title: "TEAMS",
                        description: "Work together to dominate.",
                        icon: Icons.groups,
                        gradient: const [Color(0xFFFF4444), Color(0xFF33FF88), Color(0xFF4A9EFF)],
                        onTap: () => _startGame(context, "teams"),
                      ),
                      _ModeCard(
                        title: "ROYALE",
                        description: "Last cell standing wins.",
                        icon: Icons.local_fire_department,
                        gradient: const [Color(0xFFFF8800), Color(0xFFFF4444)],
                        onTap: () => _startGame(context, "battle_royale"),
                      ),
                      _ModeCard(
                        title: "SOLO",
                        description: "High speed individual play.",
                        icon: Icons.person,
                        gradient: const [Color(0xFFBB44FF), Color(0xFF6600CC)],
                        onTap: () => _startGame(context, "solo"),
                      ),
                      _ModeCard(
                        title: "RUSH",
                        description: "Fast-paced mass ejection.",
                        icon: Icons.bolt,
                        gradient: const [Color(0xFFFFDD00), Color(0xFFFF8800)],
                        onTap: () => _startGame(context, "rush"),
                      ),
                      _ModeCard(
                        title: "PARTY",
                        description: "Play with your friends.",
                        icon: Icons.celebration,
                        gradient: const [Color(0xFF00CCCC), Color(0xFF006666)],
                        onTap: () => context.push('/party'),
                      ),
                    ].animate(interval: 50.ms).fadeIn().scale(delay: 100.ms),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startGame(BuildContext context, String mode) {
    // In a real app, this would set the game mode in a provider or singleton
    context.push('/game?mode=$mode');
  }
}

class _ModeCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> {
  bool isOnline = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: widget.gradient.first.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            const Spacer(),
            Icon(widget.icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              widget.title,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.black),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                widget.description,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10),
              ),
            ),
            const Spacer(),
            Container(
              height: 30,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isOnline ? "ONLINE" : "OFFLINE",
                    style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 16,
                    child: Switch(
                      value: isOnline,
                      onChanged: (val) => setState(() => isOnline = val),
                      activeColor: Colors.green,
                      scale: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
