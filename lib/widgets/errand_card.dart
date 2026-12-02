import 'package:flutter/material.dart';
import '../models/errand_model.dart';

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

  (Color, Color, IconData) _categoryStyle(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('kantin') || lower.contains('makan')) {
      return (
        const Color(0xFFEA580C),
        const Color(0xFFFFF7ED),
        Icons.fastfood_rounded,
      );
    }
    if (lower.contains('atk') || lower.contains('dokumen') || lower.contains('print')) {
      return (
        const Color(0xFF2563EB),
        const Color(0xFFEFF6FF),
        Icons.print_rounded,
      );
    }
    if (lower.contains('kafe') || lower.contains('minuman') || lower.contains('kopi')) {
      return (
        const Color(0xFF7C3AED),
        const Color(0xFFF5F3FF),
        Icons.local_cafe_rounded,
      );
    }
    if (lower.contains('obat') || lower.contains('apotek')) {
      return (
        const Color(0xFFDC2626),
        const Color(0xFFFEF2F2),
        Icons.medical_services_rounded,
      );
    }
    return (
      const Color(0xFF059669),
      const Color(0xFFECFDF5),
      Icons.shopping_bag_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (catColor, catBg, catIcon) = _categoryStyle(errand.category);

    final cardWidget = Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: category & requester on left, status badge on right
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: catBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(catIcon, size: 12, color: catColor),
                          const SizedBox(width: 4),
                          Text(
                            errand.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: catColor,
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
                          color: Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: errand.status.backgroundColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: errand.status.color.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        errand.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: errand.status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Item title
                Text(
                  errand.item,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                // Route card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 15,
                            color: Color(0xFF0284C7),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errand.pickup,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11.5,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            height: 8,
                            child: VerticalDivider(
                              color: Color(0xFFCBD5E1),
                              thickness: 1.2,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: Color(0xFF059669),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errand.dropoff,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11.5,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Footer: tip, distance, and contextual action button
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
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.near_me_outlined,
                              size: 11,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${errand.distanceKm.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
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
                          height: 32,
                          child: ElevatedButton.icon(
                            onPressed: onAccept,
                            icon: const Icon(Icons.handshake_outlined, size: 14),
                            label: const Text('Ambil Titipan'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              elevation: 0,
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
                          height: 32,
                          child: TextButton.icon(
                            onPressed: onTap,
                            icon: const Icon(Icons.arrow_forward_rounded, size: 13),
                            label: const Text('Detail'),
                            iconAlignment: IconAlignment.end,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF059669),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 11.5,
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
    );

    return Semantics(
      button: true,
      label:
          'Titipan ${errand.item}, kategori ${errand.category}, status ${errand.status.label}, pemohon ${errand.requester}, biaya tip ${errand.formattedTip}, jarak ${errand.distanceKm} kilometer.',
      child: cardWidget,
    );
  }
}
