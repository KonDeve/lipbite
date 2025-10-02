import 'package:flutter/material.dart';
import '../models/game_models.dart';

class GameUI extends StatelessWidget {
  final GameState gameState;

  const GameUI({
    super.key,
    required this.gameState,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Lives
                Row(
                  children: [
                    for (int i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          i < gameState.lives ? Icons.favorite : Icons.favorite_border,
                          color: i < gameState.lives ? Colors.red : Colors.grey,
                          size: 32,
                        ),
                      ),
                  ],
                ),
                
                // Level and Score
                Column(
                  children: [
                    Text(
                      'Level ${gameState.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Score: ${gameState.score}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Timer Bar
            Container(
              width: double.infinity,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: gameState.timeRemaining / 60.0,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    gameState.timeRemaining > 20
                        ? Colors.green
                        : gameState.timeRemaining > 10
                            ? Colors.orange
                            : Colors.red,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Timer Text
            Text(
              '${gameState.timeRemaining.toStringAsFixed(1)}s',
              style: TextStyle(
                color: gameState.timeRemaining > 10 ? Colors.white : Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}