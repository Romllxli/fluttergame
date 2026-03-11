import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';

const int cols = 16;
const int rows = 12;
int tileSize = 24;
double offsetY = 0;

const int empty = 0;
const int wall = 1;
const int diamond = 2;
const int rock = 3;
const int player = 4;
const int exit = 5;
const int dirt = 6;
const int enemy = 7;
const int key = 8;
const int lockedExit = 9;

// Глобальные спрайты
Map<int, SpriteComponent Function(int, int)> spriteBuilders = {};

class TileComponent extends PositionComponent {
  final int type;
  Sprite? _sprite;

  TileComponent(this.type, int col, int row)
      : super(
    position: Vector2(col * tileSize.toDouble(), row * tileSize.toDouble()),
    size: Vector2.all(tileSize.toDouble()),
  );

  @override
  Future<void> onLoad() async {
    try {
      switch (type) {
        case wall:
          _sprite = await Sprite.load('wall.png');
          break;
        case diamond:
          _sprite = await Sprite.load('diamond.png');
          break;
        case rock:
          _sprite = await Sprite.load('rock.png');
          break;
        case exit:
          _sprite = await Sprite.load('exit.png');
          break;
        case key:
          _sprite = await Sprite.load('key.png');
          break;
        case lockedExit:
          _sprite = await Sprite.load('locked_exit.png');
          break;
        case dirt:
          _sprite = await Sprite.load('dirt.png');
          break;
      }
    } catch (_) {}
  }

  @override
  void render(Canvas canvas) {
    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      _renderFallback(canvas);
    }
  }

  void _renderFallback(Canvas canvas) {
    final paint = Paint();
    switch (type) {
      case wall:
        paint.color = const Color(0xFF5A5A5A);
        break;
      case diamond:
        paint.color = Colors.cyan;
        break;
      case rock:
        paint.color = Colors.grey;
        break;
      case dirt:
        paint.color = const Color(0xFF8B4513);
        break;
      case exit:
        paint.color = Colors.green;
        break;
      case key:
        paint.color = Colors.yellow;
        break;
      case lockedExit:
        paint.color = Colors.red;
        break;
      default:
        paint.color = const Color(0xFF111111);
    }
    canvas.drawRect(size.toRect(), paint);
  }
}