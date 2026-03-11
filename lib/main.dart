import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game.dart';
import 'menu.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Diamond Rush',
      debugShowCheckedModeBanner: false,
      home: MenuScreen(),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GameWidget<DiamondRushGame>(
      game: DiamondRushGame(),
      overlayBuilderMap: {
        'restart': (context, game) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 180),
              _buildButton('🔄  ЗАНОВО', Colors.cyan, () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              }),
              const SizedBox(height: 16),
              _buildButton('🏠  МЕНЮ', Colors.white54, () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MenuScreen()),
                );
              }),
            ],
          ),
        ),
      },
    );
  }

  Widget _buildButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
          color: Colors.black45,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}