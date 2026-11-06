import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../core/motion/fastx_motion.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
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
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    setState(() {
      _darkModeEnabled = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode_enabled', value);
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
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pushAndRemoveUntil(
                      PageRouteBuilder(
                        transitionDuration: FastXMotion.smooth,
                        pageBuilder: (context, anim1, anim2) => FadeTransition(
                          opacity: anim1,
                          child: const AuthScreen(),
                        ),
                      ),
                      (route) => false,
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
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: FastXTheme.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: FastXTheme.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.0,
                  end: 0.4,
                ),
                yOffset: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Settings",
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Make FastX work your way.",
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: FastXTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.1,
                  end: 0.5,
                ),
                yOffset: 12,
                child: _buildSectionTitle("Experience"),
              ),
              const SizedBox(height: 16),
              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.15,
                  end: 0.55,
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
                      _SettingsTile(
                        title: "Dark Mode",
                        icon: LucideIcons.moon,
                        hasToggle: true,
                        toggleValue: _darkModeEnabled,
                        onToggle: _toggleDarkMode,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 48),

              FastXFadeSlide(
                animation: FastXStagger.create(
                  controller: _entranceController,
                  start: 0.25,
                  end: 0.65,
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

  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: FastXTheme.textMuted),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 1,
          color: FastXTheme.borderLight,
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool hasToggle;
  final bool toggleValue;
  final ValueChanged<bool>? onToggle;

  const _SettingsTile({
    required this.title,
    required this.icon,
    this.hasToggle = false,
    this.toggleValue = false,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return FastXPressAnimation(
      onTap: () => onToggle?.call(!toggleValue),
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
              ),
          ],
        ),
      ),
    );
  }
}
