import 'package:get/get.dart';
import 'package:trade_021/app/modules/holdings/controllers/holdings_controller.dart';

class HoldingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HoldingsController>(() => HoldingsController());
  }
}
