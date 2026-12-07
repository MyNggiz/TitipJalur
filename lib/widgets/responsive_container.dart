import 'package:flutter/material.dart';
import '../theme/app_design_tokens.dart';

/// Membatasi lebar konten maksimal pada layar lebar (tablet/desktop/web)
/// agar tampilan tetap rapi, berada di tengah, dan tidak tertekan atau melar.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  static const double standardMaxWidth = 650.0;
  static const double formMaxWidth = 760.0;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = standardMaxWidth,
    this.padding,
  });

  /// Helper factory untuk membungkus konten scrollable di dalam SingleChildScrollView
  /// yang secara otomatis dibatasi oleh ResponsiveContainer.
  static Widget scrollable({
    Key? key,
    required Widget child,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
    double maxWidth = standardMaxWidth,
    ScrollController? controller,
    bool primary = false,
    ScrollViewKeyboardDismissBehavior keyboardDismissBehavior =
        ScrollViewKeyboardDismissBehavior.manual,
  }) {
    return SingleChildScrollView(
      key: key,
      physics: physics,
      controller: controller,
      primary: primary,
      keyboardDismissBehavior: keyboardDismissBehavior,
      child: ResponsiveContainer(
        maxWidth: maxWidth,
        padding: padding ?? AppDesignTokens.pageInsets,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = child;

    if (padding != null) {
      content = Padding(
        padding: padding!,
        child: content,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
        ),
        child: content,
      ),
    );
  }
}
