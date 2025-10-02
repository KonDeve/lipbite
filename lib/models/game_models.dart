import 'package:flutter/material.dart';

enum ItemType {
  apple,
  bread,
  water,
  syringe,
  medicine,
}

enum CharacterType {
  boy,
  man,
  oldMan,
}

enum CharacterNeed {
  apple,
  bread,
  water,
  syringe,
  medicine,
}

enum DistressLevel {
  level0,
  level1,
  level2,
  level3,
  happy,
}

class GameCharacter {
  final String id;
  final CharacterType type;
  final CharacterNeed need;
  final DistressLevel distressLevel;
  Offset position;
  bool isActive;
  bool needRevealed;
  double timeRemaining; // Timer for this character
  final double maxTime; // Maximum time for this character
  
  GameCharacter({
    required this.id,
    required this.type,
    required this.need,
    required this.distressLevel,
    required this.position,
    this.isActive = true,
    this.needRevealed = false,
    this.timeRemaining = 15.0, // Default 15 seconds
    this.maxTime = 15.0,
  });

  String get imagePath {
    String character = type.name.toLowerCase();
    if (character == 'oldman') character = 'Old Man';
    else character = character.substring(0, 1).toUpperCase() + character.substring(1);
    
    String level = distressLevel == DistressLevel.happy 
        ? 'Happy' 
        : 'Distress Level ${distressLevel.index}';
    
    return 'assets/Character/$character/$character $level.png';
  }

  bool canAcceptItem(ItemType item) {
    switch (need) {
      case CharacterNeed.apple:
        return item == ItemType.apple;
      case CharacterNeed.bread:
        return item == ItemType.bread;
      case CharacterNeed.water:
        return item == ItemType.water;
      case CharacterNeed.syringe:
        return item == ItemType.syringe;
      case CharacterNeed.medicine:
        return item == ItemType.medicine;
    }
  }
}

class GameItem {
  final ItemType type;
  final String name;
  final String imagePath;

  const GameItem({
    required this.type,
    required this.name,
    required this.imagePath,
  });

  static const List<GameItem> allItems = [
    GameItem(
      type: ItemType.apple,
      name: 'Apple',
      imagePath: 'assets/Items/Apple.png',
    ),
    GameItem(
      type: ItemType.bread,
      name: 'Bread',
      imagePath: 'assets/Items/Bread.png',
    ),
    GameItem(
      type: ItemType.water,
      name: 'Water',
      imagePath: 'assets/Items/Water.png',
    ),
    GameItem(
      type: ItemType.syringe,
      name: 'Syringe',
      imagePath: 'assets/Items/Syringe.png',
    ),
    GameItem(
      type: ItemType.medicine,
      name: 'Medicine',
      imagePath: 'assets/Items/Medicine.png',
    ),
  ];
}

class GameState {
  int lives;
  int level;
  double timeRemaining;
  int score;
  bool isGameOver;
  bool isLevelComplete;
  List<GameCharacter> characters;

  GameState({
    this.lives = 3,
    this.level = 1,
    this.timeRemaining = 60.0,
    this.score = 0,
    this.isGameOver = false,
    this.isLevelComplete = false,
    this.characters = const [],
  });

  GameState copyWith({
    int? lives,
    int? level,
    double? timeRemaining,
    int? score,
    bool? isGameOver,
    bool? isLevelComplete,
    List<GameCharacter>? characters,
  }) {
    return GameState(
      lives: lives ?? this.lives,
      level: level ?? this.level,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      score: score ?? this.score,
      isGameOver: isGameOver ?? this.isGameOver,
      isLevelComplete: isLevelComplete ?? this.isLevelComplete,
      characters: characters ?? this.characters,
    );
  }
}