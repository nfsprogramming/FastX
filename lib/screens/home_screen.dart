import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../data.dart';
import 'create_shipment_screen.dart';
import '../tracking_screen.dart';
import 'shipment_details_screen.dart';
import '../core/motion/fastx_motion.dart';
import '../core/widgets/fastx_error_state.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: FastXMotion.emphasis,
    );

    Future.delayed(const Duration(milliseconds: 100), () {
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

  Widget _buildAnimatedSection({
    required Widget child,
    required double start,
    required double end,
  }) {
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: FastXMotion.smoothTransition),
    );
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 16 * (1.0 - animation.value)),
            child: child,
          );
        },
        child: child,
      ),
    );
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 1500));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      body: SafeArea(
        child: RefreshIndicator(
          color: FastXTheme.accentBlue,
          backgroundColor: FastXTheme.surface,
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAnimatedSection(
                  child: _buildHeader(context),
                  start: 0.0,
                  end: 0.3,
                ),
                const SizedBox(height: 32),
                _buildAnimatedSection(
                  child: const OffersCarousel(),
                  start: 0.05,
                  end: 0.4,
                ),
                const SizedBox(height: 32),
                _buildAnimatedSection(
                  child: const TrackingHero(),
                  start: 0.1,
                  end: 0.5,
                ),
                const SizedBox(height: 40),
                if (mockShipments.isNotEmpty)
                  _buildAnimatedSection(
                    child: _buildActiveShipment(context),
                    start: 0.3,
                    end: 0.7,
                  ),
                const SizedBox(height: 48),
                _buildAnimatedSection(
                  child: _buildRecentShipments(context),
                  start: 0.5,
                  end: 0.9,
                ),
                const SizedBox(height: 48),
                _buildAnimatedSection(
                  child: _buildQuickActions(context),
                  start: 0.6,
                  end: 1.0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Good morning,",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                "Where's your\npackage?",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: FastXTheme.border, width: 1.5),
              ),
              child: const CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  'https://i.pravatar.cc/150?img=33',
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: FastXTheme.accentBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: FastXTheme.canvas, width: 2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActiveShipment(BuildContext context) {
    final activeShipment = mockShipments.firstWhere(
      (s) => s.status == 'In Transit',
      orElse: () => mockShipments.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: FastXTheme.ink,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "LIVE NOW",
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: FastXTheme.surface, fontSize: 10),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              activeShipment.id,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 16),
        FastXPressAnimation(
          onTap: () {
            Navigator.of(context).push(
              FastXPageTransition(
                page: TrackingScreen(shipment: activeShipment),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: FastXTheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: FastXTheme.borderLight),
              boxShadow: [
                BoxShadow(
                  color: FastXTheme.ink.withValues(alpha: 0.02),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      activeShipment.origin,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      activeShipment.destination,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LiveRouteStrip(shipment: activeShipment),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "In Transit",
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: FastXTheme.accentBlue),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "ETA ${activeShipment.eta}",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: FastXTheme.canvas,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Text(
                            "Track",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            LucideIcons.arrowRight,
                            size: 16,
                            color: FastXTheme.ink,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentShipments(BuildContext context) {
    if (mockShipments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Recent", style: Theme.of(context).textTheme.titleMedium),
            TextButton(
              onPressed: () {},
              child: Text(
                "See all",
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: FastXTheme.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: mockShipments.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _RecentShipmentCard(shipment: mockShipments[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _QuickAction(
          icon: LucideIcons.packageSearch,
          label: "Track",
          onTap: () {
            Navigator.of(context)
                .push(FastXPageTransition(page: const SearchScreen()));
          },
        ),
        _QuickAction(
          icon: LucideIcons.plus,
          label: "Create",
          onTap: () {
            Navigator.of(context)
                .push(FastXPageTransition(page: const CreateShipmentScreen()));
          },
        ),
        _QuickAction(icon: LucideIcons.history, label: "History", onTap: () {}),
        _QuickAction(icon: LucideIcons.bell, label: "Alerts", onTap: () {}),
      ],
    );
  }
}

class _LiveRouteStrip extends StatefulWidget {
  final Shipment shipment;
  const _LiveRouteStrip({required this.shipment});

  @override
  State<_LiveRouteStrip> createState() => _LiveRouteStripState();
}

class _LiveRouteStripState extends State<_LiveRouteStrip>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReducedMotion = MediaQuery.of(context).disableAnimations;
    return RepaintBoundary(
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: FastXTheme.border,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Container(height: 2, color: FastXTheme.borderLight),
                    if (widget.shipment.status == 'In Transit')
                      Container(
                        height: 2,
                        width: constraints.maxWidth * 0.6,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              FastXTheme.borderLight,
                              FastXTheme.accentBlue,
                            ],
                          ),
                        ),
                      ),
                    if (widget.shipment.status == 'In Transit' &&
                        !isReducedMotion)
                      Positioned(
                        left: constraints.maxWidth * 0.6 - 16,
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_pulseController.value * 0.05),
                              child: child,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: FastXTheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: FastXTheme.accentBlue),
                            ),
                            child: const Text(
                              "F+X",
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: FastXTheme.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Container(width: 8, height: 8, decoration: BoxDecoration()),
        ],
      ),
    );
  }
}

class _RecentShipmentCard extends StatelessWidget {
  final Shipment shipment;
  const _RecentShipmentCard({required this.shipment});

  @override
  Widget build(BuildContext context) {
    return FastXPressAnimation(
      onTap: () {
        Navigator.of(context).push(
          FastXPageTransition(page: ShipmentDetailsScreen(shipment: shipment)),
        );
      },
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: FastXTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FastXTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(shipment.id, style: Theme.of(context).textTheme.labelSmall),
            const Spacer(),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: FastXTheme.border,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(height: 1, color: FastXTheme.borderLight),
                ),
                const Text(
                  " F+X ",
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: FastXTheme.textMuted,
                  ),
                ),
                Expanded(
                  child: Container(height: 1, color: FastXTheme.borderLight),
                ),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: shipment.status == 'Delivered'
                        ? FastXTheme.accentBlue
                        : FastXTheme.border,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              shipment.status,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: shipment.status == 'In Transit'
                    ? FastXTheme.accentBlue
                    : FastXTheme.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "→ ${shipment.destination}",
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: 1.0 - (_controller.value * 0.05),
          child: child,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FastXTheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: FastXTheme.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: FastXTheme.ink.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(widget.icon, size: 24, color: FastXTheme.ink),
            ),
            const SizedBox(height: 8),
            Text(widget.label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class TrackingHero extends StatefulWidget {
  const TrackingHero({super.key});

  @override
  State<TrackingHero> createState() => _TrackingHeroState();
}

class _TrackingHeroState extends State<TrackingHero>
    with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  bool _isFocused = false;
  bool _isTracking = false;

  late AnimationController _focusAnimController;
  late Animation<double> _focusAnimation;

  @override
  void initState() {
    super.initState();
    _focusAnimController = AnimationController(
      vsync: this,
      duration: FastXMotion.standard,
    );
    _focusAnimation = CurvedAnimation(
      parent: _focusAnimController,
      curve: FastXMotion.smoothTransition,
    );

    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
        if (_isFocused) {
          _focusAnimController.forward();
        } else {
          _focusAnimController.reverse();
        }
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    _focusAnimController.dispose();
    super.dispose();
  }

  Shipment? _searchResult;
  bool _hasError = false;

  void _startTracking() {
    if (_controller.text.isEmpty) return;
    _focusNode.unfocus();
    setState(() {
      _isTracking = true;
      _searchResult = null;
      _hasError = false;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final query = _controller.text.trim().toLowerCase();
      try {
        final result = mockShipments.firstWhere(
          (s) => s.id.toLowerCase() == query,
        );
        setState(() {
          _searchResult = result;
          _isTracking = false;
        });
        Navigator.of(context)
            .push(FastXPageTransition(page: TrackingScreen(shipment: result)));
      } catch (e) {
        setState(() {
          _hasError = true;
          _isTracking = false;
        });
      }
    });
  }

  void _clearSearch() {
    _controller.clear();
    _focusNode.unfocus();
    setState(() {
      _searchResult = null;
      _hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: _focusAnimation,
            builder: (context, child) {
              final elevation = _focusAnimation.value * 8.0;
              final borderColor = Color.lerp(
                FastXTheme.borderLight,
                FastXTheme.accentBlue,
                _focusAnimation.value,
              )!;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: FastXTheme.surface,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: borderColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: FastXTheme.accentBlue.withValues(
                        alpha: _focusAnimation.value * 0.1,
                      ),
                      blurRadius: 16,
                      offset: Offset(0, elevation),
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: Theme.of(context).textTheme.titleMedium,
                    readOnly: true,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).push(FastXPageTransition(page: const SearchScreen()));
                    },
                    decoration: InputDecoration(
                      filled: false,
                      hintText: "Enter tracking number",
                      hintStyle: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: FastXTheme.textMuted),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (val) {
                      if (_hasError || _searchResult != null) {
                        setState(() {
                          _hasError = false;
                          _searchResult = null;
                        });
                      }
                    },
                    onSubmitted: (_) => _startTracking(),
                  ),
                ),
                FastXPressAnimation(
                  onTap: _startTracking,
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: FastXTheme.accentBlue,
                      shape: BoxShape.circle,
                    ),
                    child: _isTracking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: FastXTheme.ink,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            LucideIcons.arrowRight,
                            size: 20,
                            color: FastXTheme.ink,
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (_hasError)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FastXErrorState(
                title: "Not found",
                message: "Check the number and try again.",
                onRetry: _clearSearch,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
              child: Row(
                children: [
                  const Text(
                    "Origin",
                    style: TextStyle(fontSize: 10, color: FastXTheme.textMuted),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: FastXTheme.border,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _focusAnimation,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.centerLeft,
                          clipBehavior: Clip.none,
                          children: [
                            Container(height: 1, color: FastXTheme.borderLight),
                            Positioned(
                              left:
                                  MediaQuery.of(context).size.width * 0.15 +
                                  (_focusAnimation.value * 20),
                              child: child!,
                            ),
                          ],
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FastXTheme.canvas,
                          border: Border.all(color: FastXTheme.borderLight),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "F+X",
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: FastXTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: FastXTheme.border,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Dest",
                    style: TextStyle(fontSize: 10, color: FastXTheme.textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class OffersCarousel extends StatefulWidget {
  const OffersCarousel({super.key});

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

class _OffersCarouselState extends State<OffersCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  final List<Map<String, dynamic>> _offers = [
    {
      'title': 'Express Worldwide',
      'subtitle': '50% off your first international shipment.',
      'color': FastXTheme.accentBlue,
      'icon': LucideIcons.globe,
    },
    {
      'title': 'Premium Packaging',
      'subtitle': 'Free premium boxes for bulk orders.',
      'color': FastXTheme.ink,
      'icon': LucideIcons.packageOpen,
    },
    {
      'title': 'Same Day Delivery',
      'subtitle': 'Now available in 50+ new cities.',
      'color': const Color(0xFF10B981),
      'icon': LucideIcons.zap,
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        if (_currentPage < _offers.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }
        _pageController.animateToPage(
          _currentPage,
          duration: FastXMotion.standard,
          curve: FastXMotion.smoothTransition,
        );
        _startAutoPlay();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        itemCount: _offers.length,
        itemBuilder: (context, index) {
          final offer = _offers[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: offer['color'] as Color,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (offer['color'] as Color).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        offer['title'] as String,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        offer['subtitle'] as String,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  offer['icon'] as IconData,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
