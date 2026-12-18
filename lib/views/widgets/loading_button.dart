import 'package:flutter/material.dart';

class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    if (outlined) {
      return OutlinedButton.icon(
        onPressed: loading ? null : onPressed,
        icon: Icon(icon ?? Icons.login),
        label: child,
      );
    }
    if (icon == null) {
      return FilledButton(
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }
    return FilledButton.icon(
      onPressed: loading ? null : onPressed,
      icon: Icon(icon),
      label: child,
    );
  }
}
