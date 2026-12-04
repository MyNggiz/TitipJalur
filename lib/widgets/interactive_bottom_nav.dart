import 'package:flutter/material.dart';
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
  static const Color _matteBlack = Color(0xFF09090B);
  static const Color _inactiveGray = Color(0xFF6B7280);
  static const Color _hairlineBorder = Color(0xFFE5E7EB);

  int? _hoveredIndex;
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: _hairlineBorder, width: 1),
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
                            vertical: 2,
                            horizontal: 4,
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
                                          ? _matteBlack
                                          : (isHovered
                                              ? const Color(0xFFF3F4F6)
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
                                          size: 18.5,
                                          color: isSelected
                                              ? Colors.white
                                              : _inactiveGray,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 10.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? _matteBlack
                                          : _inactiveGray,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.badgeCount != null &&
                                  item.badgeCount! > 0)
                                Positioned(
                                  top: -2,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Text(
                                      item.badgeCount! > 99
                                          ? '99+'
                                          : '${item.badgeCount}',
                                      style: const TextStyle(
                                        fontFamily: 'Roboto',
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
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
