import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../theme/app_design_tokens.dart';
import 'motion_graphics.dart';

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

    final cardWidget = ElasticTapScale(
      pressedScale: 0.985,
      onTap: onTap,
      child: Container(
        margin: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.pageMargin,
              vertical: AppDesignTokens.spaceSm,
            ),
        decoration: BoxDecoration(
          color: AppDesignTokens.surfaceWhite,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: AppDesignTokens.flatHairline(),
        ),
        child: ClipRRect(
          borderRadius: AppDesignTokens.borderRadiusMd,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppDesignTokens.borderRadiusMd,
              splashColor:
                  categorySpec.foregroundColor.withValues(alpha: 0.06),
              highlightColor: AppDesignTokens.surfaceSubtle,
              child: Padding(
                padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row: tinted category pill + status badge + monospace tip
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: AppDesignTokens.spaceXs,
                            runSpacing: AppDesignTokens.spaceXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.spaceSm,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                decoration: BoxDecoration(
                                  color: categorySpec.backgroundColor,
                                  borderRadius:
                                      AppDesignTokens.borderRadiusPill,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      categorySpec.icon,
                                      size: 13,
                                      color: categorySpec.foregroundColor,
                                    ),
                                    const SizedBox(
                                      width: AppDesignTokens.spaceXs,
                                    ),
                                    Flexible(
                                      child: Text(
                                        errand.category,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppDesignTokens.xs(
                                          fontWeight: FontWeight.w700,
                                          color: categorySpec.foregroundColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.spaceSm,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                decoration: BoxDecoration(
                                  color: errand.status == OrderStatus.open
                                      ? AppDesignTokens.successBg
                                      : (errand.status == OrderStatus.accepted
                                          ? AppDesignTokens.warningBg
                                          : AppDesignTokens.surfaceSubtle),
                                  borderRadius:
                                      AppDesignTokens.borderRadiusPill,
                                ),
                                child: Text(
                                  errand.status.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppDesignTokens.xs(
                                    fontWeight: FontWeight.w700,
                                    color: errand.status == OrderStatus.open
                                        ? AppDesignTokens.successText
                                        : (errand.status ==
                                                OrderStatus.accepted
                                            ? AppDesignTokens.warningText
                                            : AppDesignTokens.inkMuted),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Text(
                          errand.formattedTip,
                          style: AppDesignTokens.mono(
                            fontSize: AppDesignTokens.fontSizeBody,
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.spaceSm),

                    // Item title
                    Text(
                      errand.item,
                      style: AppDesignTokens.title(
                        fontWeight: FontWeight.w700,
                        color: AppDesignTokens.inkPrimary,
                        height: AppDesignTokens.lineHeightTitle,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceXs),

                    // Requester subtitle
                    Text(
                      'Pemohon: ${errand.requester}',
                      style: AppDesignTokens.sm(
                        color: AppDesignTokens.inkMuted,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Route strip (surfaceSubtle + pickup -> dropoff + distance)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDesignTokens.spaceSm,
                        vertical: AppDesignTokens.spaceSm,
                      ),
                      decoration: const BoxDecoration(
                        color: AppDesignTokens.surfaceSubtle,
                        borderRadius: AppDesignTokens.borderRadiusSm,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            PhosphorIconsFill.mapPin,
                            size: 14,
                            color: AppDesignTokens.primaryEmerald,
                          ),
                          const SizedBox(width: AppDesignTokens.spaceXs),
                          Expanded(
                            child: Text(
                              '${errand.pickup} \u2192 ${errand.dropoff}',
                              style: AppDesignTokens.sm(
                                color: AppDesignTokens.inkPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                          Text(
                            '${errand.distanceKm.toStringAsFixed(1)} km',
                            style: AppDesignTokens.mono(
                              fontSize: AppDesignTokens.fontSizeSm,
                              color: AppDesignTokens.secondaryTeal,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if ((showAction && errand.status == OrderStatus.open) ||
                        onTap != null) ...[
                      const SizedBox(height: AppDesignTokens.spaceSm),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppDesignTokens.spaceSm,
                          runSpacing: AppDesignTokens.spaceXs,
                          children: [
                            if (onTap != null)
                              Semantics(
                                button: true,
                                label: 'Lihat detail titipan ${errand.item}',
                                child: OutlinedButton(
                                  onPressed: onTap,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        errand.status == OrderStatus.open
                                            ? AppDesignTokens.surfaceWhite
                                            : AppDesignTokens.secondarySoft,
                                    foregroundColor:
                                        errand.status == OrderStatus.open
                                            ? AppDesignTokens.inkPrimary
                                            : AppDesignTokens.onSecondarySoft,
                                    side: BorderSide(
                                      color: errand.status == OrderStatus.open
                                          ? AppDesignTokens.hairlineBorder
                                          : Colors.transparent,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDesignTokens.spaceMd,
                                      vertical: AppDesignTokens.spaceXs,
                                    ),
                                    minimumSize: const Size(0, 36),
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
                                  child: const Text('Detail'),
                                ),
                              ),
                            if (showAction && errand.status == OrderStatus.open)
                              Semantics(
                                button: true,
                                label: 'Ambil titipan ${errand.item}',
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
                                    minimumSize: const Size(0, 36),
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
                                  child: const Text('Ambil Titipan'),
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
