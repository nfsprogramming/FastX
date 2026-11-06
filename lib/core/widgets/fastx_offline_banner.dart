import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme.dart';

class FastXOfflineBanner extends StatelessWidget {
  final bool isOffline;
  final String message;

  const FastXOfflineBanner({
    super.key,
    required this.isOffline,
    this.message = "Showing the latest available data.",
  });

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: FastXTheme.surface, // Or a slightly different shade
      child: Row(
        children: [
          const Icon(
            LucideIcons.wifiOff,
            size: 16,
            color: FastXTheme.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "You're offline",
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: FastXTheme.textMain,
                  ),
                ),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: FastXTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
