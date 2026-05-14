import 'package:flutter/material.dart';
import 'dart:math';
import '../agario_game.dart';
import '../../utils/constants.dart';

class MinimapOverlay extends StatelessWidget {
  final AgarIoGame game;

  const MinimapOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: IgnorePointer(
        child: Container(
          margin: const EdgeInsets.all(8),
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            border: Border.all(color: Colors.white, width: 1),
          ),
          child: CustomPaint(
            painter: MinimapPainter(game: game),
          ),
        ),
      ),
    );
  }
}

class MinimapPainter extends CustomPainter {
  final AgarIoGame game;

  MinimapPainter({required this.game});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / MAP_SIZE;

    // 1. Draw other cells
    for (final cell in game.gameWorld.cells) {
      if (cell.isRemoved) continue;

      final dotPos = Offset(cell.position.x * scale, cell.position.y * scale);
      
      // Local player gets a special white dot with glow
      if (cell == game.localPlayer) {
        final glowPaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(dotPos, 4, glowPaint);
        
        canvas.drawCircle(dotPos, 3, Paint()..color = Colors.white);
        continue;
      }

      // Proportional size (min 2px, max 8px)
      // Radius of cell in game usually 10-500. Minimap scale is ~0.01.
      // 500 * 0.01 = 5.
      double dotRadius = (cell.radius * scale * 10).clamp(1.5, 6.0);
      
      canvas.drawCircle(
        dotPos,
        dotRadius,
        Paint()..color = cell.color,
      );
    }

    // 2. Render viewport rectangle
    final visibleRect = game.camera.visibleWorldRect;
    final viewRect = Rect.fromLTWH(
      visibleRect.left * scale,
      visibleRect.top * scale,
      visibleRect.width * scale,
      visibleRect.height * scale,
    );

    canvas.drawRect(
      viewRect,
      Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
