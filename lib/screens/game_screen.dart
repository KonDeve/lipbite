import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/game_models.dart';
import '../widgets/character_widget.dart';
import '../widgets/item_bar.dart';
import '../widgets/game_ui.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
  late GameState gameState;
  late Timer gameTimer;
  late Timer characterSpawnTimer;
  final math.Random random = math.Random();
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    gameState = GameState();
    _startGameTimer();
    _startCharacterSpawnTimer();
  }

  void _startGameTimer() {
    gameTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (gameState.timeRemaining <= 0) {
        _endLevel();
        return;
      }
      
      setState(() {
        // Update game timer
        gameState = gameState.copyWith(
          timeRemaining: gameState.timeRemaining - 0.1,
        );
        
        // Update character timers
        final updatedCharacters = <GameCharacter>[];
        for (final character in gameState.characters) {
          character.timeRemaining -= 0.1;
          if (character.timeRemaining <= 0) {
            // Character timer expired - lose a heart
            _handleCharacterTimeout(character.id);
          } else {
            updatedCharacters.add(character);
          }
        }
        
        gameState = gameState.copyWith(characters: updatedCharacters);
      });
    });
  }

  void _startCharacterSpawnTimer() {
    _scheduleNextSpawn();
  }

  void _scheduleNextSpawn() {
    // Enhanced difficulty progression with multiple factors
    // Base interval gets shorter with higher levels (more aggressive)
    final baseMin = math.max(2500 - (gameState.level * 400), 800); // Minimum interval
    final baseMax = math.max(4500 - (gameState.level * 500), 1500); // Maximum interval
    
    final randomInterval = baseMin + random.nextInt(baseMax - baseMin);
    
    characterSpawnTimer = Timer(
      Duration(milliseconds: randomInterval),
      () {
        if (!gameState.isGameOver && !gameState.isLevelComplete) {
          _spawnCharacter();
          _scheduleNextSpawn(); // Schedule the next random spawn
        }
      },
    );
  }

  void _spawnCharacter() {
    // Increase max characters on screen based on level
    final maxCharacters = math.min(3 + (gameState.level ~/ 3), 6); // More characters in higher levels
    if (gameState.characters.length >= maxCharacters) return;

    final characterTypes = CharacterType.values;
    final needs = CharacterNeed.values;
    
    // Higher levels have more stressed characters (higher distress levels)
    final availableDistressLevels = <DistressLevel>[];
    availableDistressLevels.add(DistressLevel.level1);
    if (gameState.level >= 2) availableDistressLevels.add(DistressLevel.level2);
    if (gameState.level >= 4) availableDistressLevels.add(DistressLevel.level3);
    
    // Characters get shorter time limits as levels increase
    final baseTime = math.max(18.0 - (gameState.level * 1.5), 8.0); // From 18s down to 8s minimum
    final characterTime = baseTime + (random.nextDouble() * 4.0 - 2.0); // ±2 seconds variation

    final character = GameCharacter(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: characterTypes[random.nextInt(characterTypes.length)],
      need: needs[random.nextInt(needs.length)],
      distressLevel: availableDistressLevels[random.nextInt(availableDistressLevels.length)],
      position: _getRandomPosition(),
      timeRemaining: characterTime.clamp(6.0, 20.0), // Ensure reasonable bounds
      maxTime: characterTime.clamp(6.0, 20.0),
    );

    setState(() {
      gameState = gameState.copyWith(
        characters: [...gameState.characters, character],
      );
    });

    // Reveal need after varying delay based on level (harder levels = longer delay)
    final revealDelay = math.min(2.0 + (gameState.level * 0.5), 5.0); // From 2s to max 5s
    Timer(Duration(milliseconds: (revealDelay * 1000).round()), () {
      _revealCharacterNeed(character.id);
    });
  }

  Offset _getRandomPosition() {
    final screenSize = MediaQuery.of(context).size;
    
    // Position characters in a horizontal line in front of the table
    final numberOfCharacters = gameState.characters.length;
    final characterSpacing = 180.0; // Spacing between characters
    
    // Calculate the total width needed for all characters
    final totalWidth = numberOfCharacters * characterSpacing;
    
    // Center the entire row of characters
    final centerX = screenSize.width / 2;
    final startX = centerX - (totalWidth / 2);
    final characterX = startX + (numberOfCharacters * characterSpacing);
    
    // Y position should be in front of the table (bottom area)
    final characterY = screenSize.height * 0.7;
    
    return Offset(characterX, characterY);
  }

  void _revealCharacterNeed(String characterId) {
    setState(() {
      final updatedCharacters = gameState.characters.map((char) {
        if (char.id == characterId) {
          char.needRevealed = true;
        }
        return char;
      }).toList();
      
      gameState = gameState.copyWith(characters: updatedCharacters);
    });
  }

  void _onItemDropped(ItemType item, String characterId) {
    final character = gameState.characters.firstWhere(
      (char) => char.id == characterId,
    );

    if (character.canAcceptItem(item)) {
      _handleCorrectMatch(characterId);
    } else {
      _handleIncorrectMatch();
    }
  }

  void _handleCharacterTimeout(String characterId) {
    setState(() {
      // Remove the character
      final updatedCharacters = gameState.characters
          .where((char) => char.id != characterId)
          .toList();
      
      // Lose a life
      gameState = gameState.copyWith(
        characters: updatedCharacters,
        lives: gameState.lives - 1,
      );
    });

    _showFeedback('Time\'s up! Lost a life!', Colors.red);

    if (gameState.lives <= 0) {
      _gameOver();
    }
  }

  void _handleCorrectMatch(String characterId) {
    setState(() {
      final updatedCharacters = gameState.characters
          .where((char) => char.id != characterId)
          .toList();
      
      gameState = gameState.copyWith(
        characters: updatedCharacters,
        score: gameState.score + 10,
      );
    });

    // Show success feedback
    _showFeedback('Great!', Colors.green);
  }

  void _handleIncorrectMatch() {
    setState(() {
      // Reduce all characters' remaining time by 5 seconds as penalty
      final updatedCharacters = gameState.characters.map((character) {
        character.timeRemaining = math.max(character.timeRemaining - 5.0, 0.5);
        return character;
      }).toList();
      
      gameState = gameState.copyWith(
        lives: gameState.lives - 1,
        characters: updatedCharacters,
      );
    });

    _showFeedback('Wrong match! All timers reduced by 5 seconds!', Colors.red);

    if (gameState.lives <= 0) {
      _gameOver();
    }
  }

  void _showFeedback(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _endLevel() {
    characterSpawnTimer.cancel();
    gameTimer.cancel();
    
    setState(() {
      gameState = gameState.copyWith(isLevelComplete: true);
    });

    _showLevelCompleteDialog();
  }

  void _gameOver() {
    characterSpawnTimer.cancel();
    gameTimer.cancel();
    
    setState(() {
      gameState = gameState.copyWith(isGameOver: true);
    });

    _showGameOverDialog();
  }

  void _showLevelCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('LEVEL COMPLETE!'),
        content: Text('Score: ${gameState.score}'),
        actions: [
          ElevatedButton(
            onPressed: _nextLevel,
            child: const Text('Next Level'),
          ),
        ],
      ),
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('GAME OVER'),
        content: Text('Final Score: ${gameState.score}'),
        actions: [
          ElevatedButton(
            onPressed: _restartGame,
            child: const Text('Retry'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Main Menu'),
          ),
        ],
      ),
    );
  }

  void _nextLevel() {
    Navigator.pop(context); // Close dialog
    setState(() {
      gameState = gameState.copyWith(
        level: gameState.level + 1,
        timeRemaining: 60.0,
        isLevelComplete: false,
        characters: [],
      );
    });
    _startGameTimer();
    _startCharacterSpawnTimer();
  }

  void _restartGame() {
    Navigator.pop(context); // Close dialog
    setState(() {
      gameState = GameState();
    });
    _startGameTimer();
    _startCharacterSpawnTimer();
  }

  @override
  void dispose() {
    gameTimer.cancel();
    characterSpawnTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/Background/Feeding Room.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Game UI (timer, lives, score)
              GameUI(gameState: gameState),
              
              // Main game area
              Expanded(
                child: Stack(
                  children: [
                    // Characters in a centered row
                    Positioned(
                      bottom: 50, // Moved down closer to item bar
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: gameState.characters.map((character) => 
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: CharacterWidget(
                              character: character,
                              onItemDropped: _onItemDropped,
                            ),
                          ),
                        ).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Item bar at bottom
              ItemBar(onItemDragged: (item) {}),
            ],
          ),
        ),
      ),
    );
  }
}