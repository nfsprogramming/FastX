import 'package:flutter/material.dart';

import '../../theme.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

class FastXSnackbar {
  static void show({
    required BuildContext context,
    required String message,
    IconData? icon,
    Color? color,
    bool isError = false,
  }) {
    // Prevent duplicate exact identical snackbars by clearing current
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final backgroundColor = isError
        ? FastXTheme.error
        : (color ?? FastXTheme.surface);
    final textColor = isError ? Colors.white : FastXTheme.textMain;
    final displayIcon =
        icon ?? (isError ? LucideIcons.alertCircle : LucideIcons.checkCircle);
    final iconColor = isError
        ? Colors.white
        : (color != null ? Colors.white : FastXTheme.accentBlue);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        content: Row(
          children: [
            Icon(displayIcon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: textColor, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
