import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';
import '../views/market_home_view.dart';
import '../views/search_view.dart';
import '../views/insights_view.dart';
import '../views/sell_view.dart';
import '../views/pricing_view.dart';
import '../widgets/bottom_nav_bar.dart';
import '../controllers/insights_controller.dart';

/// Main scaffold that holds all pages with persistent bottom navigation
class MainScaffold extends StatefulWidget {
  final int initialIndex;

  const MainScaffold({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  String get _currentRoute {
    switch (_currentIndex) {
      case 0:
        return '/home';
      case 1:
        return '/search';
      case 2:
        return '/sell';
      case 3:
        return '/insights';
      default:
        return '/home';
    }
  }

  String get _currentTitle {
    switch (_currentIndex) {
      case 0:
        return 'Marketplace';
      case 1:
        return 'Search';
      case 2:
        return 'Sell Your Harvest';
      case 3:
        return 'Insights';
      default:
        return 'CropIntelligence';
    }
  }

  void _onRouteChanged(String route) {
    int newIndex;
    switch (route) {
      case '/home':
        newIndex = 0;
        break;
      case '/search':
        newIndex = 1;
        break;
      case '/sell':
        newIndex = 2;
        break;
      case '/insights':
        newIndex = 3;
        break;
      default:
        newIndex = 0;
    }
    setState(() {
      _currentIndex = newIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: AppColors.surface,
              elevation: 0,
              titleSpacing: 24,
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuCIjK4GNDS2eTWycQPGTBcpiORbfVhxWG0qAYdhKE1hTHsLFd2GITNbqHXYoaghAqoawyU_ykrmSqp7L1qj4efvRpn1aG6iidqnoNbBDpYBNsiDW8zEtnSYFUHMRlPhD_I8ORA28LE0qyztjEahNzPksSR0Qf4g0lmwkKN0ebYSd0RzQmVOcFpTZADP0ALow0dbRBczmIztbWuDcUTt1aQcWRk5_OmvPICiDexYzUAkbbXDpvs4cGnUh6Vx5xoE9I1tlDfrsWNlCvKu',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _currentTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              actions: [
                if (_currentIndex == 3) // Show pricing button on Insights page
                  IconButton(
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PricingView(),
                        ),
                      );
                    },
                    color: AppColors.primary,
                    tooltip: 'Pricing',
                  ),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ];
        },
        body: IndexedStack(
          index: _currentIndex,
          children: const [
            MarketHomeView(standalone: false),
            SearchView(standalone: false),
            SellView(standalone: false),
            InsightsView(standalone: false),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentRoute: _currentRoute,
        onRouteChanged: _onRouteChanged,
      ),
    );
  }


}
