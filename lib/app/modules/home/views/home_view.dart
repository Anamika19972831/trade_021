import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/modules/holdings/views/holdings_view.dart';
import 'package:trade_021/app/modules/home/controllers/home_controller.dart';
import 'package:trade_021/app/modules/market/views/market_view.dart';
import 'package:trade_021/app/modules/orders/views/orders_view.dart';
import 'package:trade_021/app/modules/watchlist/views/watchlist_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.tabIndex.value,
          children: const [
            MarketView(),
            WatchlistView(),
            HoldingsView(),
            OrdersView(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.tabIndex.value,
          onDestinationSelected: controller.changeTab,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.candlestick_chart_outlined), selectedIcon: Icon(Icons.candlestick_chart), label: AppStrings.market),
            NavigationDestination(icon: Icon(Icons.bookmarks_outlined), selectedIcon: Icon(Icons.bookmarks), label: AppStrings.watchlist),
            NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: AppStrings.holdings),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: AppStrings.orders),
          ],
        ),
      ),
    );
  }
}
