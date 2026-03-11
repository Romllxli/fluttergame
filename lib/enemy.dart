import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'world.dart';

class Enemy extends PositionComponent {
  int col;
  int row;
  int dirCol;
  int dirRow;
  double _moveTimer = 0;
  final double _moveInterval = 0.6;
  Sprite? _sprite;

  Enemy(this.col, this.row, {this.dirCol = 1, this.dirRow = 0})
      : super(
    position: Vector2(col * tileSize.toDouble(), row * tileSize.toDouble()),
    size: Vector2.all(tileSize.toDouble()),
  );

  @override
  Future<void> onLoad() async {
    try {
      _sprite = await Sprite.load('enemy.png');
    } catch (_) {}
  }

  @override
  void render(Canvas canvas) {
    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      // Fallback — красный овал
      final s = tileSize.toDouble();
      canvas.drawOval(
        Rect.fromCenter(center: Offset(s / 2, s / 2), width: s * 0.78, height: s * 0.68),
        Paint()..color = const Color(0xFFCC2200),
      );
    }
  }

  void tick(double dt, List<List<int>> map, Function onKillPlayer, int playerCol, int playerRow) {
    _moveTimer += dt;
    if (_moveTimer < _moveInterval) return;
    _moveTimer = 0;

    final nextCol = col + dirCol;
    final nextRow = row + dirRow;

    if (nextCol == playerCol && nextRow == playerRow) {
      onKillPlayer();
      return;
    }

    if (nextCol <= 0 || nextCol >= cols - 1 ||
        nextRow <= 0 || nextRow >= rows - 1 ||
        map[nextRow][nextCol] == wall ||
        map[nextRow][nextCol] == rock) {
      dirCol = -dirCol;
      dirRow = -dirRow;
      return;
    }

    map[row][col] = empty;
    map[nextRow][nextCol] = enemy;
    col = nextCol;
    row = nextRow;
    position = Vector2(col * tileSize.toDouble(), row * tileSize.toDouble() + offsetY);
  }
}