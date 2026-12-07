import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../theme/app_design_tokens.dart';
import 'bento_motion.dart';

class ErrandCard extends StatelessWidget {
  final ErrandModel errand;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final bool showAction;
  final EdgeInsetsGeometry? margin;

  const ErrandCard({
    super.key,
    required this.errand,
    this.onTap,
    this.onAccept,
    this.showAction = true,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final categorySpec = ErrandCategorySpec.resolve(errand.category);

    final cardWidget = BentoPressScale(
      pressedScale: 0.985,
      hoverScale: 1.0,
      onTap: onTap,
      child: Container(
        margin: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.pageMargin,
              vertical: AppDesignTokens.spaceSm,
            ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: categorySpec.gradientColors,
            stops: const [0.0, 0.55, 1.0],
          ),
          borderRadius: AppDesignTokens.borderRadiusCard,
          boxShadow: AppDesignTokens.shadowCard,
        ),
        child: ClipRRect(
          borderRadius: AppDesignTokens.borderRadiusCard,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppDesignTokens.borderRadiusCard,
              splashColor: categorySpec.foregroundColor.withValues(alpha: 0.08),
              highlightColor: Colors.white.withValues(alpha: 0.25),
              child: Padding(
                padding: AppDesignTokens.cardInsets,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row: Clean borderless frosted category pill + requester + status pill
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.spaceSm,
                            vertical: AppDesignTokens.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.80),
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                categorySpec.icon,
                                size: 13,
                                color: AppDesignTokens.inkStrong,
                              ),
                              const SizedBox(width: AppDesignTokens.spaceXs),
                              Text(
                                errand.category,
                                style: AppDesignTokens.xs(
                                  fontWeight: FontWeight.w700,
                                  color: AppDesignTokens.inkStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Expanded(
                          child: Text(
                            'Oleh ${errand.requester}',
                            style: AppDesignTokens.sm(
                              color: AppDesignTokens.inkSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceXs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.spaceSm,
                            vertical: AppDesignTokens.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.84),
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: errand.status.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppDesignTokens.spaceXs),
                              Text(
                                errand.status.label,
                                style: AppDesignTokens.xs(
                                  fontWeight: FontWeight.w700,
                                  color: errand.status.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Title
                    Text(
                      errand.item,
                      style: AppDesignTokens.subhead(
                        fontWeight: FontWeight.w800,
                        color: AppDesignTokens.inkStrong,
                        letterSpacing: -0.25,
                        height: AppDesignTokens.lineHeightTitle,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Clean borderless route indicator
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: categorySpec.foregroundColor
                                      .withValues(alpha: 0.24),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: categorySpec.foregroundColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppDesignTokens.spaceSm),
                              Expanded(
                                child: Text(
                                  errand.pickup,
                                  style: AppDesignTokens.sm(
                                    color: AppDesignTokens.inkSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.25),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                height: AppDesignTokens.spaceSm,
                                child: VerticalDivider(
                                  color: categorySpec.foregroundColor
                                      .withValues(alpha: 0.35),
                                  thickness: 1.5,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: categorySpec.foregroundColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppDesignTokens.spaceSm),
                              Expanded(
                                child: Text(
                                  errand.dropoff,
                                  style: AppDesignTokens.sm(
                                    color: AppDesignTokens.inkStrong,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),
                    Divider(
                      height: 1,
                      color:
                          categorySpec.foregroundColor.withValues(alpha: 0.14),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Footer: tip, distance, and emerald / frosted action pill
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              errand.formattedTip,
                              style: AppDesignTokens.subhead(
                                fontWeight: FontWeight.w800,
                                color: AppDesignTokens.inkStrong,
                                letterSpacing: -0.25,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.spaceXs),
                            Row(
                              children: [
                                const Icon(
                                  PhosphorIconsBold.navigationArrow,
                                  size: 12,
                                  color: AppDesignTokens.inkSecondary,
                                ),
                                const SizedBox(width: AppDesignTokens.spaceXs),
                                Text(
                                  '${errand.distanceKm.toStringAsFixed(1)} km',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkSecondary,
                                    fontWeight: FontWeight.w600,
                                    tabular: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (showAction && errand.status == OrderStatus.open)
                          Semantics(
                            button: true,
                            label: 'Ambil titipan ${errand.item}',
                            child: SizedBox(
                              height: 36,
                              child: ElevatedButton(
                                onPressed: onAccept,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppDesignTokens.primaryEmerald,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.cardPadding,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius:
                                        AppDesignTokens.borderRadiusPill,
                                  ),
                                ),
                                child: const Text('Ambil Titipan'),
                              ),
                            ),
                          )
                        else if (onTap != null)
                          Semantics(
                            button: true,
                            label: 'Lihat detail titipan ${errand.item}',
                            child: SizedBox(
                              height: 36,
                              child: TextButton.icon(
                                onPressed: onTap,
                                icon: const Icon(
                                  PhosphorIconsBold.arrowRight,
                                  size: 14,
                                ),
                                label: const Text('Detail'),
                                iconAlignment: IconAlignment.end,
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.84),
                                  foregroundColor: AppDesignTokens.emeraldDark,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.cardPadding,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius:
                                        AppDesignTokens.borderRadiusPill,
                                  ),
                                  textStyle: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      label:
          'Titipan ${errand.item}, kategori ${errand.category}, status ${errand.status.label}, pemohon ${errand.requester}, biaya tip ${errand.formattedTip}, jarak ${errand.distanceKm} kilometer.',
      child: cardWidget,
    );
  }
}
