import 'package:flutter/material.dart';

/// A large, glove-friendly primary button. Shows a progress indicator while [busy].
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.color,
    this.outlined = false,
    this.height = 64,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final Color? color;
  final bool outlined;
  final double height;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy)
          const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
        else if (icon != null)
          Icon(icon, size: 26),
        if (busy || icon != null) const SizedBox(width: 12),
        Flexible(child: Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis)),
      ],
    );
    final enabled = onPressed != null && !busy;
    final textStyle = const TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: outlined
          ? OutlinedButton(
              onPressed: enabled ? onPressed : null,
              style: OutlinedButton.styleFrom(minimumSize: Size.fromHeight(height), textStyle: textStyle, foregroundColor: color),
              child: child,
            )
          : FilledButton(
              onPressed: enabled ? onPressed : null,
              style: FilledButton.styleFrom(minimumSize: Size.fromHeight(height), textStyle: textStyle, backgroundColor: color),
              child: child,
            ),
    );
  }
}
