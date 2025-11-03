import 'package:flutter/material.dart';
import '../models/tag_model.dart';

class TagChip extends StatefulWidget {
  final TagModel tag;
  final VoidCallback? onTap;
  final bool selected;
  final bool showDelete;

  const TagChip({
    super.key,
    required this.tag,
    this.onTap,
    this.selected = false,
    this.showDelete = false,
  });

  @override
  State<TagChip> createState() => _TagChipState();
}

class _TagChipState extends State<TagChip> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', ''), radix: 16) + 0xFF000000);
    } catch (e) {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(widget.tag.color);
    
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.selected ? color : color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: widget.selected ? Border.all(color: color, width: 2) : null,
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.tag.name,
                style: TextStyle(
                  color: widget.selected ? Colors.white : color,
                  fontSize: 12,
                  fontWeight: widget.selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (widget.showDelete) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () {
                    // Handle delete
                  },
                  child: Icon(
                    Icons.close,
                    size: 14,
                    color: widget.selected ? Colors.white : color,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

