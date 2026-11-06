import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';
import 'data.dart';
import 'screens/shipment_details_screen.dart';
import 'core/motion/fastx_motion.dart';
import 'core/widgets/fastx_error_state.dart';

class TrackingScreen extends StatefulWidget {
  final Shipment? shipment;

  const TrackingScreen({super.key, this.shipment});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _entranceController;
  late AnimationController _routeDrawController;

  bool _isRefreshing = false;
  final ValueNotifier<int?> _expandedStep = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _routeDrawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (MediaQuery.of(context).disableAnimations) {
          _entranceController.value = 1.0;
          _routeDrawController.value = 1.0;
        } else {
          _entranceController.forward();
          _routeDrawController.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _entranceController.dispose();
    _routeDrawController.dispose();
    _expandedStep.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  void _showActionSheet(BuildContext context, Shipment shipment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: FastXTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FastXTheme.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(
                    LucideIcons.copy,
                    color: FastXTheme.textMain,
                  ),
                  title: Text(
                    "Copy Tracking ID",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: shipment.id));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Tracking ID copied"),
                        backgroundColor: FastXTheme.surface,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    LucideIcons.refreshCw,
                    color: FastXTheme.textMain,
                  ),
                  title: Text(
                    "Refresh Status",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _handleRefresh();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    LucideIcons.info,
                    color: FastXTheme.textMain,
                  ),
                  title: Text(
                    "View Details",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return ShipmentDetailsScreen(shipment: shipment);
                        },
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: CurvedAnimation(
                                  parent: animation,
                                  curve: FastXMotion.smoothTransition,
                                ),
                                child: child,
                              );
                            },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'in_transit':
        return 'In Transit';
      case 'delivered':
        return 'Delivered';
      case 'delayed':
        return 'Delayed';
      case 'out_for_delivery':
        return 'Out for Delivery';
      default:
        return 'Pending';
    }
  }

  Widget _buildAnimatedItem(
    Widget child,
    double start,
    double end, {
    double yOffset = 16.0,
  }) {
    final isReducedMotion = MediaQuery.of(context).disableAnimations;
    if (isReducedMotion) return child;

    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: FastXMotion.smoothTransition),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, yOffset / 100.0), // Very subtle vertical shift
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (mockShipments.isEmpty) {
      return Scaffold(
        backgroundColor: FastXTheme.canvas,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "Tracking",
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        body: FastXErrorState(
          title: "Unable to load shipment",
          message: "The requested shipment could not be found or the network is unavailable.",
          onRetry: () => setState(() {}),
        ),
      );
    }

    final shipment = widget.shipment ?? mockShipments.first;
    final isReducedMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text("Tracking", style: Theme.of(context).textTheme.titleMedium),
        actions: [
          IconButton(
            icon: const Icon(
              LucideIcons.moreHorizontal,
              color: FastXTheme.textMain,
            ),
            onPressed: () => _showActionSheet(context, shipment),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: FastXTheme.accentBlue,
        backgroundColor: FastXTheme.surface,
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildAnimatedItem(
                    _buildShipmentIdentity(shipment),
                    0.0,
                    0.4,
                  ),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(
                    _buildRouteVisualization(shipment, isReducedMotion),
                    0.1,
                    0.6,
                  ),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(_buildDeliveryStatus(shipment), 0.2, 0.7),
                  const SizedBox(height: 24),
                  _buildAnimatedItem(_buildCheckpoints(shipment), 0.3, 0.8),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(_buildDetailsPreview(shipment), 0.4, 1.0),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShipmentIdentity(Shipment shipment) {
    return Hero(
      tag: 'shipment_${shipment.id}',
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TrackingIdCopyWidget(id: shipment.id),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: shipment.status == 'delivered'
                        ? FastXTheme.textMain.withValues(alpha: 0.1)
                        : FastXTheme.accentBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _formatStatus(shipment.status).toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: shipment.status == 'delivered'
                          ? FastXTheme.textMain
                          : FastXTheme.accentBlue,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              "${shipment.fromCity} → ${shipment.toCity}",
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteVisualization(Shipment shipment, bool isReducedMotion) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: FastXTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FastXTheme.borderLight),
      ),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_routeDrawController, _pulseController]),
          builder: (context, child) {
            return CustomPaint(
              size: const Size(double.infinity, 160),
              painter: _CommandRoutePainter(
                progress: shipment.progress / 100.0,
                drawProgress: _routeDrawController.value,
                pulse: isReducedMotion ? 0.0 : _pulseController.value,
                originCode: shipment.fromCode,
                destCode: shipment.toCode,
                status: shipment.status,
                isRefreshing: _isRefreshing,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDeliveryStatus(Shipment shipment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "EXPECTED DELIVERY",
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        Text(
          shipment.eta.isNotEmpty ? shipment.eta : 'Pending',
          style: Theme.of(context).textTheme.displaySmall
              ?.copyWith(fontSize: 28),
        ),
      ],
    );
  }

  Widget _buildCheckpoints(Shipment shipment) {
    // Generate realistic checkpoints based on status and progress
    final List<Map<String, dynamic>> steps = [
      {
        'title': 'Order Processed',
        'location': shipment.origin,
        'done': true,
        'active': shipment.status == 'pending',
      },
      {
        'title': 'Picked Up',
        'location': shipment.fromCity,
        'done': shipment.progress > 10,
        'active': shipment.status == 'in_transit' && shipment.progress < 50,
      },
      {
        'title': 'In Transit',
        'location': 'Hub Network',
        'done': shipment.progress > 50,
        'active': shipment.status == 'in_transit' && shipment.progress >= 50,
      },
      {
        'title': 'Out for Delivery',
        'location': shipment.toCity,
        'done': shipment.status == 'delivered',
        'active': shipment.status == 'out_for_delivery',
      },
      {
        'title': 'Delivered',
        'location': shipment.destination,
        'done': shipment.status == 'delivered',
        'active': shipment.status == 'delivered',
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: FastXTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FastXTheme.borderLight),
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isLast = index == steps.length - 1;
          return _CheckpointTile(
            step: step,
            isLast: isLast,
            index: index,
            expandedStep: _expandedStep,
          );
        }),
      ),
    );
  }

  Widget _buildDetailsPreview(Shipment shipment) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FastXTheme.canvas,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FastXTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDetailItem("PROGRESS", "${shipment.progress}%"),
          Container(width: 1, height: 32, color: FastXTheme.border),
          _buildDetailItem("SERVICE", "Express"),
          Container(width: 1, height: 32, color: FastXTheme.border),
          _buildDetailItem("WEIGHT", "2.4 kg"),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _CheckpointTile extends StatelessWidget {
  final Map<String, dynamic> step;
  final bool isLast;
  final int index;
  final ValueNotifier<int?> expandedStep;

  const _CheckpointTile({
    required this.step,
    required this.isLast,
    required this.index,
    required this.expandedStep,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = step['active'] as bool;
    final isDone = step['done'] as bool;

    return ValueListenableBuilder<int?>(
      valueListenable: expandedStep,
      builder: (context, expandedIndex, _) {
        final isExpanded = expandedIndex == index || isActive;

        return InkWell(
          onTap: () {
            if (expandedStep.value == index) {
              expandedStep.value = null;
            } else {
              expandedStep.value = index;
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeline Graphics
                Column(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isActive
                            ? FastXTheme.accentBlue
                            : (isDone ? FastXTheme.ink : FastXTheme.canvas),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isActive
                              ? FastXTheme.accentBlue
                              : (isDone ? FastXTheme.ink : FastXTheme.border),
                          width: 2,
                        ),
                      ),
                      child: isActive
                          ? Center(
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: FastXTheme.surface,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : (isDone
                                ? const Center(
                                    child: Icon(
                                      LucideIcons.check,
                                      size: 10,
                                      color: FastXTheme.surface,
                                    ),
                                  )
                                : null),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: isExpanded
                            ? 48
                            : 24, // Expand line height if content expands
                        color: isDone ? FastXTheme.ink : FastXTheme.borderLight,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                      ),
                  ],
                ),
                const SizedBox(width: 20),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step['title'],
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: (isActive || isDone)
                                  ? FastXTheme.textMain
                                  : FastXTheme.textMuted,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                      AnimatedSize(
                        duration: FastXMotion.standard,
                        curve: FastXMotion.smoothTransition,
                        child: isExpanded
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  top: 8.0,
                                  bottom: 4.0,
                                ),
                                child: Text(
                                  step['location'],
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: FastXTheme.textMuted),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CommandRoutePainter extends CustomPainter {
  final double progress; // 0.0 to 1.0 (actual shipment progress)
  final double drawProgress; // 0.0 to 1.0 (entrance animation)
  final double pulse;
  final String originCode;
  final String destCode;
  final String status;
  final bool isRefreshing;

  _CommandRoutePainter({
    required this.progress,
    required this.drawProgress,
    required this.pulse,
    required this.originCode,
    required this.destCode,
    required this.status,
    required this.isRefreshing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()
      ..color = FastXTheme.borderLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = status == 'delivered'
          ? FastXTheme.textMain
          : FastXTheme.accentBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final double startX = 40;
    final double endX = size.width - 40;
    final double midY = size.height / 2;

    // Draw the baseline track (Z-shape pipeline horizontally)
    final path = Path()
      ..moveTo(startX, midY)
      ..lineTo(endX, midY);

    if (drawProgress > 0) {
      canvas.drawPath(path, trackPaint);

      // Calculate current active progress limit for drawing
      final currentProgress = progress * drawProgress;

      final activePath = Path()
        ..moveTo(startX, midY)
        ..lineTo(startX + ((endX - startX) * currentProgress), midY);

      canvas.drawPath(activePath, activePaint);

      // Draw nodes
      _drawNode(canvas, Offset(startX, midY), originCode, true);
      _drawNode(canvas, Offset(endX, midY), destCode, progress >= 1.0);

      // Draw Marker
      if (currentProgress > 0) {
        final markerX = startX + ((endX - startX) * currentProgress);
        final markerOffset = Offset(markerX, midY);

        // Pulse ring
        if (pulse > 0 && status != 'delivered') {
          final ringPaint = Paint()
            ..color = FastXTheme.accentBlue.withValues(
              alpha: 0.15 * (1 - pulse),
            )
            ..style = PaintingStyle.fill;
          canvas.drawCircle(markerOffset, 12 + (pulse * 8), ringPaint);
        }

        // Marker core
        final coreColor = status == 'delivered'
            ? FastXTheme.textMain
            : FastXTheme.surface;
        canvas.drawCircle(
          markerOffset,
          12,
          Paint()..color = FastXTheme.borderLight,
        );
        canvas.drawCircle(markerOffset, 11, Paint()..color = coreColor);

        // F+X Inner
        if (status != 'delivered') {
          final textPainter = TextPainter(
            text: TextSpan(
              text: 'F+X',
              style: TextStyle(
                color: FastXTheme.accentBlue,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();
          textPainter.paint(
            canvas,
            markerOffset -
                Offset(textPainter.width / 2, textPainter.height / 2),
          );
        } else {
          // checkmark
          final checkPaint = Paint()
            ..color = FastXTheme.surface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;

          final checkPath = Path()
            ..moveTo(markerOffset.dx - 3, markerOffset.dy)
            ..lineTo(markerOffset.dx - 1, markerOffset.dy + 3)
            ..lineTo(markerOffset.dx + 4, markerOffset.dy - 3);
          canvas.drawPath(checkPath, checkPaint);
        }
      }
    }
  }

  void _drawNode(Canvas canvas, Offset offset, String code, bool isActive) {
    canvas.drawCircle(offset, 6, Paint()..color = FastXTheme.canvas);
    canvas.drawCircle(
      offset,
      4,
      Paint()
        ..color = isActive
            ? (status == 'delivered'
                  ? FastXTheme.textMain
                  : FastXTheme.accentBlue)
            : FastXTheme.border,
    );

    // Draw text
    final textPainter = TextPainter(
      text: TextSpan(
        text: code,
        style: const TextStyle(
          color: FastXTheme.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset + const Offset(-12, 16));
  }

  @override
  bool shouldRepaint(covariant _CommandRoutePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.pulse != pulse ||
        oldDelegate.isRefreshing != isRefreshing;
  }
}

class _TrackingIdCopyWidget extends StatefulWidget {
  final String id;
  const _TrackingIdCopyWidget({required this.id});

  @override
  State<_TrackingIdCopyWidget> createState() => _TrackingIdCopyWidgetState();
}

class _TrackingIdCopyWidgetState extends State<_TrackingIdCopyWidget> {
  bool _isCopied = false;

  void _handleCopy() {
    if (_isCopied) return;
    Clipboard.setData(ClipboardData(text: widget.id));
    setState(() => _isCopied = true);
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FastXPressAnimation(
      onTap: _handleCopy,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.id,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: _isCopied ? FastXTheme.accentBlue : FastXTheme.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: FastXMotion.fast,
            child: Icon(
              _isCopied ? LucideIcons.check : LucideIcons.copy,
              key: ValueKey(_isCopied),
              size: 14,
              color: _isCopied ? FastXTheme.accentBlue : FastXTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
