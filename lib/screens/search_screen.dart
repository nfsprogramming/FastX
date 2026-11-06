import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../core/motion/fastx_motion.dart';
import '../data.dart'; // For mockShipments
import '../tracking_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isSearching = false;
  Shipment? _searchResult;
  bool _hasSearched = false;
  bool _isError = false;
  String _searchQuery = '';

  late AnimationController _entranceController;

  // Mock recent searches
  final List<String> _recentSearches = ["FX28491", "FX19382"];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _searchController.addListener(() {
      if (_searchQuery != _searchController.text) {
        setState(() {
          _searchQuery = _searchController.text;
          _hasSearched = false;
          _searchResult = null;
          _isError = false;
        });
      }
    });

    // Animate in
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _entranceController.forward();
    });

    // Auto-focus after entrance
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;

    _searchFocusNode.unfocus();
    _searchController.text = query.trim();

    setState(() {
      _isSearching = true;
      _hasSearched = false;
      _searchResult = null;
      _isError = false;
    });

    // Simulate network delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      final q = query.trim().toLowerCase();
      try {
        final result = mockShipments.firstWhere((s) => s.id.toLowerCase() == q);
        setState(() {
          _searchResult = result;
          _isSearching = false;
          _hasSearched = true;

          if (!_recentSearches.contains(query.trim())) {
            _recentSearches.insert(0, query.trim());
          }
        });
      } catch (e) {
        setState(() {
          _isError = true;
          _isSearching = false;
          _hasSearched = true;
        });
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.requestFocus();
  }

  void _navigateToTracking(Shipment shipment) {
    Navigator.of(context)
        .push(FastXPageTransition(page: TrackingScreen(shipment: shipment)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: FastXTheme.textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FastXFadeSlide(
                    animation: FastXStagger.create(
                      controller: _entranceController,
                      start: 0.0,
                      end: 0.5,
                    ),
                    yOffset: 10,
                    child: Text(
                      "Find a shipment",
                      style: Theme.of(context).textTheme.displaySmall
                          ?.copyWith(height: 1.1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FastXFadeSlide(
                    animation: FastXStagger.create(
                      controller: _entranceController,
                      start: 0.1,
                      end: 0.6,
                    ),
                    yOffset: 10,
                    child: Text(
                      "Track anything in seconds.",
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: FastXTheme.textMuted),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Search Field
                  FastXFadeSlide(
                    animation: FastXStagger.create(
                      controller: _entranceController,
                      start: 0.2,
                      end: 0.7,
                    ),
                    yOffset: 10,
                    child: AnimatedBuilder(
                      animation: _searchFocusNode,
                      builder: (context, _) => AnimatedContainer(
                        duration: FastXMotion.standard,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: FastXTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _searchFocusNode.hasFocus
                                ? FastXTheme.accentBlue
                                : FastXTheme.borderLight,
                            width: _searchFocusNode.hasFocus ? 2 : 1,
                          ),
                          boxShadow: _searchFocusNode.hasFocus
                              ? [
                                  BoxShadow(
                                    color: FastXTheme.accentBlue.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : [],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.search,
                              color: FastXTheme.textMuted,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                style: Theme.of(context).textTheme.titleMedium,
                                textInputAction: TextInputAction.search,
                                onSubmitted: _performSearch,
                                decoration: InputDecoration(
                                  hintText: "Enter tracking number",
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: FastXTheme.textMuted),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_searchQuery.isNotEmpty && !_isSearching)
                              FastXPressAnimation(
                                onTap: _clearSearch,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: FastXTheme.canvas,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    LucideIcons.x,
                                    size: 16,
                                    color: FastXTheme.textMain,
                                  ),
                                ),
                              ),
                            if (_isSearching)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: FastXTheme.accentBlue,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: AnimatedSwitcher(
                duration: FastXMotion.standard,
                child: _buildBodyContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isSearching) {
      return const SizedBox.shrink(); // Loader is in the search bar
    }

    if (_hasSearched) {
      if (_isError) {
        return _buildErrorState();
      }
      if (_searchResult != null) {
        return _buildSearchResult();
      }
    }

    return _buildRecentSearches();
  }

  Widget _buildRecentSearches() {
    if (_recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FastXTheme.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.packageSearch,
                size: 48,
                color: FastXTheme.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Ready when you are",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              "Enter a tracking number to begin.",
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: FastXTheme.textMuted),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            "Recent",
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: FastXTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _recentSearches.length,
              itemBuilder: (context, index) {
                final query = _recentSearches[index];
                return FastXFadeSlide(
                  animation: FastXStagger.create(
                    controller: _entranceController,
                    start: 0.3 + (index * 0.05),
                    end: 0.8 + (index * 0.05),
                  ),
                  yOffset: 10,
                  child: FastXPressAnimation(
                    onTap: () => _performSearch(query),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: FastXTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: FastXTheme.borderLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.history,
                            size: 20,
                            color: FastXTheme.textMuted,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              query,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Icon(
                            LucideIcons.chevronRight,
                            size: 20,
                            color: FastXTheme.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResult() {
    final shipment = _searchResult!;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Result",
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: FastXTheme.textMuted),
          ),
          const SizedBox(height: 16),
          FastXPressAnimation(
            onTap: () => _navigateToTracking(shipment),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FastXTheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: FastXTheme.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        shipment.id,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: FastXTheme.accentBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          shipment.status.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: FastXTheme.accentBlue,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shipment.origin,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Origin",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FastXTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Icon(
                          LucideIcons.arrowRight,
                          color: FastXTheme.border,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              shipment.destination,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Destination",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FastXTheme.textMuted),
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
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: FastXTheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.searchX,
              size: 40,
              color: FastXTheme.error,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "No shipment found",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            "Check the tracking number and try again.",
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: FastXTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
