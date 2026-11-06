import 'package:flutter/material.dart';

import '../../theme.dart';
import '../motion/fastx_motion.dart';
import '../../widgets/fastx_logo.dart';

class FastXLoader extends StatefulWidget {
  final double size;
  final Color? color;

  const FastXLoader({super.key, this.size = 32.0, this.color});

  @override
  State<FastXLoader> createState() => _FastXLoaderState();
}

class _FastXLoaderState extends State<FastXLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FastXMotion.emphasis,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // FastX signature: slight horizontal directional pulse to simulate speed/motion
        final dx = Curves.easeInOut.transform(_controller.value) * 6.0;
        final opacity = 0.5 + (0.5 * _controller.value);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: FastXLogo(
        size: widget.size,
        color: widget.color ?? FastXTheme.accentBlue,
      ),
    );
  }
}
