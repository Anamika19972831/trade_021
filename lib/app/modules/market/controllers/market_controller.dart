import 'package:get/get.dart';
import 'package:trade_021/app/core/routes/app_routes.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/modules/trade/models/trade_args.dart';

class MarketController extends GetxController {
  final _market = Get.find<MarketService>();

  RxDouble get ticksPerSecond => _market.ticksPerSecond;

  void setRate(double rate) => _market.setRate(rate);

  void openTicket(String symbol) =>
      Get.toNamed(AppRoutes.trade, arguments: TradeArgs(symbol: symbol));
}
