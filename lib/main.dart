import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme.dart';
import 'core/motion/fastx_motion.dart';
import 'tracking_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/notifications_screen.dart';
import 'providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: FastXApp()));
}

class FastXApp extends StatelessWidget {
  const FastXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FastX Shipping',
      theme: FastXTheme.themeData,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

// Temporary MainScreen to avoid compile errors from auth_screen.dart
// We'll replace this when we build the dashboard.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with TickerProviderStateMixin {
  late AnimationController _arrivalController;
  late AnimationController _navController;
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);
  int _previousIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    NotificationsScreen(),
    TrackingScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _arrivalController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _navController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Trigger arrival impact slightly after the screen transitions in
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _arrivalController.forward();
    });
  }

  @override
  void dispose() {
    _arrivalController.dispose();
    _navController.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  void _onNavTapped(int index) {
    if (_currentIndexNotifier.value == index) return;
    _previousIndex = _currentIndexNotifier.value;
    _currentIndexNotifier.value = index;
    _navController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final isReducedMotion = MediaQuery.of(context).disableAnimations;
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      body: Stack(
        children: [
          // Directional content transition
          ValueListenableBuilder<int>(
            valueListenable: _currentIndexNotifier,
            builder: (context, currentIndex, _) {
              return AnimatedBuilder(
                animation: _navController,
                builder: (context, child) {
                  final fadeValue = Curves.easeOut.transform(
                    _navController.value,
                  );

                  return Stack(
                    children: _screens.asMap().entries.map((entry) {
                      int i = entry.key;
                      Widget screen = entry.value;

                      bool isCurrent = i == currentIndex;
                      bool isPrevious = i == _previousIndex;
                      bool isActive =
                          isCurrent ||
                          (isPrevious && _navController.isAnimating);

                      double opacity = 0.0;

                      if (isCurrent) {
                        opacity = _navController.isAnimating ? fadeValue : 1.0;
                      } else if (isPrevious) {
                        opacity = _navController.isAnimating
                            ? (1.0 - fadeValue)
                            : 0.0;
                      }

                      return Offstage(
                        offstage: !isActive,
                        child: TickerMode(
                          enabled: isActive,
                          child: Opacity(opacity: opacity, child: screen),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),

          // Arrival Impact (Subtle radial wave)
          if (!isReducedMotion)
            AnimatedBuilder(
              animation: _arrivalController,
              builder: (context, child) {
                if (!_arrivalController.isAnimating ||
                    _arrivalController.value == 0 ||
                    _arrivalController.value == 1) {
                  return const SizedBox.shrink();
                }
                final waveOp = (1.0 - _arrivalController.value) * 0.1;
                final scale = 1.0 + (_arrivalController.value * 2.0);
                return Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 100 * scale,
                        height: 100 * scale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: FastXTheme.accent.withValues(alpha: waveOp),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: RepaintBoundary(
                      child: Container(
                        height: 64,
                        decoration: BoxDecoration(
                          color: FastXTheme.ink.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: FastXTheme.ink.withValues(alpha: 0.2),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ValueListenableBuilder<int>(
                          valueListenable: _currentIndexNotifier,
                          builder: (context, currentIndex, _) {
                            return Stack(
                              children: [
                                // Active indicator pill using AnimatedAlign for flawless positioning
                                AnimatedAlign(
                                  duration: const Duration(milliseconds: 300),
                                  curve: FastXMotion.smoothTransition,
                                  alignment: Alignment(
                                    -1.0 + (currentIndex * (2.0 / 4.0)),
                                    0,
                                  ),
                                  child: FractionallySizedBox(
                                    widthFactor: 0.20,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: FastXTheme.surface.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Icons and labels
                                Row(
                                  children: [
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: LucideIcons.home,
                                        label: "Home",
                                        isSelected: currentIndex == 0,
                                        onTap: () => _onNavTapped(0),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: LucideIcons.bell,
                                        label: "Alerts",
                                        badgeCount: unreadCount,
                                        isSelected: currentIndex == 1,
                                        onTap: () => _onNavTapped(1),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: LucideIcons.packageSearch,
                                        label: "Track",
                                        isSelected: currentIndex == 2,
                                        onTap: () => _onNavTapped(2),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: LucideIcons.history,
                                        label: "History",
                                        isSelected: currentIndex == 3,
                                        onTap: () => _onNavTapped(3),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: LucideIcons.user,
                                        label: "Profile",
                                        isSelected: currentIndex == 4,
                                        onTap: () => _onNavTapped(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  State<_NavBarItem> createState() => _NavBarItemState();
}

class _NavBarItemState extends State<_NavBarItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconScaleController;

  @override
  void initState() {
    super.initState();
    _iconScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void didUpdateWidget(covariant _NavBarItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _iconScaleController.forward().then(
        (_) => _iconScaleController.reverse(),
      );
    }
  }

  @override
  void dispose() {
    _iconScaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: FastXMotion.smoothTransition,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _iconScaleController,
                builder: (context, child) {
                  final scale = 1.0 + (_iconScaleController.value * 0.06);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedTheme(
                      data: Theme.of(context).copyWith(
                        iconTheme: IconThemeData(
                          color: widget.isSelected
                              ? FastXTheme.surface
                              : FastXTheme.textMuted,
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 20,
                        color: widget.isSelected
                            ? FastXTheme.surface
                            : FastXTheme.textMuted,
                      ),
                    ),
                    if (widget.badgeCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: FastXTheme.accentBlue,
                            shape: BoxShape.circle,
                            border: Border.all(color: FastXTheme.ink, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (widget.isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: FastXTheme.surface),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// HomeScreen imported from screens/home_screen.dart
