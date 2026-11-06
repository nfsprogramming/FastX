import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../data.dart';
import 'shipment_details_screen.dart';
import '../core/motion/fastx_motion.dart';
import '../core/widgets/fastx_empty_state.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  bool _isSearchExpanded = false;

  int _selectedFilter = 0; // 0: All, 1: In Transit, 2: Delivered, 3: Cancelled
  final List<String> _filters = ["All", "In Transit", "Delivered", "Cancelled"];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: FastXMotion.smooth,
    )..forward();
    _searchController.addListener(() {
      final query = _searchController.text.trim();
      if (_searchQuery != query) {
        setState(() => _searchQuery = query);
        _entranceController.forward(from: 0.0);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            FastXFadeSlide(
              animation: FastXStagger.create(
                controller: _entranceController,
                start: 0.0,
                end: 0.3,
              ),
              yOffset: -12,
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
                          "History",
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your shipment journey",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FastXTheme.textMuted),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        _isSearchExpanded ? LucideIcons.x : LucideIcons.search,
                        color: _isSearchExpanded
                            ? FastXTheme.accentBlue
                            : FastXTheme.textMain,
                      ),
                      onPressed: () {
                        setState(() {
                          _isSearchExpanded = !_isSearchExpanded;
                          if (!_isSearchExpanded) {
                            _searchController.clear();
                            _searchFocusNode.unfocus();
                          } else {
                            _searchFocusNode.requestFocus();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Search Field
            AnimatedSize(
              duration: FastXMotion.standard,
              curve: FastXMotion.smoothTransition,
              child: !_isSearchExpanded
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        decoration: InputDecoration(
                          hintText:
                              "Search tracking ID, origin, destination...",
                          hintStyle: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FastXTheme.textMuted),
                          prefixIcon: const Icon(
                            LucideIcons.search,
                            color: FastXTheme.textMuted,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: FastXTheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: FastXTheme.borderLight,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: FastXTheme.borderLight,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: FastXTheme.accentBlue,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
            ),

            // Filter Row
            FastXFadeSlide(
              animation: FastXStagger.create(
                controller: _entranceController,
                start: 0.1,
                end: 0.4,
              ),
              yOffset: -12,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Row(
                  children: List.generate(_filters.length, (index) {
                    final isSelected = _selectedFilter == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          if (_selectedFilter != index) {
                            setState(() => _selectedFilter = index);
                            _entranceController.forward(from: 0.0);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: AnimatedContainer(
                          duration: FastXMotion.standard,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? FastXTheme.accentBlue
                                : FastXTheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isSelected
                                  ? FastXTheme.accentBlue
                                  : FastXTheme.borderLight,
                            ),
                          ),
                          child: Text(
                            _filters[index],
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: isSelected
                                      ? FastXTheme.surface
                                      : FastXTheme.textMuted,
                                ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Timeline
            Expanded(
              child: RefreshIndicator(
                color: FastXTheme.accentBlue,
                backgroundColor: FastXTheme.surface,
                onRefresh: _handleRefresh,
                child: Builder(
                  builder: (context) {
                    final filteredShipments = mockShipments.where((s) {
                      if (_selectedFilter == 1 && s.status != 'in_transit') {
                        return false;
                      }
                      if (_selectedFilter == 2 && s.status != 'delivered') {
                        return false;
                      }
                      if (_selectedFilter == 3) {
                        return false; // Mocking no cancelled shipments
                      }

                      if (_searchQuery.isNotEmpty) {
                        final q = _searchQuery.toLowerCase();
                        if (!s.id.toLowerCase().contains(q) &&
                            !s.origin.toLowerCase().contains(q) &&
                            !s.destination.toLowerCase().contains(q)) {
                          return false;
                        }
                      }
                      return true;
                    }).toList();

                    if (filteredShipments.isEmpty) {
                      if (_searchQuery.isEmpty && _selectedFilter == 0) {
                        return _buildEmptyState();
                      }
                      return _buildNoResultsState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 16,
                        bottom: 120,
                      ),
                      itemCount: filteredShipments.length,
                      itemBuilder: (context, index) {
                        final shipment = filteredShipments[index];
                        final isLast = index == filteredShipments.length - 1;

                        return FastXFadeSlide(
                          animation: FastXStagger.create(
                            controller: _entranceController,
                            start: (0.2 + index * 0.1).clamp(0.0, 0.7),
                            end: (0.5 + index * 0.1).clamp(0.3, 1.0),
                          ),
                          yOffset: 16,
                          child: _TimelineShipmentNode(
                            shipment: shipment,
                            isLast: isLast,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      children: [
        FastXFadeSlide(
          animation: FastXStagger.create(
            controller: _entranceController,
            start: 0.2,
            end: 0.8,
          ),
          yOffset: 24,
          child: const FastXEmptyState(
            title: "Your shipment history is empty.",
            message:
                "Create your first shipment to see it appear in your history.",
            icon: LucideIcons.package,
          ),
        ),
      ],
    );
  }

  Widget _buildNoResultsState() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      children: [
        FastXFadeSlide(
          animation: FastXStagger.create(
            controller: _entranceController,
            start: 0.2,
            end: 0.8,
          ),
          yOffset: 12,
          child: FastXEmptyState(
            title: "No shipments found",
            message: "We couldn't find any shipments matching your search.",
            icon: LucideIcons.packageSearch,
            actionLabel: "Clear filters",
            onAction: () {
              setState(() {
                _searchController.clear();
                _searchFocusNode.unfocus();
                _isSearchExpanded = false;
                _selectedFilter = 0;
              });
              _entranceController.forward(from: 0.0);
            },
          ),
        ),
      ],
    );
  }
}

class _TimelineShipmentNode extends StatefulWidget {
  final Shipment shipment;
  final bool isLast;
  const _TimelineShipmentNode({required this.shipment, required this.isLast});

  @override
  State<_TimelineShipmentNode> createState() => _TimelineShipmentNodeState();
}

class _TimelineShipmentNodeState extends State<_TimelineShipmentNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: FastXMotion.fast,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.985).animate(
      CurvedAnimation(
        parent: _pressController,
        curve: FastXMotion.smoothTransition,
      ),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'delivered':
        return const Color(0xFF00C853);
      case 'in_transit':
        return FastXTheme.accentBlue;
      case 'pending':
        return const Color(0xFFFFAB00);
      case 'cancelled':
        return const Color(0xFFE53935);
      default:
        return FastXTheme.textMuted;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'delivered':
        return "Delivered";
      case 'in_transit':
        return "In Transit";
      case 'pending':
        return "Pending";
      case 'cancelled':
        return "Cancelled";
      default:
        return "Unknown";
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'delivered':
        return LucideIcons.checkCircle2;
      case 'in_transit':
        return LucideIcons.truck;
      case 'pending':
        return LucideIcons.clock;
      case 'cancelled':
        return LucideIcons.xCircle;
      default:
        return LucideIcons.package;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(widget.shipment.status);

    return Stack(
      children: [
        // Timeline Connector Line
        if (!widget.isLast)
          Positioned(
            top: 24,
            bottom: 0,
            left: 5,
            child: Container(width: 2, color: FastXTheme.borderLight),
          ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline Dot
            Container(
              margin: const EdgeInsets.only(top: 8, right: 16),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: statusColor, width: 2),
                color: widget.shipment.status == 'delivered'
                    ? statusColor
                    : FastXTheme.surface,
              ),
            ),

            // Card Content
            Expanded(
              child: GestureDetector(
                onTapDown: (_) => _pressController.forward(),
                onTapUp: (_) {
                  _pressController.reverse();
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      transitionDuration: FastXMotion.standard,
                      reverseTransitionDuration: FastXMotion.standard,
                      pageBuilder: (context, anim, secondaryAnim) =>
                          ShipmentDetailsScreen(shipment: widget.shipment),
                      transitionsBuilder:
                          (context, anim, secondaryAnim, child) {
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
                },
                onTapCancel: () => _pressController.reverse(),
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: FastXTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: FastXTheme.borderLight),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.shipment.id,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getStatusIcon(widget.shipment.status),
                                    size: 12,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _getStatusLabel(widget.shipment.status),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: statusColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Route Visualization
                        Row(
                          children: [
                            Text(
                              widget.shipment.fromCode,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: FastXTheme.textMuted),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: FastXTheme.border,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: FastXTheme.border,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                              ),
                            ),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: FastXTheme.border,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.shipment.toCode,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: FastXTheme.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.shipment.fromCity,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FastXTheme.textMain),
                            ),
                            Text(
                              widget.shipment.toCity,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FastXTheme.textMain),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(height: 1, color: FastXTheme.borderLight),
                        const SizedBox(height: 12),

                        // Footer metadata
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.shipment.date,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: FastXTheme.textMuted),
                            ),
                            const Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: FastXTheme.textMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
