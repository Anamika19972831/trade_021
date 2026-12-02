import 'package:get/get.dart';
import 'package:trade_021/app/modules/trade/controllers/trade_controller.dart';

class TradeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TradeController>(() => TradeController());
  }
}
