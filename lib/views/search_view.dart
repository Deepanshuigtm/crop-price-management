import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/bottom_nav_bar.dart';

/// Search & Filter View - Marketplace Explorer
class SearchView extends StatefulWidget {
  final bool standalone;
  
  const SearchView({super.key, this.standalone = true});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  String selectedCropType = 'Grains';
  String selectedRadius = '50km';
  String selectedSort = 'Highest Yield';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Main Content
          CustomScrollView(
            slivers: [
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        const Text(
                          'Marketplace Explorer',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            height: 1.2,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Precision search across verified regional crop yields and future harvest contracts.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Search Bar
                        Container(
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.onSurface.withValues(alpha: 0.06),
                                blurRadius: 32,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search wheat, soybean, organic corn...',
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppColors.outline,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),

                        // Filters and Results
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth > 768) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 320,
                                    child: _buildFilters(),
                                  ),
                                  const SizedBox(width: 32),
                                  Expanded(
                                    child: _buildResults(),
                                  ),
                                ],
                              );
                            } else {
                              return Column(
                                children: [
                                  _buildFilters(),
                                  const SizedBox(height: 32),
                                  _buildResults(),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Bottom Navigation Bar (only in standalone mode)
          if (widget.standalone)
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AppBottomNavBar(currentRoute: '/search'),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'FILTER PARAMETERS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurfaceVariant,
                letterSpacing: 1.5,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Clear All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Crop Type Filter
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Crop Type',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Icon(Icons.expand_less, size: 20),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChip('Grains', isSelected: true),
                  _buildChip('Legumes'),
                  _buildChip('Oilseeds'),
                  _buildChip('Fruits'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Price Range Filter
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Price Range (\$/ton)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Icon(Icons.expand_less, size: 20),
                ],
              ),
              const SizedBox(height: 24),
              // Price Range Slider
              Stack(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Positioned(
                    left: 60,
                    right: 120,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 56,
                    top: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 116,
                    top: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$240',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '\$850',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Location Radius Filter
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Location Radius',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Icon(Icons.expand_less, size: 20),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildRadiusButton('10km')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildRadiusButton('50km', isSelected: true)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildRadiusButton('100km')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildRadiusButton('500km')),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Currently filtering: Midwest Region, US',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quality Grade Filter
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Quality Grade',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              Icon(Icons.expand_more, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Apply Filters Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.tune, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String label, {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.secondaryContainer
            : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppColors.onSecondaryContainer
              : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildRadiusButton(String label, {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? AppColors.onPrimary
                : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Top Results (142)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
            Row(
              children: [
                Text(
                  'Sort by:',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: selectedSort,
                  underline: const SizedBox(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Highest Yield',
                      child: Text('Highest Yield'),
                    ),
                    DropdownMenuItem(
                      value: 'Lowest Price',
                      child: Text('Lowest Price'),
                    ),
                    DropdownMenuItem(
                      value: 'Closest Location',
                      child: Text('Closest Location'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedSort = value!;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Results Grid
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: constraints.maxWidth > 600 ? 2 : 1,
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
              childAspectRatio: 1.1,
              children: [
                _buildCropCard(
                  'Hard Red Winter Wheat',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuBtUR3Lhah5AMJOFT68EPCYdbX66smDq7m6PZL1mTbva6kwO7cDxAtdXVYtPBWyB6QSZh3fh-a44AaR0tO56ke1x0A3nhBSwiQkvRtpFT_mo1oIsV8cNuJjRXYYTL31xiUZog0jHJwR6tnZrk29LYlzxBI7XR8nkFE5AHPgIJFrfksd_FuEpDey_GLixHwXXLNq66CfZFBy7DfErsOAZdjHgRTVbOJCTVWA79Xzxio3DqTwRpC-tAri-4_wxTh3ywVgaXvcLOvupo31',
                  '\$285',
                  '500 Tons',
                  '12km away',
                  'Grade A++',
                ),
                _buildCropCard(
                  'Organic Yellow Soybeans',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuCaf4rkUTXSKO5c3uqno8-AFdr2suWqblnb8H6ArIQcV88Y-xXB6LhKayOEsuUd3WbjH8JKi2S3xyMa-KJvDcAm2BC9nYEW6hm1pfbcqkoDOvR4N3LGiB4-a9g5DVPCySf6v-j75GoP7xme4MfzNK9XVhCMhHEX7JJkecRQwDLlJIgnvcUVV8br-jx0GP5KkMNkPNFpegs6esgfC8r-RfmAv7PybDaZvcOYyenyf1utfKunIim_5pEKjNedqe4Iah_CgllFu1i7cmnt',
                  '\$412',
                  '120 Tons',
                  '48km away',
                  'Grade A',
                ),
                _buildCropCard(
                  'High-Starch Yellow Corn',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDp_ycNKY2CVYKEZn1rUoo10LyW1EqL6fA9yzyxX7uZHIwknxDbxJSlEcIYL-T2esvkMLGvUiFOXo60dSJRplMAhyX6QIJC2YdQOhD7T6I06NQcO3kv2Pgc81eDiBlJPtw8couq-UFp7PnqTn0YFz4poryzAxlIxHFk84wdCmaPVrN8Vx0LyT9EOwtIc6OO28lgBrRjrxtR1vi6CiVRLU0DSogJY3-6WDk3wfadlcO5EabCX7qcTVlVbATi2VZKX1sU8RIwBoMcKf6a',
                  '\$195',
                  '2.5k Tons',
                  '82km away',
                  'Grade B+',
                ),
                _buildCropCard(
                  'Black Oil Sunflowers',
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuC5MoernYt5o6wuIG7OfyMcWGOH2t7rPF5-bgVYJvKe5OAz3VyxRzv-twUoKo1AjeAV9IPHbsnlSyHOtoeTqFHlDGROBZJNCuU-iD6dIlVcQjSK7nBoPfLDfDo1LFV7Ot8zbkwiP9UTmHdSdh6bUaLXO7pnX0p6eoUX1RniRdquo1vflD5p6iTB8Bebairzj5K_PP0Ch__4bphqN3TavifZEeVMcgsge8P72A88qMehnonzsAVCrj6btFZ1jULq1v4IhSiP1rdc0q0P',
                  '\$550',
                  '45 Tons',
                  '105km away',
                  'Grade A',
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildCropCard(
    String title,
    String imageUrl,
    String price,
    String quantity,
    String distance,
    String grade,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    color: AppColors.surfaceContainer,
                    child: const Icon(Icons.image, size: 64),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    grade,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSecondary,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          price,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                          ),
                        ),
                        Text(
                          '/t',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.scale,
                      size: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      quantity,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.social_distance,
                      size: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      distance,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceContainer,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'View Contract',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
