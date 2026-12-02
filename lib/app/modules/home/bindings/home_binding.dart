import 'package:get/get.dart';
import 'package:trade_021/app/modules/holdings/bindings/holdings_binding.dart';
import 'package:trade_021/app/modules/home/controllers/home_controller.dart';
import 'package:trade_021/app/modules/market/bindings/market_binding.dart';
import 'package:trade_021/app/modules/orders/bindings/orders_binding.dart';
import 'package:trade_021/app/modules/watchlist/bindings/watchlist_binding.dart';

/// The home route hosts four tabs, so its binding registers every tab's
/// controller by delegating to that module's own binding.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    MarketBinding().dependencies();
    WatchlistBinding().dependencies();
    HoldingsBinding().dependencies();
    OrdersBinding().dependencies();
  }
}
