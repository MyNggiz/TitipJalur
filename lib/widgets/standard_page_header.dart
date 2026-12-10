import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../theme/app_design_tokens.dart';
import 'motion_graphics.dart';

/// Standardized top page header shared across all primary destinations
/// (`Home`, `Feed Rute`, `Titipan`, `Akun`) so title alignment, vertical
/// padding, subtitle rhythm, and action button geometry stay identical
/// when switching tabs.
class StandardPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  const StandardPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions = const [],
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.fromLTRB(
            AppDesignTokens.pageMargin,
            AppDesignTokens.spaceMd,
            AppDesignTokens.pageMargin,
            AppDesignTokens.spaceMd,
          ),
      constraints: const BoxConstraints(
        minHeight: AppDesignTokens.controlHeightMd + AppDesignTokens.spaceMd * 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppDesignTokens.spaceSm),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.headline(
                    color: AppDesignTokens.inkPrimary,
                    fontWeight: FontWeight.w700,
                    tabular: false,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.space2xs),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.sm(
                    color: AppDesignTokens.inkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: AppDesignTokens.spaceSm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppDesignTokens.spaceXs),
                  actions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Standardized circular `40x40` action button used inside [StandardPageHeader].
class HeaderCircleAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;
  final bool showBadgeDot;

  const HeaderCircleAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = AppDesignTokens.inkPrimary,
    this.showBadgeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ElasticTapScale(
        onTap: onTap,
        child: Container(
          width: AppDesignTokens.iconButtonSize,
          height: AppDesignTokens.iconButtonSize,
          decoration: BoxDecoration(
            color: AppDesignTokens.surfaceWhite,
            shape: BoxShape.circle,
            border: AppDesignTokens.flatHairline(),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: AppDesignTokens.iconSm + 2,
                color: iconColor,
              ),
              if (showBadgeDot)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppDesignTokens.primaryEmerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standardized compact pill CTA used inside [StandardPageHeader].
class HeaderPillAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const HeaderPillAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElasticTapScale(
      onTap: onTap,
      child: Container(
        height: AppDesignTokens.iconButtonSize,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
        ),
        decoration: const BoxDecoration(
          color: AppDesignTokens.primaryEmerald,
          borderRadius: AppDesignTokens.borderRadiusPill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppDesignTokens.iconXs + 1,
              color: Colors.white,
            ),
            const SizedBox(width: AppDesignTokens.spaceXs),
            Text(
              label,
              style: AppDesignTokens.sm(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized section header with consistent hierarchy, optional status dot,
/// and right-aligned action or badge.
class StandardSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Color? leadingDotColor;

  const StandardSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.leadingDotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leadingDotColor != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: leadingDotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppDesignTokens.spaceSm),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTokens.title(
              color: AppDesignTokens.inkPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppDesignTokens.spaceSm),
          trailing!,
        ],
      ],
    );
  }
}

/// Back button for pushed standalone screens matching [HeaderCircleAction].
class HeaderBackAction extends StatelessWidget {
  final VoidCallback onTap;

  const HeaderBackAction({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return HeaderCircleAction(
      icon: PhosphorIconsBold.arrowLeft,
      tooltip: 'Kembali',
      onTap: onTap,
    );
  }
}
