import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../theme/app_design_tokens.dart';

class LoadingStateView extends StatelessWidget {
  final String? message;
  final Color? color;

  const LoadingStateView({
    super.key,
    this.message = 'Memuat data...',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDesignTokens.sectionSpacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: AppDesignTokens.cardInsets,
              decoration: BoxDecoration(
                color: AppDesignTokens.surfaceWhite,
                shape: BoxShape.circle,
                border: AppDesignTokens.flatHairline(),
              ),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
                strokeWidth: 2.8,
              ),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: AppDesignTokens.cardPadding),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppDesignTokens.body(
                  color: AppDesignTokens.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppDesignTokens.sectionSpacing),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: const Column(
                children: [
                  _SkeletonPreviewCard(opacity: 0.9),
                  SizedBox(height: AppDesignTokens.spaceMd),
                  _SkeletonPreviewCard(opacity: 0.55),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonPreviewCard extends StatelessWidget {
  final double opacity;
  const _SkeletonPreviewCard({this.opacity = 1.0});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        padding: AppDesignTokens.cardInsets,
        decoration: BoxDecoration(
          color: AppDesignTokens.surfaceWhite,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: AppDesignTokens.flatHairline(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.surfaceMuted,
                    borderRadius: AppDesignTokens.borderRadiusSm,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 54,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.emeraldSoftBg,
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDesignTokens.spaceMd),
            Container(
              width: 210,
              height: 14,
              decoration: const BoxDecoration(
                color: AppDesignTokens.surfaceMuted,
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceSm),
            Container(
              width: 150,
              height: 12,
              decoration: const BoxDecoration(
                color: AppDesignTokens.surfaceMuted,
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final Widget? action;
  final bool showIllustration;
  final String illustrationAsset;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.action,
    this.showIllustration = true,
    this.illustrationAsset = 'assets/images/empty_errand.png',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.space3xl,
          vertical: AppDesignTokens.sectionSpacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showIllustration)
              Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  shape: BoxShape.circle,
                  border: AppDesignTokens.flatHairline(),
                ),
                padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                child: ClipOval(
                  child: Image.asset(
                    illustrationAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      icon ?? PhosphorIconsRegular.package,
                      size: 48,
                      color: AppDesignTokens.primaryEmerald,
                    ),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(AppDesignTokens.sectionSpacing),
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  shape: BoxShape.circle,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: Icon(
                  icon ?? PhosphorIconsRegular.package,
                  size: 44,
                  color: AppDesignTokens.inkSubtle,
                ),
              ),
            const SizedBox(height: AppDesignTokens.sectionSpacing),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppDesignTokens.title(
                color: AppDesignTokens.inkPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceSm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppDesignTokens.body(
                color: AppDesignTokens.inkMuted,
                height: AppDesignTokens.lineHeightBody,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final IconData? icon;

  const ErrorStateView({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.space3xl,
          vertical: AppDesignTokens.sectionSpacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDesignTokens.sectionSpacing),
              decoration: const BoxDecoration(
                color: AppDesignTokens.dangerBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? PhosphorIconsBold.warningCircle,
                size: 44,
                color: AppDesignTokens.dangerText,
              ),
            ),
            const SizedBox(height: AppDesignTokens.sectionSpacing),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppDesignTokens.title(
                color: AppDesignTokens.inkStrong,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceSm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppDesignTokens.body(
                color: AppDesignTokens.inkMuted,
                height: AppDesignTokens.lineHeightBody,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(PhosphorIconsBold.arrowsClockwise, size: 17),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppDesignTokens.primaryEmerald,
                  foregroundColor: AppDesignTokens.surfaceWhite,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.sectionSpacing,
                    vertical: AppDesignTokens.spaceMd,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
