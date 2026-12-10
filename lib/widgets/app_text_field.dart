import 'package:flutter/material.dart';
import '../theme/app_design_tokens.dart';

class AppTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final dynamic prefixIcon;
  final dynamic suffixIcon;
  final ValueChanged<String>? onChanged;
  final int? maxLines;
  final String? initialValue;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool autofocus;
  final double borderRadius;
  final Color? fillColor;
  final String? errorText;

  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.maxLines = 1,
    this.initialValue,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.borderRadius = AppDesignTokens.radiusDefault,
    this.fillColor,
    this.errorText,
  });

  Widget? _resolveIcon(dynamic icon, BuildContext context) {
    if (icon == null) return null;
    if (icon is IconData) {
      return Icon(icon, size: 20, color: AppDesignTokens.inkMuted);
    }
    if (icon is Widget) {
      return icon;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final fieldWidget = TextFormField(
      controller: controller,
      initialValue: initialValue,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      maxLines: obscureText ? 1 : maxLines,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      focusNode: focusNode,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      autofocus: autofocus,
      scrollPadding: const EdgeInsets.all(AppDesignTokens.space3xl),
      style: AppDesignTokens.body(
        color: AppDesignTokens.inkPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppDesignTokens.body(
          color: AppDesignTokens.inkMuted,
          fontWeight: FontWeight.w400,
        ),
        hintText: hint,
        hintStyle: AppDesignTokens.body(
          color: AppDesignTokens.inkSubtle,
          fontWeight: FontWeight.w400,
        ),
        errorText: errorText,
        prefixIcon: _resolveIcon(prefixIcon, context),
        suffixIcon: _resolveIcon(suffixIcon, context),
        filled: true,
        fillColor: fillColor ?? AppDesignTokens.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.cardPadding,
          vertical: AppDesignTokens.spaceMd,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppDesignTokens.hairlineBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppDesignTokens.hairlineBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide(
            color: theme.colorScheme.error,
            width: 1.2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide(
            color: theme.colorScheme.error,
            width: 1.8,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );

    return Semantics(
      textField: true,
      label: label,
      hint: hint,
      child: fieldWidget,
    );
  }
}
