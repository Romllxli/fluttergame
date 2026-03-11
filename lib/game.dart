import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'world.dart';
import 'player.dart';
import 'hud.dart';
import 'enemy.dart';

class DiamondRushGame extends FlameGame {

  static const List<List<List<int>>> levels = [
    [
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
      [1,4,6,6,2,6,6,6,6,2,6,6,6,6,6,1],
      [1,6,1,1,6,1,6,3,6,6,1,6,3,6,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,2,1],
      [1,2,1,6,1,1,6,6,1,1,6,6,1,1,6,1],
      [1,6,6,6,6,6,3,6,6,6,6,3,6,6,6,1],
      [1,6,3,6,6,6,6,6,7,6,6,6,6,3,6,1],
      [1,6,6,1,1,6,2,6,6,2,6,6,1,6,6,1],
      [1,2,6,6,6,6,6,6,6,6,6,6,6,6,2,1],
      [1,6,6,1,6,6,3,6,6,3,6,6,1,6,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,5,1],
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
    ],
    [
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
      [1,4,6,6,6,2,6,6,6,6,2,6,6,6,6,1],
      [1,6,1,6,1,6,3,6,1,6,6,1,6,3,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,2,1],
      [1,2,6,1,1,6,6,1,6,1,6,6,1,6,6,1],
      [1,6,6,6,6,6,3,6,6,6,3,6,6,6,6,1],
      [1,6,3,6,8,6,6,6,0,6,6,0,6,3,6,1],
      [1,6,6,1,1,6,2,6,6,2,6,6,1,6,6,1],
      [1,2,6,6,6,6,6,6,6,6,6,6,6,6,2,1],
      [1,6,6,1,6,6,3,6,7,3,6,6,1,6,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,9,1],
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
    ],
    [
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
      [1,4,6,2,6,6,6,2,6,6,6,2,6,6,6,1],
      [1,6,1,6,1,3,6,6,1,6,3,6,1,6,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,2,1],
      [1,2,1,6,1,6,7,6,1,6,6,1,1,6,6,1],
      [1,6,6,6,6,3,6,6,6,3,6,6,6,6,6,1],
      [1,6,3,6,6,6,6,8,6,6,6,6,6,3,6,1],
      [1,6,6,1,1,6,2,6,6,2,6,6,1,6,6,1],
      [1,2,6,6,6,6,6,6,7,6,6,6,6,6,2,1],
      [1,6,6,1,6,3,6,6,6,3,6,6,1,6,6,1],
      [1,6,6,6,6,6,6,6,6,6,6,6,6,6,9,1],
      [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
    ],
  ];

  int currentLevel = 0;
  late List<List<int>> map;
  late Player _player;
  final List<Enemy> _enemies = [];
  int diamonds = 0;
  int totalDiamonds = 0;
  bool hasKey = false;
  late TextComponent _scoreText;
  late TextComponent _levelText;
  bool gameOver = false;
  double _rockTimer = 0;
  final double _rockInterval = 0.3;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final tileW = (size.x / cols).floor();
    final tileH = (size.y * 0.55 / rows).floor();
    tileSize = tileW < tileH ? tileW : tileH;

    final mapHeight = rows * tileSize.toDouble();
    final mapBottom = size.y * 0.55;
    offsetY = (mapBottom - mapHeight) / 2;

    await FlameAudio.audioCache.loadAll([
      'collect.wav',
      'explosion.wav',
      'death.wav',
      'win.wav',
      'rock_fall.wav',
    ]);

    _loadLevel(currentLevel);
  }

  void _loadLevel(int level) {
    removeAll(children.toList());
    _enemies.clear();
    diamonds = 0;
    totalDiamonds = 0;
    hasKey = false;
    gameOver = false;
    _rockTimer = 0;

    map = levels[level].map((r) => List<int>.from(r)).toList();
    _buildMap();
    _spawnPlayer();
    _spawnEnemies();
    _addUI();
    _addControls();
  }

