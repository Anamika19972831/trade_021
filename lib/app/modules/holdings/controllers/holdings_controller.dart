import 'package:get/get.dart';
import 'package:trade_021/app/core/routes/app_routes.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/core/services/portfolio_service.dart';
import 'package:trade_021/app/data/models/order.dart';
import 'package:trade_021/app/modules/holdings/models/holding_row.dart';
import 'package:trade_021/app/modules/trade/models/trade_args.dart';

class HoldingsController extends GetxController {
  final _market = Get.find<MarketService>();
  final _portfolio = Get.find<PortfolioService>();

  final sort = HoldingSort.pnl.obs;

  int get balance => _portfolio.balance.value;

  /// Read inside an Obx: rebuilds when holdings change, the sort changes,
  /// or once per feed tick cycle.
  HoldingsSnapshot get snapshot {
    _market.cycle.value;
    final rows = [
      for (final h in _portfolio.holdings.toList()) HoldingRow(h, _market.ltp(h.symbol)),
    ]..sort(_compare);
    final invested = rows.fold<int>(0, (a, r) => a + r.holding.invested);
    final value = rows.fold<int>(0, (a, r) => a + r.value);
    return HoldingsSnapshot(rows, invested, value);
  }

  int _compare(HoldingRow a, HoldingRow b) {
    final c = switch (sort.value) {
      HoldingSort.pnl => b.pnl.compareTo(a.pnl),
      HoldingSort.value => b.value.compareTo(a.value),
      HoldingSort.symbol => a.holding.symbol.compareTo(b.holding.symbol),
    };
    return c != 0 ? c : a.holding.symbol.compareTo(b.holding.symbol);
  }

  void setSort(HoldingSort s) => sort.value = s;

  void openTicket(String symbol) => Get.toNamed(AppRoutes.trade,
      arguments: TradeArgs(symbol: symbol, side: Side.sell));
}
