import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../theme/app_design_tokens.dart';

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int? badgeCount;

  const NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount,
  });
}

/// Global 5-slot Stitch bottom navigation bar with elastic active pills and a
/// centered elevated '+' action button for creating a new errand.
class InteractiveBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  final VoidCallback? onCenterActionTap;

  const InteractiveBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.onCenterActionTap,
  });

  @override
  State<InteractiveBottomNav> createState() => _InteractiveBottomNavState();
}

class _InteractiveBottomNavState extends State<InteractiveBottomNav> {
  int? _hoveredIndex;
  int? _pressedIndex;
  bool _centerPressed = false;

  @override
  Widget build(BuildContext context) {
    final hasCenterButton =
        widget.onCenterActionTap != null && widget.items.length == 4;

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppDesignTokens.surfaceWhite,
          border: Border(
            top: BorderSide(color: AppDesignTokens.hairlineBorder, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceSm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < widget.items.length; i++) ...[
              if (hasCenterButton && i == 2) _buildCenterFab(),
              _buildNavSlot(i, widget.items[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCenterFab() {
    return Expanded(
      child: Tooltip(
        message: 'Buat Titipan Baru',
        child: Semantics(
          button: true,
          label: 'Buat Titipan Baru',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _centerPressed = true),
              onTapUp: (_) {
                setState(() => _centerPressed = false);
                widget.onCenterActionTap?.call();
              },
              onTapCancel: () => setState(() => _centerPressed = false),
              child: Align(
                alignment: Alignment.center,
                heightFactor: 1.0,
                child: Transform.translate(
                  offset: const Offset(0, -10),
                  child: AnimatedScale(
                    scale: _centerPressed ? 0.9 : 1.0,
                    duration: AppDesignTokens.motionElasticBounce,
                    curve: AppDesignTokens.curveElasticBounce,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppDesignTokens.primaryEmerald,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppDesignTokens.scaffoldBg,
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        PhosphorIconsBold.plus,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavSlot(int index, NavItem item) {
    final isSelected = index == widget.currentIndex;
    final isHovered = index == _hoveredIndex;
    final isPressed = index == _pressedIndex;

    double targetScale = 1.0;
    if (isPressed) {
      targetScale = 0.94;
    } else if (isHovered && !isSelected) {
      targetScale = 1.03;
    }

    final IconData currentIcon = isSelected ? item.activeIcon : item.icon;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: 'Navigasi tab ${item.label}',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hoveredIndex = index),
          onExit: (_) {
            if (_hoveredIndex == index) {
              setState(() => _hoveredIndex = null);
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressedIndex = index),
            onTapUp: (_) {
              setState(() => _pressedIndex = null);
              widget.onTap(index);
            },
            onTapCancel: () => setState(() => _pressedIndex = null),
            child: AnimatedScale(
              scale: targetScale,
              duration: Duration(milliseconds: isPressed ? 85 : 220),
              curve: isPressed
                  ? AppDesignTokens.curveStateChange
                  : AppDesignTokens.curveElasticBounce,
              child: AnimatedContainer(
                duration: AppDesignTokens.motionElasticBounce,
                curve: AppDesignTokens.curveElasticBounce,
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  vertical: AppDesignTokens.spaceXs,
                  horizontal: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppDesignTokens.emeraldSoftBg
                      : (isHovered
                          ? AppDesignTokens.surfaceSubtle
                          : Colors.transparent),
                  borderRadius: AppDesignTokens.borderRadiusPill,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: AppDesignTokens.motionStateChange,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                      child: Icon(
                        currentIcon,
                        key: ValueKey('${item.label}_$isSelected'),
                        size: 18,
                        color: isSelected
                            ? AppDesignTokens.primaryEmerald
                            : AppDesignTokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.space2xs),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTokens.xs(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppDesignTokens.primaryEmerald
                            : AppDesignTokens.inkSecondary,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
