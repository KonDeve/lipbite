import 'package:flutter/material.dart';
import '../models/game_models.dart';

class ItemBar extends StatelessWidget {
  final Function(ItemType) onItemDragged;

  const ItemBar({
    super.key,
    required this.onItemDragged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.brown.withOpacity(0.8),
        border: Border(
          top: BorderSide(color: Colors.brown.shade800, width: 3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: GameItem.allItems.map((item) {
          return DraggableItemWidget(
            item: item,
            onDragStarted: () => onItemDragged(item.type),
          );
        }).toList(),
      ),
    );
  }
}

class DraggableItemWidget extends StatefulWidget {
  final GameItem item;
  final VoidCallback onDragStarted;

  const DraggableItemWidget({
    super.key,
    required this.item,
    required this.onDragStarted,
  });

  @override
  State<DraggableItemWidget> createState() => _DraggableItemWidgetState();
}

class _DraggableItemWidgetState extends State<DraggableItemWidget> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Draggable<ItemType>(
      data: widget.item.type,
      onDragStarted: () {
        setState(() {
          _isDragging = true;
        });
        widget.onDragStarted();
      },
      onDragEnd: (details) {
        setState(() {
          _isDragging = false;
        });
      },
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Image.asset(
              widget.item.imagePath,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey,
                  child: Icon(
                    _getIconForItem(widget.item.type),
                    size: 40,
                  ),
                );
              },
            ),
          ),
        ),
      ),
      childWhenDragging: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey, width: 2),
        ),
        child: const Icon(
          Icons.drag_indicator,
          color: Colors.grey,
          size: 24,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _isDragging ? Colors.grey.withOpacity(0.5) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isDragging ? Colors.blue : Colors.grey,
            width: 2,
          ),
          boxShadow: _isDragging
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset(
            widget.item.imagePath,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey,
                child: Icon(
                  _getIconForItem(widget.item.type),
                  size: 40,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  IconData _getIconForItem(ItemType type) {
    switch (type) {
      case ItemType.apple:
        return Icons.apple;
      case ItemType.bread:
        return Icons.bakery_dining;
      case ItemType.water:
        return Icons.water_drop;
      case ItemType.syringe:
        return Icons.medical_services;
      case ItemType.medicine:
        return Icons.medication;
    }
  }
}