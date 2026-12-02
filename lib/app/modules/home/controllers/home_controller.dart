import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/services/market_service.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final _market = Get.find<MarketService>();

  final tabIndex = 0.obs;

  void changeTab(int i) => tabIndex.value = i;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // Pause the mock exchange in the background, resume on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _market.start();
    } else if (state == AppLifecycleState.paused) {
      _market.stop();
    }
  }
}
