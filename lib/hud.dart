import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'game.dart';

class HudButton extends PositionComponent with TapCallbacks, HasGameRef<DiamondRushGame> {
  final int dCol;
  final int dRow;
  final String label;
  bool _pressed = false;

  HudButton({
    required this.dCol,
    required this.dRow,
    required this.label,
    required Vector2 position,
  }) : super(position: position, size: Vector2.all(70));

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = _pressed
          ? Colors.white.withOpacity(0.6)
          : Colors.white.withOpacity(0.25);

    final rrect = RRect.fromRectAndRadius(
      size.toRect(),
      const Radius.circular(14),
    );
    canvas.drawRRect(rrect, paint);

    final border = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rrect, border);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(fontSize: 28, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.x / 2 - tp.width / 2, size.y / 2 - tp.height / 2));
  }

  @override
  void onTapDown(TapDownEvent event) {
    _pressed = true;
    gameRef.movePlayer(dCol, dRow);
  }

  @override
  void onTapUp(TapUpEvent event) {
    _pressed = false;
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    _pressed = false;
  }
}