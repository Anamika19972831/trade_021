import 'package:get/get.dart';
import 'package:trade_021/app/modules/market/controllers/market_controller.dart';

class MarketBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MarketController>(() => MarketController());
  }
}
