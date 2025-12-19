import 'dart:async';

import 'package:flutter/material.dart';

/// A smart button wrapper that handles loading, disabled, and active states
/// Supports both sync and async callbacks
class SmartButton extends StatefulWidget {
  const SmartButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.enabled = true,
    this.loading = false,
    this.loadingChild,
    this.loadingText,
    this.style,
    this.variant = SmartButtonVariant.filled,
  });

  /// Callback function - can be sync or async
  /// For async operations, use the loading prop to control loading state externally
  /// The button will prevent multiple clicks during processing
  final FutureOr<void> Function()? onPressed;

  /// Button content
  final Widget child;

  /// Whether the button is enabled
  final bool enabled;

  /// Whether the button is in loading state
  final bool loading;

  /// Custom loading widget (defaults to CircularProgressIndicator)
  final Widget? loadingChild;

  /// Loading text to display (defaults to "Loading...")
  final String? loadingText;

  /// Button style variant
  final SmartButtonVariant variant;

  /// Custom button style
  final ButtonStyle? style;

  @override
  State<SmartButton> createState() => _SmartButtonState();
}

class _SmartButtonState extends State<SmartButton> {
  bool _isProcessing = false;

  Future<void> _handlePress() async {
    if (widget.onPressed == null || !widget.enabled || widget.loading || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Call the callback and await if it's async
      await widget.onPressed!();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  bool get _isDisabled => !widget.enabled || widget.loading || _isProcessing;

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.loading || _isProcessing;
    final theme = Theme.of(context);

    // Build loading widget with text
    Widget buildLoadingWidget() {
      if (widget.loadingChild != null) {
        return widget.loadingChild!;
      }

      final loadingText = widget.loadingText ?? 'Loading...';
      final isIconVariant = widget.variant == SmartButtonVariant.icon;

      if (isIconVariant) {
        final brightness = theme.brightness;
        final iconColor = brightness == Brightness.light
            ? theme.colorScheme.onSurface
            : theme.colorScheme.primary;
        return SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 3.0, // Thicker stroke for better visibility
            valueColor: AlwaysStoppedAnimation<Color>(iconColor),
            backgroundColor: iconColor.withValues(alpha: 0.2), // Subtle background for contrast
          ),
        );
      }

      // Determine colors based on variant for maximum contrast
      Color getLoadingColor() {
            final brightness = theme.brightness;
        switch (widget.variant) {
          case SmartButtonVariant.filled:
            // For filled buttons, use onPrimary (white/light) for maximum contrast
            return brightness == Brightness.light
                ? theme.colorScheme.onPrimary:theme.colorScheme.onPrimaryContainer;
          case SmartButtonVariant.tonal:
            // For tonal buttons, use onPrimaryContainer
            return  brightness == Brightness.light
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onPrimary;
          case SmartButtonVariant.outlined:
          case SmartButtonVariant.text:
          case SmartButtonVariant.icon:
            // For outlined/text buttons, use onSurface for better contrast on light backgrounds
            // or primary if it's dark enough
            return brightness == Brightness.light
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface;
        }
      }

      final loadingColor = getLoadingColor();

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 3.0, // Thicker stroke for better visibility
              valueColor: AlwaysStoppedAnimation<Color>(loadingColor),
              backgroundColor: loadingColor.withValues(alpha: 0.2), // Subtle background for contrast
            ),
          ),
          const SizedBox(width: 10),
          Text(
            loadingText,
            style: theme.textTheme.labelLarge?.copyWith(
              color: loadingColor,
              fontWeight: FontWeight.w600, // Bolder for better readability
              fontSize: 14,
            ),
          ),
        ],
      );
    }

    final loadingWidget = buildLoadingWidget();

    switch (widget.variant) {
      case SmartButtonVariant.filled:
        return FilledButton(
          onPressed: _isDisabled ? null : _handlePress,
          style: widget.style,
          child: isLoading ? loadingWidget : widget.child,
        );
      case SmartButtonVariant.outlined:
        return OutlinedButton(
          onPressed: _isDisabled ? null : _handlePress,
          style: widget.style,
          child: isLoading ? loadingWidget : widget.child,
        );
      case SmartButtonVariant.text:
        return TextButton(
          onPressed: _isDisabled ? null : _handlePress,
          style: widget.style,
          child: isLoading ? loadingWidget : widget.child,
        );
      case SmartButtonVariant.tonal:
        return FilledButton.tonal(
          onPressed: _isDisabled ? null : _handlePress,
          style: widget.style,
          child: isLoading ? loadingWidget : widget.child,
        );
      case SmartButtonVariant.icon:
        return IconButton(
          onPressed: _isDisabled ? null : _handlePress,
          icon: isLoading ? loadingWidget : widget.child,
        );
    }
  }
}

enum SmartButtonVariant {
  filled,
  outlined,
  text,
  tonal,
  icon,
}

/// Smart button with icon and label
class SmartButtonIcon extends StatelessWidget {
  const SmartButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.loading = false,
    this.loadingChild,
    this.loadingText,
    this.style,
    this.variant = SmartButtonVariant.filled,
  });

  final FutureOr<void> Function()? onPressed;
  final Widget icon;
  final Widget label;
  final bool enabled;
  final bool loading;
  final Widget? loadingChild;
  final String? loadingText;
  final SmartButtonVariant variant;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return SmartButton(
      onPressed: onPressed,
      enabled: enabled,
      loading: loading,
      loadingChild: loadingChild,
      loadingText: loadingText,
      variant: variant,
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 8),
          label,
        ],
      ),
    );
  }
}

