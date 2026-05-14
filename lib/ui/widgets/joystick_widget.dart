import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vmath;
import '../../game/agario_game.dart';

class JoystickWidget extends StatefulWidget {
  final AgarIoGame game;
  final bool stopOnRelease;
  final bool directionOnTouch;

  const JoystickWidget({
    super.key,
    required this.game,
    this.stopOnRelease = false,
    this.directionOnTouch = true,
  });

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget> {
  Offset? _basePos;
  Offset? _knobPos;
  final double _maxRadius = 60.0;

  void _updateJoystick(Offset localPos) {
    if (_basePos == null) return;

    final delta = localPos - _basePos!;
    final distance = delta.distance;
    final angle = atan2(delta.dy, delta.dx);

    final clampedDistance = min(distance, _maxRadius);
    final newKnobPos = Offset(
      _basePos!.dx + cos(angle) * clampedDistance,
      _basePos!.dy + sin(angle) * clampedDistance,
    );

    setState(() {
      _knobPos = newKnobPos;
    });

    // Update game movement state
    // Convert to vector_math Vector2 used in Flame
    final direction = vmath.Vector2(cos(angle), sin(angle));
    final speedMultiplier = clampedDistance / _maxRadius;
    
    widget.game.joystickDirection = direction;
    widget.game.joystickSpeedMultiplier = speedMultiplier;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (details) {
        // Only trigger on left half of screen
        if (details.localPosition.dx > MediaQuery.of(context).size.width / 2) return;

        setState(() {
          _basePos = details.localPosition;
          _knobPos = details.localPosition;
        });
        
        if (widget.directionOnTouch) {
          _updateJoystick(details.localPosition);
        }
      },
      onPanUpdate: (details) {
        if (_basePos != null) {
          _updateJoystick(details.localPosition);
        }
      },
      onPanEnd: (details) {
        setState(() {
          _basePos = null;
          _knobPos = null;
        });

        if (widget.stopOnRelease) {
          widget.game.joystickSpeedMultiplier = 0;
        }
      },
      child: SizedBox.expand(
        child: Stack(
          children: [
            if (_basePos != null && _knobPos != null) ...[
              // Base
              Positioned(
                left: _basePos!.dx - 60,
                top: _basePos!.dy - 60,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
              // Knob
              Positioned(
                left: _knobPos!.dx - 25,
                top: _knobPos!.dy - 25,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 5,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
