import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../core/motion/fastx_motion.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _slides = [
    {
      "title": "Your delivery,\nalways in motion.",
      "description": "Track your shipments with a clearer, faster way to stay connected to every delivery.",
      "image": "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80",
    },
    {
      "title": "Know where\nit is. Always.",
      "description": "Follow your package journey with real-time shipment status and meaningful delivery updates.",
      "image": "https://images.unsplash.com/photo-1550989460-0adf9ea622e2?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80",
    },
    {
      "title": "Move smarter\nwith FastX.",
      "description": "Everything you need to manage your deliveries, in one simple experience.",
      "image": "https://images.unsplash.com/photo-1617326887823-3806fb97fc0c?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80",
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: FastXMotion.smooth,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AuthScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final isReducedMotion = MediaQuery.of(context).disableAnimations;
            if (isReducedMotion) {
              return FadeTransition(opacity: animation, child: child);
            }
            final slideAnimation =
                Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slideAnimation, child: child),
            );
          },
        ),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReducedMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      body: Column(
        children: [
          // Carousel Area
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _slides.length,
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double pageValue = index.toDouble();
                    if (_pageController.position.haveDimensions) {
                      pageValue =
                          _pageController.page ??
                          _pageController.initialPage.toDouble();
                    }
                    final double diff = (pageValue - index).clamp(-1.0, 1.0);
                    final double parallaxOffset =
                        diff * MediaQuery.of(context).size.width * 0.3;

                    return _buildSlide(index, parallaxOffset, isReducedMotion);
                  },
                );
              },
            ),
          ),

          // Bottom Fixed Controls
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      return AnimatedContainer(
                        duration: FastXMotion.standard,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 6,
                        width: _currentPage == index ? 24 : 6,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? FastXTheme.accent
                              : FastXTheme.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 32),
                  // CTA Button
                  SizedBox(
                    width: double.infinity,
                    child: _currentPage == _slides.length - 1
                        ? _DragToEnterSlider(onComplete: _completeOnboarding)
                        : FastXPressAnimation(
                            onTap: _nextPage,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                color: FastXTheme.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "Continue",
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: FastXTheme.ink,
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
        ],
      ),
    );
  }

  Widget _buildSlide(int index, double parallaxOffset, bool isReducedMotion) {
    final slide = _slides[index];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 0),
      child: Column(
        children: [
          // Image Card
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Image with Parallax
                  Transform.translate(
                    offset: Offset(isReducedMotion ? 0.0 : parallaxOffset, 0),
                    child: Image.network(
                      slide['image']!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: FastXTheme.borderLight);
                      },
                    ),
                  ),
                  // Warm Gradient Overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            FastXTheme.ink.withValues(alpha: 0.1),
                            FastXTheme.accent.withValues(alpha: 0.6),
                          ],
                          stops: const [0.5, 0.8, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Text Content
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.boxes,
                      size: 16,
                      color: FastXTheme.accentBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "FASTX",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: FastXTheme.textMuted,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  slide['title']!,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  slide['description']!,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: FastXTheme.textMuted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DragToEnterSlider extends StatefulWidget {
  final VoidCallback onComplete;

  const _DragToEnterSlider({required this.onComplete});

  @override
  State<_DragToEnterSlider> createState() => _DragToEnterSliderState();
}

class _DragToEnterSliderState extends State<_DragToEnterSlider>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0;
  bool _isCompleted = false;

  late AnimationController _snapController;
  late Animation<double> _snapAnimation;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _snapController.addListener(() {
      setState(() {
        _dragPosition = _snapAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details, double maxWidth) {
    if (_isCompleted) return;
    setState(() {
      _dragPosition += details.delta.dx;
      if (_dragPosition < 0) _dragPosition = 0;
      if (_dragPosition > maxWidth - 56) _dragPosition = maxWidth - 56;
    });
  }

  void _onPanEnd(DragEndDetails details, double maxWidth) {
    if (_isCompleted) return;
    if (_dragPosition > (maxWidth - 56) * 0.8) {
      setState(() {
        _dragPosition = maxWidth - 56;
        _isCompleted = true;
      });
      widget.onComplete();
    } else {
      _snapAnimation = Tween<double>(begin: _dragPosition, end: 0).animate(
        CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
      );
      _snapController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: FastXTheme.borderLight),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          return Stack(
            children: [
              // Background Text and Arrows
              Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 32),
                    Text(
                      "Get Started",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FastXTheme.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 24.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.chevronRight,
                        color: FastXTheme.textMuted,
                        size: 16,
                      ),
                      const SizedBox(width: -8),
                      Icon(
                        LucideIcons.chevronRight,
                        color: FastXTheme.textMuted,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              // Draggable Handle
              Positioned(
                left: _dragPosition,
                top: 4,
                bottom: 4,
                child: GestureDetector(
                  onPanUpdate: (details) => _onPanUpdate(details, maxWidth),
                  onPanEnd: (details) => _onPanEnd(details, maxWidth),
                  child: Container(
                    width: 56,
                    height: 56,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: FastXTheme.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: FastXTheme.accent.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      LucideIcons.package,
                      color: FastXTheme.ink,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
