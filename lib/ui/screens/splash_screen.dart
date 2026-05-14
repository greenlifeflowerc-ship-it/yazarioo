import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToMenu();
  }

  void _navigateToMenu() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) context.go('/menu');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Logo (Cell Splitting and Merging Simulation)
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Main Cell
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(1, 1), 
                    end: const Offset(0.5, 0.5), 
                    duration: 600.ms, 
                    curve: Curves.easeIn
                  )
                  .then()
                  .scale(
                    begin: const Offset(1, 1), 
                    end: const Offset(2, 2), 
                    duration: 600.ms, 
                    curve: Curves.elasticOut
                  ),

                  // Splitting Cell
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .moveX(begin: 0, end: 60, duration: 600.ms, curve: Curves.easeOut)
                  .fadeOut(duration: 600.ms)
                  .then()
                  .moveX(begin: 60, end: 0, duration: 1.ms)
                  .fadeIn(duration: 1.ms),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'YAZARIOO',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.black,
                color: Colors.white,
                letterSpacing: 10,
                shadows: [
                  Shadow(color: Colors.cyan.withOpacity(0.8), blurRadius: 15),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5, end: 0),
          ],
        ),
      ),
    );
  }
}
