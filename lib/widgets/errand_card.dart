import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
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
    const matteBlack = Color(0xFF09090B);
    const inkSecondary = Color(0xFF374151);

    final cardWidget = BentoPressScale(
      pressedScale: 0.985,
      hoverScale: 1.0,
      onTap: onTap,
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: categorySpec.gradientColors,
            stops: const [0.0, 0.55, 1.0],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: categorySpec.borderColor.withValues(alpha: 0.85),
            width: 1.1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: categorySpec.foregroundColor.withValues(alpha: 0.08),
            highlightColor: Colors.white.withValues(alpha: 0.25),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Clean frosted neutral category label + requester + status pill
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.95),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              categorySpec.icon,
                              size: 13,
                              color: matteBlack,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              errand.category,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: matteBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Oleh ${errand.requester}',
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 12,
                            color: inkSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: errand.status.color.withValues(alpha: 0.28),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.5,
                              height: 5.5,
                              decoration: BoxDecoration(
                                color: errand.status.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              errand.status.label,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: errand.status.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),

                  // Title
                  Text(
                    errand.item,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: matteBlack,
                      letterSpacing: -0.25,
                      height: 1.28,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 11),

                  // Clean route indicator
                  Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7.5,
                              height: 7.5,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: categorySpec.foregroundColor,
                                  width: 1.8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                errand.pickup,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12.5,
                                  color: inkSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.2),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              height: 10,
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
                              width: 7.5,
                              height: 7.5,
                              decoration: BoxDecoration(
                                color: categorySpec.foregroundColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                errand.dropoff,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12.5,
                                  color: matteBlack,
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
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: categorySpec.foregroundColor.withValues(alpha: 0.14),
                  ),
                  const SizedBox(height: 11),

                  // Footer: tip, distance, and crisp matte-charcoal / frosted action pill
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            errand.formattedTip,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: matteBlack,
                              letterSpacing: -0.25,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                PhosphorIconsBold.navigationArrow,
                                size: 11.5,
                                color: inkSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${errand.distanceKm.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  color: inkSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: [FontFeature.tabularFigures()],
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
                                backgroundColor: matteBlack,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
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
                                size: 13.5,
                              ),
                              label: const Text('Detail'),
                              iconAlignment: IconAlignment.end,
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.88),
                                foregroundColor: matteBlack,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.95),
                                  ),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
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
    );

    return Semantics(
      button: true,
      label:
          'Titipan ${errand.item}, kategori ${errand.category}, status ${errand.status.label}, pemohon ${errand.requester}, biaya tip ${errand.formattedTip}, jarak ${errand.distanceKm} kilometer.',
      child: cardWidget,
    );
  }
}
