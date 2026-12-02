import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'package:trade_021/app/data/models/quote.dart';
import 'package:trade_021/app/data/models/stock.dart';

/// Mock exchange. The single source of price data for the whole app.
///
/// * Each stock has its own [Rx] quote, so a widget bound to one symbol
///   rebuilds only when that symbol ticks.
/// * [cycle] increments once after every tick cycle, for views that need a
///   consistent snapshot of all prices (holdings sort order + totals).
class MarketService extends GetxService {
  MarketService({double rate = 2, Random? random})
      : ticksPerSecond = rate.obs,
        _rng = random ?? Random();

  static const tickSize = 5; // paise (₹0.05)

  final Random _rng;
  Timer? _timer;

  /// Debug setting: tick cycles per second (each stock ticks in ~75% of them).
  final RxDouble ticksPerSecond;
  final RxInt cycle = 0.obs;

  final Map<String, Rx<Quote>> _quotes = {
    for (final s in stocks)
      s.symbol: Quote(symbol: s.symbol, ltp: s.startPaise, prevClose: s.startPaise).obs,
  };

  Rx<Quote> quote(String symbol) => _quotes[symbol]!;
  int ltp(String symbol) => _quotes[symbol]!.value.ltp;

  void setRate(double rate) {
    ticksPerSecond.value = rate;
    if (_timer != null) start();
  }

  void start() {
    _timer?.cancel();
    final ms = (1000 / ticksPerSecond.value).round().clamp(10, 5000).toInt();
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }

  void _tick() {
    for (final rx in _quotes.values) {
      if (_rng.nextDouble() < 0.25) continue; // not every stock ticks every cycle
      final cur = rx.value;
      // Triangular random move of up to ±0.15%, snapped to the tick size.
      final pct = (_rng.nextDouble() + _rng.nextDouble() - 1) * 0.0015;
      var move = (cur.ltp * pct / tickSize).round() * tickSize;
      if (move == 0) move = _rng.nextBool() ? tickSize : -tickSize;
      // Circuit limit: stay within ±20% of the previous close.
      final lo = (cur.prevClose * 0.8).round();
      final hi = (cur.prevClose * 1.2).round();
      final next = max(lo, min(hi, cur.ltp + move));
      if (next == cur.ltp) continue;
      rx.value = Quote(
        symbol: cur.symbol,
        ltp: next,
        prevClose: cur.prevClose,
        dir: next > cur.ltp ? 1 : -1,
      );
    }
    cycle.value++;
  }
}
