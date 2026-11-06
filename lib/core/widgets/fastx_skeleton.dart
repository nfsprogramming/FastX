import 'package:flutter/material.dart';

import '../../theme.dart';

class FastXSkeletonBox extends StatefulWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final bool animate;

  const FastXSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.animate = true,
  });

  @override
  State<FastXSkeletonBox> createState() => _FastXSkeletonBoxState();
}

class _FastXSkeletonBoxState extends State<FastXSkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacity = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect reduced motion
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations && _controller.isAnimating) {
      _controller.stop();
    } else if (!disableAnimations &&
        widget.animate &&
        !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: FastXTheme.borderLight.withValues(alpha: _opacity.value),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

class FastXSkeletonText extends StatelessWidget {
  final double width;
  final double height;
  final bool animate;

  const FastXSkeletonText({
    super.key,
    this.width = 100,
    this.height = 14,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return FastXSkeletonBox(
      width: width,
      height: height,
      borderRadius: height / 2,
      animate: animate,
    );
  }
}

class FastXSkeletonCircle extends StatelessWidget {
  final double size;
  final bool animate;

  const FastXSkeletonCircle({
    super.key,
    required this.size,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return FastXSkeletonBox(
      width: size,
      height: size,
      borderRadius: size / 2,
      animate: animate,
    );
  }
}
