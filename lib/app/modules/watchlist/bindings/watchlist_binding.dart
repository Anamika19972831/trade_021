import 'package:get/get.dart';
import 'package:trade_021/app/modules/watchlist/controllers/watchlist_controller.dart';

class WatchlistBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WatchlistController>(() => WatchlistController());
  }
}
