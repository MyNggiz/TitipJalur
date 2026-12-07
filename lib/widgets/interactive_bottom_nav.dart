import 'package:flutter/material.dart';
import '../theme/app_design_tokens.dart';
import 'bento_motion.dart';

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

class InteractiveBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;

  const InteractiveBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  State<InteractiveBottomNav> createState() => _InteractiveBottomNavState();
}

class _InteractiveBottomNavState extends State<InteractiveBottomNav> {
  int? _hoveredIndex;
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDesignTokens.pageMargin,
          AppDesignTokens.spaceXs,
          AppDesignTokens.pageMargin,
          AppDesignTokens.spaceMd,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDesignTokens.spaceSm,
            vertical: AppDesignTokens.spaceXs,
          ),
          decoration: const BoxDecoration(
            color: AppDesignTokens.surfaceWhite,
            borderRadius: AppDesignTokens.borderRadiusPill,
            boxShadow: AppDesignTokens.shadowElevated,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(widget.items.length, (index) {
              final item = widget.items[index];
              final isSelected = index == widget.currentIndex;
              final isHovered = index == _hoveredIndex;
              final isPressed = index == _pressedIndex;

              double targetScale = 1.0;
              if (isPressed) {
                targetScale = 0.94;
              } else if (isHovered && !isSelected) {
                targetScale = 1.03;
              }

              final IconData currentIcon =
                  isSelected ? item.activeIcon : item.icon;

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
                        duration: Duration(milliseconds: isPressed ? 85 : 200),
                        curve: isPressed
                            ? Curves.easeOut
                            : BentoCurves.premiumBackOut,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDesignTokens.spaceXs,
                            horizontal: AppDesignTokens.spaceXs,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: BentoCurves.expoOut,
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppDesignTokens.primaryEmerald
                                          : (isHovered
                                              ? AppDesignTokens.surfaceMuted
                                              : Colors.transparent),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        transitionBuilder:
                                            (child, animation) =>
                                                ScaleTransition(
                                          scale: animation,
                                          child: child,
                                        ),
                                        child: Icon(
                                          currentIcon,
                                          key: ValueKey(
                                            '${item.label}_$isSelected',
                                          ),
                                          size: 18,
                                          color: isSelected
                                              ? Colors.white
                                              : AppDesignTokens.inkMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppDesignTokens.spaceXs),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppDesignTokens.xs(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppDesignTokens.emeraldDark
                                          : AppDesignTokens.inkMuted,
                                      height: AppDesignTokens.lineHeightTight,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.badgeCount != null &&
                                  item.badgeCount! > 0)
                                Positioned(
                                  top: -2,
                                  right: AppDesignTokens.spaceSm,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDesignTokens.spaceXs,
                                      vertical: 1,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppDesignTokens.dangerText,
                                      borderRadius:
                                          AppDesignTokens.borderRadiusPill,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Text(
                                      item.badgeCount! > 99
                                          ? '99+'
                                          : '${item.badgeCount}',
                                      style: AppDesignTokens.xs(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        height: AppDesignTokens.lineHeightTight,
                                        tabular: true,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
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
            }),
          ),
        ),
      ),
    );
  }
}
