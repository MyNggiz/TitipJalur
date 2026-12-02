import 'package:flutter/material.dart';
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

  IconData _categoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('kantin') || lower.contains('makan')) {
      return Icons.restaurant_rounded;
    }
    if (lower.contains('atk') ||
        lower.contains('dokumen') ||
        lower.contains('print')) {
      return Icons.description_rounded;
    }
    if (lower.contains('kafe') ||
        lower.contains('minuman') ||
        lower.contains('kopi')) {
      return Icons.local_cafe_rounded;
    }
    if (lower.contains('obat') || lower.contains('apotek')) {
      return Icons.medical_services_rounded;
    }
    return Icons.shopping_bag_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final cardWidget = BentoPressScale(
      pressedScale: 0.985,
      hoverScale: 1.0,
      onTap: onTap,
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECEEF2), width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            splashColor: const Color(0xFF059669).withValues(alpha: 0.06),
            highlightColor: const Color(0xFFF6F7F9),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Clean tonal category + requester, soft status pill
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _categoryIcon(errand.category),
                              size: 13,
                              color: const Color(0xFF4B5563),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              errand.category,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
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
                            color: Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: errand.status.backgroundColor,
                          borderRadius: BorderRadius.circular(20),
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
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    errand.item,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      letterSpacing: -0.2,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Direct uncluttered route indicator (no nested box)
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
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF9CA3AF),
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
                                  color: Color(0xFF4B5563),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 3.2),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              height: 10,
                              child: VerticalDivider(
                                color: Color(0xFFE5E7EB),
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
                              decoration: const BoxDecoration(
                                color: Color(0xFF059669),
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
                                  color: Color(0xFF111827),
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
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),

                  // Footer: tip, distance, and consistent emerald action pill
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            errand.formattedTip,
                            style: const TextStyle(
                              fontSize: 16,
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
                                Icons.near_me_outlined,
                                size: 12,
                                color: Color(0xFF9CA3AF),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${errand.distanceKm.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  color: Color(0xFF6B7280),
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
                            height: 36,
                            child: ElevatedButton(
                              onPressed: onAccept,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
                              icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                              label: const Text('Detail'),
                              iconAlignment: IconAlignment.end,
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFECFDF5),
                                foregroundColor: const Color(0xFF059669),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
