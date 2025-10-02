import 'package:flutter/material.dart';
import '../models/game_models.dart';

class CharacterWidget extends StatefulWidget {
  final GameCharacter character;
  final Function(ItemType, String) onItemDropped;

  const CharacterWidget({
    super.key,
    required this.character,
    required this.onItemDropped,
  });

  @override
  State<CharacterWidget> createState() => _CharacterWidgetState();
}

class _CharacterWidgetState extends State<CharacterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _walkController;
  late Animation<double> _walkAnimation;

  @override
  void initState() {
    super.initState();
    _walkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _walkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _walkController,
      curve: Curves.easeInOut,
    ));
    
    _walkController.forward();
  }

  @override
  void dispose() {
    _walkController.dispose();
    super.dispose();
  }

  String _getNeedImagePath() {
    switch (widget.character.need) {
      case CharacterNeed.apple:
        return 'assets/Items/Apple.png';
      case CharacterNeed.bread:
        return 'assets/Items/Bread.png';
      case CharacterNeed.water:
        return 'assets/Items/Water.png';
      case CharacterNeed.syringe:
        return 'assets/Items/Syringe.png';
      case CharacterNeed.medicine:
        return 'assets/Items/Medicine.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    const double baseCharWidth = 80;
    const double baseCharHeight = 120;
    const double characterScale = 2.2;

    return AnimatedBuilder(
      animation: _walkAnimation,
      builder: (context, child) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Character (drag target)
            DragTarget<ItemType>(
              onAccept: (item) => widget.onItemDropped(item, widget.character.id),
              builder: (context, candidate, rejected) {
                return Transform.scale(
                  scale: characterScale * _walkAnimation.value,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    decoration: candidate.isNotEmpty
                        ? BoxDecoration(
                            border: Border.all(color: Colors.blue, width: 3),
                            borderRadius: BorderRadius.circular(8),
                          )
                        : null,
                    child: Image.asset(
                      widget.character.imagePath,
                      width: baseCharWidth,
                      height: baseCharHeight,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: baseCharWidth,
                        height: baseCharHeight,
                        color: Colors.grey,
                        alignment: Alignment.center,
                        child: const Icon(Icons.person, size: 48),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Timer bar (below character)
            Positioned(
              bottom: -30, // Below the character
              child: Container(
                width: baseCharWidth * 0.8, // Shorter width to prevent overlap
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.black, width: 1),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (widget.character.timeRemaining / widget.character.maxTime).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.character.timeRemaining > 5.0
                          ? Colors.green
                          : widget.character.timeRemaining > 2.0
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),

            // Bubble (above character)
            if (widget.character.isActive)
              Positioned(
                bottom: baseCharHeight * characterScale + 10, // Above character
                child: Opacity(
                  opacity: _walkAnimation.value.clamp(0, 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          offset: const Offset(0, 3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (w, anim) => ScaleTransition(scale: anim, child: w),
                      child: widget.character.needRevealed
                          ? SizedBox(
                              key: const ValueKey('need'),
                              width: 56,
                              height: 56,
                              child: Image.asset(
                                _getNeedImagePath(),
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(Icons.help_outline, size: 48),
                              ),
                            )
                          : const Text(
                              '...',
                              key: ValueKey('loading'),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}