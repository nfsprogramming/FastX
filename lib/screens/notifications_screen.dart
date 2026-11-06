import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../data.dart';
import '../providers.dart';
import '../core/motion/fastx_motion.dart';
import '../core/widgets/fastx_empty_state.dart';
import 'shipment_details_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryAnim;

  @override
  void initState() {
    super.initState();
    _entryAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _entryAnim.dispose();
    super.dispose();
  }

  void _markAllAsRead() {
    ref.read(notificationsProvider.notifier).markAllAsRead();
  }

  void _onNotificationTapped(AppNotification notif) {
    if (!notif.isRead) {
      ref.read(notificationsProvider.notifier).markAsRead(notif.id);
    }
    if (notif.shipmentId != null) {
      final shipmentsAsync = ref.read(shipmentsStreamProvider);
      shipmentsAsync.whenData((shipments) {
        final target = shipments.firstWhere(
          (s) => s.id == notif.shipmentId,
          orElse: () => shipments.first, // fallback
        );
        Navigator.of(context).push(
          PageRouteBuilder(
            transitionDuration: FastXMotion.standard,
            reverseTransitionDuration: FastXMotion.standard,
            pageBuilder: (context, anim, secondaryAnim) =>
                ShipmentDetailsScreen(shipment: target),
            transitionsBuilder: (context, anim, secondaryAnim, child) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.05),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: anim,
                          curve: FastXMotion.smoothTransition,
                        ),
                      ),
                  child: child,
                ),
              );
            },
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            FastXFadeSlide(
              animation: FastXStagger.create(
                controller: _entryAnim,
                start: 0.0,
                end: 0.4,
              ),
              yOffset: 12,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Notifications",
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unreadCount > 0
                              ? "$unreadCount unread activity"
                              : "Your latest delivery activity",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: unreadCount > 0
                                    ? FastXTheme.accentBlue
                                    : FastXTheme.textMuted,
                                fontWeight: unreadCount > 0
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                        ),
                      ],
                    ),
                    if (unreadCount > 0)
                      FastXPressAnimation(
                        onTap: _markAllAsRead,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: FastXTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: FastXTheme.borderLight),
                          ),
                          child: Text(
                            "Mark all read",
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Stream
            Expanded(
              child: notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        top: 16,
                        bottom: 120,
                      ), // bottom padding for nav bar
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notif = notifications[index];
                        final isLast = index == notifications.length - 1;
                        // stagger entrance
                        final animStart = 0.2 + (index * 0.1).clamp(0.0, 0.4);
                        final animEnd = animStart + 0.4;

                        return FastXFadeSlide(
                          animation: FastXStagger.create(
                            controller: _entryAnim,
                            start: animStart,
                            end: animEnd,
                          ),
                          yOffset: 16,
                          child: _ActivityTimelineNode(
                            notif: notif,
                            isLast: isLast,
                            onTap: () => _onNotificationTapped(notif),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return FastXFadeSlide(
      animation: FastXStagger.create(
        controller: _entryAnim,
        start: 0.3,
        end: 0.7,
      ),
      yOffset: 24,
      child: const FastXEmptyState(
        title: "You're all caught up.",
        message: "New delivery activity will appear here.",
        icon: LucideIcons.checkCircle2,
      ),
    );
  }
}

class _ActivityTimelineNode extends StatelessWidget {
  final AppNotification notif;
  final bool isLast;
  final VoidCallback onTap;

  const _ActivityTimelineNode({
    required this.notif,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !notif.isRead;

    // Determine icon based on category
    IconData categoryIcon;
    switch (notif.category) {
      case 'shipment':
        categoryIcon = LucideIcons.package;
        break;
      case 'delivery':
        categoryIcon = LucideIcons.mapPin;
        break;
      case 'system':
        categoryIcon = LucideIcons.info;
        break;
      default:
        categoryIcon = LucideIcons.bell;
    }

    return FastXPressAnimation(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline Column
              SizedBox(
                width: 72,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      width: isUnread ? 14 : 10,
                      height: isUnread ? 14 : 10,
                      decoration: BoxDecoration(
                        color: isUnread
                            ? FastXTheme.accentBlue
                            : FastXTheme.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUnread
                              ? FastXTheme.accentBlue
                              : FastXTheme.border,
                          width: 2,
                        ),
                        boxShadow: isUnread
                            ? [
                                BoxShadow(
                                  color: FastXTheme.accentBlue.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: isUnread
                              ? FastXTheme.accentBlue.withValues(alpha: 0.3)
                              : FastXTheme.borderLight,
                          margin: const EdgeInsets.only(top: 4, bottom: 4),
                        ),
                      )
                    else
                      const SizedBox(height: 24),
                  ],
                ),
              ),

              // Content Column
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: 24,
                    bottom: 24,
                    top: 12,
                  ),
                  child: AnimatedContainer(
                    duration: FastXMotion.standard,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: FastXTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isUnread
                            ? FastXTheme.accentBlue.withValues(alpha: 0.3)
                            : FastXTheme.borderLight,
                      ),
                      boxShadow: isUnread
                          ? [
                              BoxShadow(
                                color: FastXTheme.accentBlue.withValues(
                                  alpha: 0.05,
                                ),
                                blurRadius: 16,
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  categoryIcon,
                                  size: 14,
                                  color: isUnread
                                      ? FastXTheme.accentBlue
                                      : FastXTheme.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  notif.time,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: isUnread
                                            ? FastXTheme.accentBlue
                                            : FastXTheme.textMuted,
                                        fontWeight: isUnread
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                ),
                              ],
                            ),
                            Text(
                              notif.date,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: FastXTheme.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          notif.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: isUnread
                                    ? FastXTheme.textMain
                                    : FastXTheme.textMain.withValues(
                                        alpha: 0.8,
                                      ),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif.description,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: isUnread
                                    ? FastXTheme.textMain.withValues(alpha: 0.9)
                                    : FastXTheme.textMuted,
                              ),
                        ),
                        if (notif.shipmentId != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: FastXTheme.canvas,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: FastXTheme.borderLight),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.package,
                                  size: 14,
                                  color: FastXTheme.textMain,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  notif.shipmentId!,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: FastXTheme.textMain),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  LucideIcons.chevronRight,
                                  size: 14,
                                  color: FastXTheme.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
