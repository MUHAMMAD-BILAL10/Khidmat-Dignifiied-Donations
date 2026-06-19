import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/request_entity.dart';

/// Animated category selection card
class CategoryCard extends StatefulWidget {
  final RequestCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
    this.title,
    this.subtitle,
  });

  final String? title;
  final String? subtitle;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon() {
    switch (widget.category) {
      case RequestCategory.money:
        return Icons.attach_money_rounded;
      case RequestCategory.groceries:
        return Icons.shopping_basket_rounded;
      case RequestCategory.clothes:
        return Icons.checkroom_rounded;
      case RequestCategory.household:
        return Icons.home_rounded;
      case RequestCategory.blood:
        return Icons.bloodtype_rounded;
      case RequestCategory.wedding:
        return Icons.favorite_rounded;
      case RequestCategory.funeral:
        return Icons.church_rounded;
    }
  }

  Color _getCategoryColor() {
    switch (widget.category) {
      case RequestCategory.money:
        return const Color(0xFF4CAF50);
      case RequestCategory.groceries:
        return const Color(0xFFFF9800);
      case RequestCategory.clothes:
        return const Color(0xFF2196F3);
      case RequestCategory.household:
        return const Color(0xFF9C27B0);
      case RequestCategory.blood:
        return const Color(0xFFE53935); // Red for blood
      case RequestCategory.wedding:
        return const Color(0xFFD81B60); // Pink for wedding
      case RequestCategory.funeral:
        return const Color(0xFF455A64); // Slate for funeral
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor();
    final colors = AppTheme.of(context);

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: widget.isSelected
                ? color.withValues(alpha: 0.1)
                : colors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isSelected
                  ? color
                  : colors.isDark
                  ? Colors.grey.shade700
                  : Colors.grey.shade200,
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon container with gradient
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: widget.isSelected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [color.withValues(alpha: 0.8), color],
                        )
                      : null,
                  color: widget.isSelected
                      ? null
                      : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getCategoryIcon(),
                  size: 32,
                  color: widget.isSelected ? Colors.white : color,
                ),
              ),
              const SizedBox(height: 12),
              // Category name
              Text(
                widget.title ?? widget.category.displayName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: widget.isSelected
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: widget.isSelected ? color : colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  widget.subtitle ?? widget.category.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Selected indicator
              if (widget.isSelected) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Selected',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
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
