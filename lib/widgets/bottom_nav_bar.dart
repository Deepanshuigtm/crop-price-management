import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Shared Bottom Navigation Bar Widget
/// Sticks to bottom across all pages with route-aware active states
class AppBottomNavBar extends StatelessWidget {
  final String currentRoute;
  final Function(String)? onRouteChanged;

  const AppBottomNavBar({
    super.key,
    required this.currentRoute,
    this.onRouteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(12),
          bottom: Radius.circular(12),
        ),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItemHighlight(
            context,
            Icons.home_outlined,
            'Home',
            '/home',
          ),
          _buildNavItemHighlight(
            context,
            Icons.search,
            'Search',
            '/search',
          ),
          _buildNavItemHighlight(
            context,
            Icons.add_circle_outline,
            'Sell',
            '/sell',
          ),
          _buildNavItemHighlight(
            context,
            Icons.trending_up,
            'Insights',
            '/insights',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItemHighlight(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    final isActive = currentRoute == route;

    return GestureDetector(
      onTap: () {
        if (currentRoute != route) {
          if (onRouteChanged != null) {
            // Use callback if provided (for IndexedStack pattern)
            onRouteChanged!(route);
          } else {
            // Otherwise use Navigator (for route-based pattern)
            Navigator.pushReplacementNamed(context, route);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.secondaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.secondary : AppColors.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isActive ? AppColors.secondary : AppColors.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
