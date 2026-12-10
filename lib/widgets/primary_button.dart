import 'package:flutter/material.dart';
import '../theme/app_design_tokens.dart';

class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? color;
  final bool isOutlined;
  final double? width;
  final double height;
  final double borderRadius;
  final TextStyle? textStyle;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.color,
    this.isOutlined = false,
    this.width,
    this.height = 48.0,
    this.borderRadius = AppDesignTokens.radiusPill,
    this.textStyle,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = widget.color ?? theme.colorScheme.primary;
    final effectiveOnPressed = widget.isLoading ? null : widget.onPressed;
    final enabled = effectiveOnPressed != null;

    final content = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.isOutlined ? effectiveColor : Colors.white,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 19),
                const SizedBox(width: AppDesignTokens.spaceSm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: widget.textStyle ??
                      const TextStyle(
                        fontFamily: AppDesignTokens.fontFamily,
                        fontSize: AppDesignTokens.fontSizeBody,
                        fontWeight: FontWeight.w600,
                        height: AppDesignTokens.lineHeightBody,
                        letterSpacing: -0.1,
                      ),
                ),
              ),
            ],
          );

    final buttonStyle = widget.isOutlined
        ? OutlinedButton.styleFrom(
            backgroundColor: AppDesignTokens.surfaceWhite,
            foregroundColor: effectiveColor,
            elevation: 0,
            shadowColor: Colors.transparent,
            side: BorderSide(
              color: enabled
                  ? AppDesignTokens.hairlineBorder
                  : AppDesignTokens.hairlineSubtle,
              width: 1.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            padding: AppDesignTokens.cardCompactInsets,
          )
        : ElevatedButton.styleFrom(
            backgroundColor: effectiveColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            padding: AppDesignTokens.cardCompactInsets,
          );

    final Widget buttonWidget = widget.isOutlined
        ? OutlinedButton(
            onPressed: effectiveOnPressed,
            style: buttonStyle,
            child: content,
          )
        : ElevatedButton(
            onPressed: effectiveOnPressed,
            style: buttonStyle,
            child: content,
          );

    final effectiveHeight = widget.height >= 48.0 ? widget.height : 48.0;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.isLoading ? '${widget.label}, sedang memproses' : widget.label,
      child: Listener(
        onPointerDown: enabled ? (_) => setState(() => _isPressed = true) : null,
        onPointerUp: enabled ? (_) => setState(() => _isPressed = false) : null,
        onPointerCancel: enabled ? (_) => setState(() => _isPressed = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: Duration(milliseconds: _isPressed ? 85 : 210),
          curve: _isPressed
              ? Curves.easeOut
              : AppDesignTokens.curveElasticBounce,
          child: SizedBox(
            width: widget.width,
            height: effectiveHeight,
            child: buttonWidget,
          ),
        ),
      ),
    );
  }
}