  void _buildMap() {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final type = map[row][col];
        if (type == diamond) totalDiamonds++;
        if (type != player && type != enemy) {
          final tile = TileComponent(type, col, row);
          tile.position.y += offsetY;
          add(tile);
        }
      }
    }
  }

  void _spawnPlayer() {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (map[row][col] == player) {
          _player = Player(col, row);
          add(_player);
          return;
        }
      }
    }
  }

  void _spawnEnemies() {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (map[row][col] == enemy) {
          final e = Enemy(col, row, dirCol: 1, dirRow: 0);
          _enemies.add(e);
          add(e);
        }
      }
    }
  }

  void _addUI() {
    _scoreText = TextComponent(
      text: '💎 0 / $totalDiamonds',
      position: Vector2(10, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
    );
    add(_scoreText);

    _levelText = TextComponent(
      text: 'Уровень ${currentLevel + 1}',
      position: Vector2(size.x - 10, 10),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
    );
    add(_levelText);
  }

  void _addControls() {
    final btnSize = 70.0;
    final gap = 8.0;
    final baseX = size.x / 2 - btnSize - gap / 2;
    final mapBottom = rows * tileSize.toDouble() + offsetY;
    final baseY = mapBottom + (size.y - mapBottom - btnSize * 3 - gap * 2) / 2;

    add(HudButton(dCol: 0, dRow: -1, label: '▲',
        position: Vector2(baseX + btnSize + gap, baseY)));
    add(HudButton(dCol: -1, dRow: 0, label: '◀',
        position: Vector2(baseX, baseY + btnSize + gap)));
    add(HudButton(dCol: 1, dRow: 0, label: '▶',
        position: Vector2(baseX + (btnSize + gap) * 2, baseY + btnSize + gap)));
    add(HudButton(dCol: 0, dRow: 1, label: '▼',
        position: Vector2(baseX + btnSize + gap, baseY + (btnSize + gap) * 2)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameOver) return;

    for (final e in List.from(_enemies)) {
      e.tick(dt, map, _killPlayer, _player.col, _player.row);
    }

    for (final e in _enemies) {
      if (e.col == _player.col && e.row == _player.row) {
        _killPlayer();
        return;
      }
    }

    _rockTimer += dt;
    if (_rockTimer >= _rockInterval) {
      _rockTimer = 0;
      _updateRocks();
    }
  }

  void _updateRocks() {
    for (int row = rows - 2; row >= 0; row--) {
      for (int col = 1; col < cols - 1; col++) {
        if (map[row][col] == rock) {
          _tryFallRock(col, row);
        }
      }
    }
  }

  void _tryFallRock(int col, int row) {
    final below = row + 1;
    if (below >= rows) return;

    if (map[below][col] == empty) {
      _moveRock(col, row, col, below);
      return;
    }

    if (map[below][col] == rock || map[below][col] == wall) {
      if (col - 1 > 0 &&
          map[row][col - 1] == empty &&
          map[below][col - 1] == empty) {
        _moveRock(col, row, col - 1, below);
        return;
      }
      if (col + 1 < cols - 1 &&
          map[row][col + 1] == empty &&
          map[below][col + 1] == empty) {
        _moveRock(col, row, col + 1, below);
        return;
      }
    }
  }

  void _moveRock(int fromCol, int fromRow, int toCol, int toRow) {
    map[fromRow][fromCol] = empty;
    map[toRow][toCol] = rock;
    _replaceTile(fromCol, fromRow, empty);
    _replaceTile(toCol, toRow, rock);

    FlameAudio.play('rock_fall.wav', volume: 1.0);

    if (toCol == _player.col && toRow == _player.row) {
      _killPlayer();
      return;
    }

    for (final e in List.from(_enemies)) {
      if (e.col == toCol && e.row == toRow) {
        _killEnemy(e, toCol, toRow);
        return;
      }
    }
  }

  void _killEnemy(Enemy e, int col, int row) {
    _enemies.remove(e);
    e.removeFromParent();
    map[row][col] = empty;
    FlameAudio.play('explosion.wav', volume: 1.0);
    add(_ExplosionEffect(col, row));
  }

  void movePlayer(int dCol, int dRow) {
    if (gameOver) return;
    final newCol = _player.col + dCol;
    final newRow = _player.row + dRow;

    if (newCol < 0 || newRow < 0 || newCol >= cols || newRow >= rows) return;

    final target = map[newRow][newCol];
    if (target == wall) return;

    if (target == rock && dRow == 0) {
      final pushCol = newCol + dCol;
      if (pushCol >= 0 && pushCol < cols && map[newRow][pushCol] == empty) {
        map[newRow][pushCol] = rock;
        map[newRow][newCol] = empty;
        _replaceTile(newCol, newRow, empty);
        _replaceTile(pushCol, newRow, rock);
      } else {
        return;
      }
    } else if (target == rock) {
      return;
    }

    if (target == enemy) {
      _killPlayer();
      return;
    }

    if (target == diamond) {
      diamonds++;
      _scoreText.text = '💎 $diamonds / $totalDiamonds';
      FlameAudio.play('collect.wav', volume: 1.0);
    }

    if (target == key) {
      hasKey = true;
      _scoreText.text = '💎 $diamonds / $totalDiamonds  🔑';
      FlameAudio.play('collect.wav', volume: 1.0);
    }

    if (target == lockedExit) {
      if (hasKey) {
        _nextLevel();
        return;
      } else {
        return;
      }
    }

    if (target == exit) {
      _nextLevel();
      return;
    }

    map[newRow][newCol] = empty;
    _replaceTile(newCol, newRow, empty);
    map[_player.row][_player.col] = empty;
    _player.moveTo(newCol, newRow);
  }

  void _replaceTile(int col, int row, int type) {
    children.whereType<TileComponent>().where((t) {
      return (t.position.x / tileSize).round() == col &&
          ((t.position.y - offsetY) / tileSize).round() == row;
    }).forEach((t) => t.removeFromParent());
    if (type != empty) {
      final tile = TileComponent(type, col, row);
      tile.position.y += offsetY;
      add(tile);
    }
  }

  void _killPlayer() {
    if (gameOver) return;
    FlameAudio.play('death.wav', volume: 1.0);
    _showGameOver();
  }

  void _nextLevel() {
    FlameAudio.play('win.wav', volume: 1.0);
    if (currentLevel + 1 < levels.length) {
      currentLevel++;
      _loadLevel(currentLevel);
    } else {
      gameOver = true;
      _showOverlay('🏆 Игра пройдена!\nВсе уровни!', Colors.yellow);
    }
  }

  void _showGameOver() {
    gameOver = true;
    _showOverlay('💀 Game Over!', Colors.red);
  }

  void _showOverlay(String msg, Color color) {
    add(RectangleComponent(
      position: Vector2.zero(),
      size: size,
      paint: Paint()..color = Colors.black.withOpacity(0.6),
    ));
    add(TextComponent(
      text: msg,
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y / 2 - 40),
      textRenderer: TextPaint(
        style: TextStyle(
          color: color,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
        ),
      ),
    ));
    overlays.add('restart');
  }
}

class _ExplosionEffect extends PositionComponent {
  double _timer = 0;
  final double _duration = 0.5;

  _ExplosionEffect(int col, int row)
      : super(
    position: Vector2(
      col * tileSize.toDouble(),
      row * tileSize.toDouble() + offsetY,
    ),
    size: Vector2.all(tileSize.toDouble()),
  );

  @override
  void update(double dt) {
    _timer += dt;
    if (_timer >= _duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final s = tileSize.toDouble();
    final progress = _timer / _duration;
    final radius = s * 0.5 * (1 - progress);
    final alpha = (1 - progress);
    canvas.drawCircle(Offset(s / 2, s / 2), radius * 1.2,
        Paint()..color = Colors.orange.withOpacity(alpha));
    canvas.drawCircle(Offset(s / 2, s / 2), radius * 0.7,
        Paint()..color = Colors.yellow.withOpacity(alpha));
  }
}