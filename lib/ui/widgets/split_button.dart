import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplitButton extends StatefulWidget {
  final VoidCallback onPressed;

  const SplitButton({super.key, required this.onPressed});

  @override
  State<SplitButton> createState() => _SplitButtonState();
}

class _SplitButtonState extends State<SplitButton> {
  bool _animating = false;

  void _handlePress() {
    setState(() => _animating = true);
    widget.onPressed();
    Future.delayed(120.ms, () {
      if (mounted) setState(() => _animating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handlePress,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
        ),
        child: const Center(
          child: Icon(
            Icons.add_circle_outline, // Closest material icon to "two overlapping circles" or use custom path
            color: Colors.white,
            size: 32,
          ),
        ),
      )
          .animate(target: _animating ? 1 : 0)
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(0.85, 0.85),
            duration: 60.ms,
            curve: Curves.easeOut,
          )
          .then()
          .scale(
            begin: const Offset(0.85, 0.85),
            end: const Offset(1.0, 1.0),
            duration: 60.ms,
            curve: Curves.easeIn,
          ),
    );
  }
}
