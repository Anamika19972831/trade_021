import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/routes/app_routes.dart';
import 'package:trade_021/app/core/services/market_service.dart';
import 'package:trade_021/app/core/services/portfolio_service.dart';
import 'package:trade_021/app/core/utils/validators.dart';
import 'package:trade_021/app/data/models/order.dart';
import 'package:trade_021/app/data/models/quote.dart';
import 'package:trade_021/app/modules/trade/models/trade_args.dart';

class TradeController extends GetxController {
  final _market = Get.find<MarketService>();
  final portfolio = Get.find<PortfolioService>();

  late final String symbol;
  final side = Side.buy.obs;
  final qtyText = ''.obs;
  final submitted = false.obs;
  final busy = false.obs;
  final submitError = RxnString();

  // Not disposed explicitly: the route is replaced by the confirmation screen
  // while the field is still animating out, and it holds no resources.
  final qtyField = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as TradeArgs;
    symbol = args.symbol;
    side.value = args.side;
    qtyField.addListener(() {
      if (qtyText.value != qtyField.text) {
        qtyText.value = qtyField.text;
        submitError.value = null;
      }
    });
  }

  /// Live LTP; read it inside an Obx and the screen updates on every tick.
  Rx<Quote> get quote => _market.quote(symbol);

  ({int? qty, String? error}) get parsed => parseQty(qtyText.value);

  /// Quantity error first, then balance / holdings check against the live LTP.
  String? get error {
    final p = parsed;
    return p.error ?? portfolio.validate(side.value, symbol, p.qty!, quote.value.ltp);
  }

  /// Projected order value (paise) at the current LTP.
  int? get orderValue {
    final qty = parsed.qty;
    return qty == null ? null : qty * quote.value.ltp;
  }

  /// Errors show once the user has typed something or tried to submit.
  String? get visibleError {
    final show = qtyText.value.isNotEmpty || submitted.value;
    return show ? (error ?? submitError.value) : submitError.value;
  }

  bool get canSubmit => error == null && !busy.value;

  void setSide(Side s) {
    side.value = s;
    submitError.value = null;
  }

  void submit() {
    if (busy.value) return;
    submitted.value = true;
    final qty = parsed.qty;
    if (qty == null) return;

    busy.value = true;
    submitError.value = null;
    try {
      // Price is read at the moment of submission, not from the last build.
      final order = portfolio.place(
        symbol: symbol,
        side: side.value,
        qty: qty,
        ltp: _market.ltp(symbol),
      );
      Get.offNamed(AppRoutes.confirmation, arguments: order);
    } on OrderException catch (e) {
      busy.value = false;
      submitError.value = e.message;
    }
  }
}
