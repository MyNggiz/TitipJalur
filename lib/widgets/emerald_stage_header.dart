import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'bento_motion.dart';

/// Shared monochrome emerald tonal depth backdrop matching the clean
/// curved header stage across Home and Dompet/Akun screens.
class EmeraldStageHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const EmeraldStageHeader({
    super.key,
    required this.child,
    this.padding,
  });

  static const LinearGradient emeraldDepthGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF022C22),
      Color(0xFF064E3B),
      Color(0xFF059669),
      Color(0xFF10B981),
    ],
    stops: [0.0, 0.34, 0.76, 1.0],
  );

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: emeraldDepthGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),
      child: Padding(
        padding: padding ??
            EdgeInsets.fromLTRB(18, topInset + 14, 18, 22),
        child: child,
      ),
    );
  }
}

/// Translucent glass-tint pill button placed inside [EmeraldStageHeader].
class FrostedPillButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onPressed;

  const FrostedPillButton({
    super.key,
    this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BentoPressScale(
      pressedScale: 0.96,
      onTap: onPressed,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular translucent icon button for [EmeraldStageHeader].
class FrostedCircleIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  const FrostedCircleIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: size, height: size),
        icon: Icon(icon, size: 19, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }
}

class SparklineDataPoint {
  final String label;
  final double value;
  final String headline;
  final String badgeText;

  const SparklineDataPoint({
    required this.label,
    required this.value,
    required this.headline,
    required this.badgeText,
  });
}

/// Interactive area sparkline chart with matte charcoal floating callout pill.
class ActivitySparklineChart extends StatefulWidget {
  final List<SparklineDataPoint> points;
  final int initialSelectedIndex;

  const ActivitySparklineChart({
    super.key,
    required this.points,
    this.initialSelectedIndex = 2,
  });

  @override
  State<ActivitySparklineChart> createState() => _ActivitySparklineChartState();
}

class _ActivitySparklineChartState extends State<ActivitySparklineChart> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelectedIndex.clamp(
      0,
      math.max(0, widget.points.length - 1),
    );
  }

  @override
  void didUpdateWidget(covariant ActivitySparklineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.points.length) {
      _selectedIndex = math.max(0, widget.points.length - 1);
    }
  }

  void _selectNearestX(double localDx, double chartWidth) {
    if (widget.points.length <= 1 || chartWidth <= 0) return;
    final step = chartWidth / (widget.points.length - 1);
    final idx = (localDx / step).round().clamp(0, widget.points.length - 1);
    if (idx != _selectedIndex) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return const SizedBox.shrink();

    const chartHeight = 112.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final minVal =
                widget.points.map((e) => e.value).reduce(math.min);
            final maxVal =
                widget.points.map((e) => e.value).reduce(math.max);
            final span = math.max(1.0, maxVal - minVal);

            const topPad = 48.0;
            const bottomPad = 10.0;
            final usableHeight = chartHeight - topPad - bottomPad;

            final offsets = <Offset>[];
            for (var i = 0; i < widget.points.length; i++) {
              final x = widget.points.length == 1
                  ? width / 2
                  : (width * i) / (widget.points.length - 1);
              final norm = (widget.points[i].value - minVal) / span;
              final y = topPad + usableHeight * (1.0 - norm);
              offsets.add(Offset(x, y));
            }

            final activeOffset = offsets[_selectedIndex];
            final activePoint = widget.points[_selectedIndex];

            const pillWidth = 154.0;
            final rawLeft = activeOffset.dx - (pillWidth / 2);
            final clampedLeft = rawLeft
                .clamp(0.0, math.max(0.0, width - pillWidth))
                .toDouble();
            final calloutTop = math.max(0.0, activeOffset.dy - 46);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _selectNearestX(d.localPosition.dx, width),
              onHorizontalDragUpdate: (d) =>
                  _selectNearestX(d.localPosition.dx, width),
              child: SizedBox(
                height: chartHeight,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _AreaSparklinePainter(
                          offsets: offsets,
                          activeIndex: _selectedIndex,
                        ),
                      ),
                    ),
                    // Matte black floating tooltip pill
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      curve: BentoCurves.expoOut,
                      left: clampedLeft,
                      top: calloutTop,
                      width: pillWidth,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF09090B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    activePoint.headline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    activePoint.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 9.5,
                                      color:
                                          Colors.white.withValues(alpha: 0.68),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    PhosphorIconsBold.arrowUpRight,
                                    size: 10,
                                    color: Color(0xFF09090B),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    activePoint.badgeText,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF09090B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(widget.points.length, (idx) {
            final isSelected = idx == _selectedIndex;
            return GestureDetector(
              onTap: () => setState(() => _selectedIndex = idx),
              child: Text(
                widget.points[idx].label,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.white.withValues(alpha: isSelected ? 1.0 : 0.65),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _AreaSparklinePainter extends CustomPainter {
  final List<Offset> offsets;
  final int activeIndex;

  const _AreaSparklinePainter({
    required this.offsets,
    required this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (offsets.isEmpty) return;

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 1; i < offsets.length; i++) {
      final prev = offsets[i - 1];
      final curr = offsets[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    final dotPos = offsets[activeIndex];
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.0;
    canvas.drawLine(dotPos, Offset(dotPos.dx, size.height), guidePaint);

    canvas.drawCircle(
      dotPos,
      4.5,
      Paint()..color = const Color(0xFF09090B),
    );
    canvas.drawCircle(
      dotPos,
      4.5,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _AreaSparklinePainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.offsets.length != offsets.length;
  }
}
