import 'package:trade_021/app/data/models/order.dart';

/// Arguments passed to the trade route: `Get.toNamed(AppRoutes.trade, arguments: TradeArgs(...))`.
class TradeArgs {
  const TradeArgs({required this.symbol, this.side = Side.buy});
  final String symbol;
  final Side side;
}
