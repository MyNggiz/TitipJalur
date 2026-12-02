import 'package:flutter/material.dart';
import 'bento_motion.dart';

class FadeSlideEntry extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset slideOffset;
  final Curve curve;
  final double initialScale;

  const FadeSlideEntry({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.slideOffset = const Offset(0, 0.05),
    this.curve = BentoCurves.expoOut,
    this.initialScale = 0.985,
  });

  factory FadeSlideEntry.staggered({
    Key? key,
    required int index,
    required Widget child,
    int baseDelayMs = 45,
    Duration duration = const Duration(milliseconds: 420),
    Offset slideOffset = const Offset(0, 0.05),
    Curve curve = BentoCurves.expoOut,
  }) {
    final cappedIndex = index.clamp(0, 6);
    return FadeSlideEntry(
      key: key,
      delay: Duration(milliseconds: baseDelayMs * cappedIndex),
      duration: duration,
      slideOffset: slideOffset,
      curve: curve,
      child: child,
    );
  }

  @override
  State<FadeSlideEntry> createState() => _FadeSlideEntryState();
}

class _FadeSlideEntryState extends State<FadeSlideEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    final totalMs = widget.duration.inMilliseconds + widget.delay.inMilliseconds;
    final startFraction = totalMs > 0
        ? (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.85)
        : 0.0;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs > 0 ? totalMs : 1),
    );

    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(startFraction, 1.0, curve: widget.curve),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curvedAnimation);
    _slideAnimation = Tween<Offset>(
      begin: widget.slideOffset,
      end: Offset.zero,
    ).animate(curvedAnimation);
    _scaleAnimation = Tween<double>(
      begin: widget.initialScale,
      end: 1.0,
    ).animate(curvedAnimation);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: widget.child,
        ),
      ),
    );
  }
}
