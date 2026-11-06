import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../data.dart';
import '../core/motion/fastx_motion.dart';
import '../tracking_screen.dart';

class ShipmentDetailsScreen extends StatefulWidget {
  final Shipment shipment;

  const ShipmentDetailsScreen({super.key, required this.shipment});

  @override
  State<ShipmentDetailsScreen> createState() => _ShipmentDetailsScreenState();
}

class _ShipmentDetailsScreenState extends State<ShipmentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (MediaQuery.of(context).disableAnimations) {
          _entranceController.value = 1.0;
        } else {
          _entranceController.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  void _navigateToTracking() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return TrackingScreen(shipment: widget.shipment);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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

  String _getStatusDescription(String status, Shipment shipment) {
    switch (status) {
      case 'in_transit':
        return 'Package is moving toward ${shipment.toCity}';
      case 'delivered':
        return 'Package has been delivered to destination';
      case 'delayed':
        return 'Package is experiencing a slight delay';
      case 'out_for_delivery':
        return 'Package is out for final delivery in ${shipment.toCity}';
      default:
        return 'Package is currently pending processing';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'delivered':
        return FastXTheme.textMain;
      case 'delayed':
        return Colors.redAccent;
      default:
        return FastXTheme.accentBlue;
    }
  }

  Widget _buildAnimatedItem(Widget child, double start, double end) {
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
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;

    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text("Shipment", style: Theme.of(context).textTheme.titleMedium),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: FastXTheme.textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              LucideIcons.refreshCw,
              color: FastXTheme.textMain,
              size: 20,
            ),
            onPressed: _handleRefresh,
          ),
          IconButton(
            icon: const Icon(
              LucideIcons.share,
              color: FastXTheme.textMain,
              size: 20,
            ),
            onPressed: () {},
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildAnimatedItem(_buildHeroIdentity(shipment), 0.0, 0.4),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(_buildPackageVisual(shipment), 0.1, 0.5),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(_buildRouteIdentity(shipment), 0.2, 0.6),
                  const SizedBox(height: 16),
                  _buildAnimatedItem(
                    _buildStatusPresentation(shipment),
                    0.3,
                    0.7,
                  ),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(
                    _buildInformationSection(shipment),
                    0.4,
                    0.8,
                  ),
                  const SizedBox(height: 48),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildHeroIdentity(Shipment shipment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _CopyableTrackingId(id: shipment.id),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(shipment.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _formatStatus(shipment.status).toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: _getStatusColor(shipment.status),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "${shipment.fromCity} → ${shipment.toCity}",
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPackageVisual(Shipment shipment) {
    final statusColor = _getStatusColor(shipment.status);

    return Center(
      child: Container(
        width: 140,
        height: 160,
        decoration: BoxDecoration(
          color: FastXTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FastXTheme.border),
          boxShadow: [
            BoxShadow(
              color: statusColor.withValues(alpha: 0.05),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Abstract package lines
            Positioned(
              top: 32,
              child: Container(
                width: 60,
                height: 2,
                color: FastXTheme.borderLight,
              ),
            ),
            Positioned(
              bottom: 32,
              child: Container(
                width: 60,
                height: 2,
                color: FastXTheme.borderLight,
              ),
            ),
            // Accent indicator based on status
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
              ),
            ),
            // Identity
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "F+X",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "PACKAGE",
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(letterSpacing: 1.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteIdentity(Shipment shipment) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                shipment.fromCode.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(letterSpacing: 1.5),
                textAlign: TextAlign.left,
              ),
            ),
            Expanded(
              child: Text(
                shipment.toCode.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(letterSpacing: 1.5),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: FastXTheme.textMain,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Container(
                height: 2,
                color: FastXTheme.textMain,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            Text(
              "F+X",
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: FastXTheme.textMain,
              ),
            ),
            Expanded(
              child: Container(
                height: 2,
                color: FastXTheme.borderLight,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: shipment.status == 'delivered'
                    ? FastXTheme.textMain
                    : FastXTheme.border,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusPresentation(Shipment shipment) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FastXTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FastXTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatStatus(shipment.status).toUpperCase(),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            _getStatusDescription(shipment.status, shipment),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: FastXTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection(Shipment shipment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoGroup("ROUTE", [
          _buildInfoRow("Origin", shipment.origin),
          const SizedBox(height: 16),
          _buildInfoRow("Destination", shipment.destination),
        ]),
        const SizedBox(height: 32),
        _buildInfoGroup("DELIVERY", [
          _buildInfoRow("Created", shipment.date),
          const SizedBox(height: 16),
          _buildInfoRow(
            "Expected Delivery",
            shipment.eta.isNotEmpty ? shipment.eta : 'Pending',
          ),
        ]),
      ],
    );
  }

  Widget _buildInfoGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FastXTheme.textMuted),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: FastXPressAnimation(
          onTap: _navigateToTracking,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: FastXTheme.textMain,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.map,
                  color: FastXTheme.surface,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  "Track Shipment",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: FastXTheme.surface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyableTrackingId extends StatefulWidget {
  final String id;
  const _CopyableTrackingId({required this.id});

  @override
  State<_CopyableTrackingId> createState() => _CopyableTrackingIdState();
}

class _CopyableTrackingIdState extends State<_CopyableTrackingId> {
  bool _isCopied = false;

  void _handleCopy() {
    if (_isCopied) return;
    Clipboard.setData(ClipboardData(text: widget.id));
    setState(() => _isCopied = true);
    HapticFeedback.lightImpact();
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.id,
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(fontSize: 32),
          ),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: FastXMotion.fast,
            child: Icon(
              _isCopied ? LucideIcons.check : LucideIcons.copy,
              key: ValueKey(_isCopied),
              size: 20,
              color: _isCopied ? FastXTheme.accentBlue : FastXTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
