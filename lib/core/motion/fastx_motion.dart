import 'package:flutter/material.dart';

import 'dart:math' as math;

/// Centralized Motion Tokens for FastX
class FastXMotion {
  // 1. DURATIONS
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 300);
  static const Duration smooth = Duration(milliseconds: 400);
  static const Duration emphasis = Duration(milliseconds: 550);

  // 2. STANDARD CURVES
  static const Curve fastInteraction = Curves.easeOutQuad;
  static const Curve standardTransition = Curves.easeOutCubic;
  static const Curve smoothTransition = Curves.easeOutQuart;
  static const Curve emphasisTransition = Curves.easeOutQuint;
  static const Curve springLike = Curves.elasticOut;

  // 3. SPRING CONFIGURATION
  // Fast, smooth, controlled spring without excessive bounce
  static final SpringDescription defaultSpring = SpringDescription(
    mass: 1.0,
    stiffness: 250.0,
    damping: 25.0,
  );
}

/// Helper: Reusable Page Transition (Directional)
class FastXPageTransition<T> extends PageRouteBuilder<T> {
  final Widget page;
  final bool isForward;

  FastXPageTransition({required this.page, this.isForward = true})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: FastXMotion.smooth,
        reverseTransitionDuration: FastXMotion.smooth,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Previous screen is handled by the framework if we use a secondary animation for it.
          // In PageRouteBuilder, secondaryAnimation is the animation of the route being pushed on top of us.
          if (MediaQuery.of(context).disableAnimations) {
            return FadeTransition(opacity: animation, child: child);
          }

          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: FastXMotion.smoothTransition,
            reverseCurve: Curves.easeInCubic,
          );

          // New screen enters from right (+24px), scales 0.985 -> 1.0
          final double dx = isForward ? 24.0 : -24.0;

          // Previous screen (when a new route is pushed on top) moves left 0 -> -20px
          final secondaryCurvedAnimation = CurvedAnimation(
            parent: secondaryAnimation,
            curve: FastXMotion.smoothTransition,
            reverseCurve: Curves.easeInCubic,
          );

          final secondaryDx = isForward ? -20.0 : 20.0;

          return SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: Offset(secondaryDx / MediaQuery.of(context).size.width, 0.0),
            ).animate(secondaryCurvedAnimation),
            child: FadeTransition(
              opacity: Tween<double>(
                begin: 1.0,
                end: 0.8,
              ).animate(secondaryCurvedAnimation),
              child: FadeTransition(
                opacity: curvedAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(dx / MediaQuery.of(context).size.width, 0.0),
                    end: Offset.zero,
                  ).animate(curvedAnimation),
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.985,
                      end: 1.0,
                    ).animate(curvedAnimation),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Helper: Fade and Slide up staggered entrance
class FastXFadeSlide extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final double yOffset;

  const FastXFadeSlide({
    super.key,
    required this.child,
    required this.animation,
    this.yOffset = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Opacity(opacity: animation.value, child: child);
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, yOffset * (1.0 - animation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Helper: Scale animation for simple appearances
class FastXScale extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Alignment alignment;

  const FastXScale({
    super.key,
    required this.child,
    required this.animation,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Opacity(opacity: animation.value, child: child);
    }
    return ScaleTransition(
      scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
      alignment: alignment,
      child: FadeTransition(opacity: animation, child: child),
    );
  }
}

/// Helper: Press animation (scale down slightly)
class FastXPressAnimation extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDownTo;

  const FastXPressAnimation({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDownTo = 0.97,
  });

  @override
  State<FastXPressAnimation> createState() => _FastXPressAnimationState();
}

class _FastXPressAnimationState extends State<FastXPressAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: FastXMotion.fast);
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.scaleDownTo)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: FastXMotion.fastInteraction,
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!MediaQuery.of(context).disableAnimations) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (!MediaQuery.of(context).disableAnimations) {
      _controller.reverse();
    }
    widget.onTap?.call();
  }

  void _onTapCancel() {
    if (!MediaQuery.of(context).disableAnimations) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? _onTapDown : null,
      onTapUp: widget.onTap != null ? _onTapUp : null,
      onTapCancel: widget.onTap != null ? _onTapCancel : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnimation.value, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Helper: Create a staggered entrance animation easily
class FastXStagger {
  static Animation<double> create({
    required AnimationController controller,
    required double start,
    required double end,
    Curve curve = FastXMotion.smoothTransition,
  }) {
    return CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: curve),
    );
  }
}

/// Helper: Error Shake animation
class FastXErrorShake extends StatefulWidget {
  final Widget child;
  final bool isError;

  const FastXErrorShake({
    super.key,
    required this.child,
    required this.isError,
  });

  @override
  State<FastXErrorShake> createState() => _FastXErrorShakeState();
}

class _FastXErrorShakeState extends State<FastXErrorShake>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: FastXMotion.fast);
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticIn));
  }

  @override
  void didUpdateWidget(FastXErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isError && !oldWidget.isError) {
      if (!MediaQuery.of(context).disableAnimations) {
        _controller.forward(from: 0.0).then((_) {
          _controller.reverse();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Simple sine wave for shake
        final dx = math.sin(_animation.value * math.pi * 3) * 8.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

/// Helper: Accent Pulse animation
class FastXAccentPulse extends StatefulWidget {
  final Widget child;
  final bool animate;

  const FastXAccentPulse({super.key, required this.child, this.animate = true});

  @override
  State<FastXAccentPulse> createState() => _FastXAccentPulseState();
}

class _FastXAccentPulseState extends State<FastXAccentPulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacityAnimation = Tween<double>(
      begin: 0.8,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.animate) {
      _controller.repeat(reverse: false);
    }
  }

  @override
  void didUpdateWidget(FastXAccentPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) {
      _controller.repeat(reverse: false);
    } else if (!widget.animate && oldWidget.animate) {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  // We need the child's size or a fixed size,
                  // but we'll let the user wrap their widget with a Positioned.fill
                  // or just let Stack size it.
                  child: widget.child,
                ),
              ),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}
