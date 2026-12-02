import 'package:flutter/material.dart';
import '../models/errand_model.dart';
import 'bento_icons.dart';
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
    final cardWidget = BentoPressScale(
      pressedScale: 0.985,
      hoverScale: 1.0,
      onTap: onTap,
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            splashColor: const Color(0xFF059669).withValues(alpha: 0.06),
            highlightColor: const Color(0xFFF4F4F5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Hairline geometric category pill & requester on left, status badge on right
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: const Color(0xFFE4E4E7)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BentoGlyphIcon.forCategory(
                              errand.category,
                              size: 13,
                              color: const Color(0xFF18181B),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              errand.category,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF18181B),
                                letterSpacing: -0.1,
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
                            fontSize: 12,
                            color: Color(0xFF71717A),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: errand.status.backgroundColor,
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

                  // Item title
                  Text(
                    errand.item,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF09090B),
                      letterSpacing: -0.2,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Hairline Route Bento Tile
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE4E4E7)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF52525B),
                                  width: 1.8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                errand.pickup,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  color: Color(0xFF3F3F46),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 3),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              height: 8,
                              child: VerticalDivider(
                                color: Color(0xFFD4D4D8),
                                thickness: 1,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF059669),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                errand.dropoff,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  color: Color(0xFF09090B),
                                  fontWeight: FontWeight.w600,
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

                  // Footer: tip, distance, and solid crisp action button
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            errand.formattedTip,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF059669),
                              letterSpacing: -0.2,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.north_east_rounded,
                                size: 11,
                                color: Color(0xFF71717A),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${errand.distanceKm.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11,
                                  color: Color(0xFF71717A),
                                  fontWeight: FontWeight.w500,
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
                            height: 34,
                            child: ElevatedButton.icon(
                              onPressed: onAccept,
                              icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                              label: const Text('Ambil Titipan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF18181B),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        )
                      else if (onTap != null)
                        Semantics(
                          button: true,
                          label: 'Lihat detail titipan ${errand.item}',
                          child: SizedBox(
                            height: 34,
                            child: OutlinedButton.icon(
                              onPressed: onTap,
                              icon: const Icon(Icons.arrow_forward_rounded, size: 13),
                              label: const Text('Detail'),
                              iconAlignment: IconAlignment.end,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF18181B),
                                side: const BorderSide(color: Color(0xFFE4E4E7)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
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
