import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'world.dart';

class Player extends PositionComponent {
  int col;
  int row;
  Sprite? _sprite;

  Player(this.col, this.row)
      : super(
    position: Vector2(col * tileSize.toDouble(), row * tileSize.toDouble() + offsetY),
    size: Vector2.all(tileSize.toDouble()),
  );

  @override
  Future<void> onLoad() async {
    try {
      _sprite = await Sprite.load('player.png');
    } catch (_) {}
  }

  @override
  void render(Canvas canvas) {
    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      // Fallback — жёлтый кружок
      final s = tileSize.toDouble();
      canvas.drawCircle(
        Offset(s / 2, s / 2),
        s / 2 - 4,
        Paint()..color = Colors.yellow,
      );
    }
  }

  void moveTo(int newCol, int newRow) {
    col = newCol;
    row = newRow;
    position = Vector2(col * tileSize.toDouble(), row * tileSize.toDouble() + offsetY);
  }
}

