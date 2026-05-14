import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EjectButton extends StatefulWidget {
  final VoidCallback onPressed;

  const EjectButton({super.key, required this.onPressed});

  @override
  State<EjectButton> createState() => _EjectButtonState();
}

class _EjectButtonState extends State<EjectButton> {
  bool _animating = false;
  Timer? _longPressTimer;

  void _handleTap() {
    _triggerAction();
  }

  void _triggerAction() {
    setState(() => _animating = true);
    widget.onPressed();
    Future.delayed(120.ms, () {
      if (mounted) setState(() => _animating = false);
    });
  }

  void _startLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = Timer.periodic(100.ms, (timer) {
      _triggerAction();
    });
  }

  void _stopLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      onLongPressStart: (_) => _startLongPress(),
      onLongPressEnd: (_) => _stopLongPress(),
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
            Icons.center_focus_strong, // Reticle-like icon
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
