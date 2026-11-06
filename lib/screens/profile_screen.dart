import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import 'auth_screen.dart';
import '../core/motion/fastx_motion.dart';
import '../providers.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: FastXMotion.smooth,
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _showLogoutDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: FastXMotion.standard,
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scale = 0.9 + (0.1 * animation.value);
        return ScaleTransition(
          scale: AlwaysStoppedAnimation(scale),
          child: FadeTransition(
            opacity: animation,
            child: AlertDialog(
              backgroundColor: FastXTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                "Sign out of FastX?",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              content: Text(
                "You'll need to sign in again to access your account.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: FastXTheme.textMuted),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        transitionDuration: FastXMotion.smooth,
                        pageBuilder: (context, anim1, anim2) => FadeTransition(
                          opacity: anim1,
                          child: const AuthScreen(),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Sign out",
                    style: TextStyle(color: FastXTheme.error),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shipmentsAsync = ref.watch(shipmentsStreamProvider);

    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Section
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.0,
                  end: 0.4,
                ),
                yOffset: 12,
                child: _buildProfileHero(context),
              ),

              const SizedBox(height: 32),

              // Activity Summary
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.1,
                  end: 0.5,
                ),
                yOffset: 12,
                child: Text(
                  "Your FastX activity",
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: FastXTheme.textMuted),
                ),
              ),
              const SizedBox(height: 16),
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.15,
                  end: 0.55,
                ),
                yOffset: 12,
                child: shipmentsAsync.when(
                  data: (shipments) {
                    final total = shipments.length;
                    final delivered = shipments
                        .where((s) => s.status == 'delivered')
                        .length;
                    final inTransit = shipments
                        .where((s) => s.status == 'in_transit')
                        .length;
                    return _buildActivitySummary(total, delivered, inTransit);
                  },
                  loading: () => _buildActivitySkeleton(),
                  error: (err, stack) => _buildActivityError(),
                ),
              ),

              const SizedBox(height: 40),

              // Quick Access
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.2,
                  end: 0.6,
                ),
                yOffset: 12,
                child: Text(
                  "Quick access",
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: FastXTheme.textMuted),
                ),
              ),
              const SizedBox(height: 16),
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.25,
                  end: 0.65,
                ),
                yOffset: 12,
                child: Row(
                  children: [
                    _buildShortcut(LucideIcons.mapPin, "Addresses"),
                    const SizedBox(width: 16),
                    _buildShortcut(LucideIcons.headphones, "Support"),
                    const SizedBox(width: 16),
                    _buildShortcut(LucideIcons.creditCard, "Payment"),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Account Controls
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.3,
                  end: 0.7,
                ),
                yOffset: 12,
                child: Text(
                  "Account",
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: FastXTheme.textMuted),
                ),
              ),
              const SizedBox(height: 16),
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.35,
                  end: 0.8,
                ),
                yOffset: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: FastXTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: FastXTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      _AccountTile(
                        title: "Preferences",
                        icon: LucideIcons.sliders,
                      ),
                      _AccountTile(
                        title: "Security",
                        icon: LucideIcons.shieldCheck,
                      ),
                      _AccountTile(
                        title: "Dark Mode",
                        icon: LucideIcons.moon,
                        hasToggle: true,
                        toggleValue: _darkModeEnabled,
                        onToggle: (v) => setState(() => _darkModeEnabled = v),
                      ),
                      _AccountTile(
                        title: "Settings",
                        icon: LucideIcons.settings,
                        onTap: () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: FastXMotion.smooth,
                              pageBuilder: (context, anim1, anim2) =>
                                  const SettingsScreen(),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    final isReducedMotion = MediaQuery.of(
                                      context,
                                    ).disableAnimations;
                                    if (isReducedMotion) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      );
                                    }
                                    final slideAnimation =
                                        Tween<Offset>(
                                          begin: const Offset(0.05, 0),
                                          end: Offset.zero,
                                        ).animate(
                                          CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutCubic,
                                          ),
                                        );
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: slideAnimation,
                                        child: child,
                                      ),
                                    );
                                  },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.45,
                  end: 1.0,
                ),
                yOffset: 12,
                child: FastXPressAnimation(
                  onTap: () => _showLogoutDialog(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: FastXTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: FastXTheme.borderLight),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "Sign Out",
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: FastXTheme.error,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildProfileHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FastXTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FastXTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Subtle F+X Mark Graphic
          Positioned(
            right: -24,
            bottom: -24,
            child: Opacity(
              opacity: 0.03,
              child: Text(
                "F+X",
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 120,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -8,
                ),
              ),
            ),
          ),
          Row(
            children: [
              FastXPressAnimation(
                onTap: () {}, // Add avatar update functionality later
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: FastXTheme.canvas,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FastXTheme.accentBlue.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "N",
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: FastXTheme.accentBlue,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Good morning",
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: FastXTheme.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Mohamed Nifras",
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "nifras@example.com",
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: FastXTheme.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummary(int total, int delivered, int inTransit) {
    return Row(
      children: [
        Expanded(child: _buildMetric("Shipments", total.toString())),
        Container(width: 1, height: 40, color: FastXTheme.borderLight),
        Expanded(
          child: _buildMetric(
            "Delivered",
            delivered.toString(),
            color: const Color(0xFF00C853),
          ),
        ),
        Container(width: 1, height: 40, color: FastXTheme.borderLight),
        Expanded(
          child: _buildMetric(
            "In transit",
            inTransit.toString(),
            color: FastXTheme.accentBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildMetric(
    String label,
    String value, {
    Color color = FastXTheme.textMain,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: FastXTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildActivitySkeleton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (index) => Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: FastXTheme.borderLight,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 48,
              height: 12,
              decoration: BoxDecoration(
                color: FastXTheme.borderLight,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityError() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        "Couldn't load activity metrics",
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: FastXTheme.error),
      ),
    );
  }

  Widget _buildShortcut(IconData icon, String label) {
    return Expanded(
      child: FastXPressAnimation(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: FastXTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FastXTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: FastXTheme.accentBlue),
              const SizedBox(height: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: FastXTheme.textMain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool hasToggle;
  final bool toggleValue;
  final ValueChanged<bool>? onToggle;

  final VoidCallback? onTap;

  const _AccountTile({
    required this.title,
    required this.icon,
    this.hasToggle = false,
    this.toggleValue = false,
    this.onToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FastXPressAnimation(
      onTap: hasToggle ? () => onToggle?.call(!toggleValue) : (onTap ?? () {}),
      child: Container(
        color: Colors.transparent, // to catch taps
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: FastXTheme.textMuted, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (hasToggle)
              SizedBox(
                height: 24,
                child: Switch(
                  value: toggleValue,
                  onChanged: onToggle,
                  activeThumbColor: FastXTheme.surface,
                  activeTrackColor: FastXTheme.accentBlue,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              )
            else
              const Icon(
                LucideIcons.chevronRight,
                color: FastXTheme.textMuted,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}
