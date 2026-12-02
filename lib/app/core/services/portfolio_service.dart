import 'dart:async';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_config.dart';
import 'package:trade_021/app/core/services/storage_service.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/data/models/holding.dart';
import 'package:trade_021/app/data/models/order.dart';

class OrderException implements Exception {
  OrderException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Wallet, holdings and order history. Shared by Holdings, Orders and the
/// Buy/Sell ticket. Persisted to Hive on every change.
class PortfolioService extends GetxService {
  PortfolioService({StorageService? storage})
      : _storage = storage ?? Get.find<StorageService>() {
    balance.value = _storage.read<int>('balance', (j) => j as int) ?? startingBalancePaise;
    holdings.assignAll(_storage.read<List<Holding>>(
            'holdings', (j) => (j as List).map(Holding.fromJson).toList()) ??
        []);
    orders.assignAll(_storage.read<List<Order>>(
            'orders', (j) => (j as List).map(Order.fromJson).toList()) ??
        []);
  }

  final StorageService _storage;

  final balance = 0.obs; // paise
  final holdings = <Holding>[].obs;
  final orders = <Order>[].obs; // newest first

  Holding? holdingOf(String symbol) {
    for (final h in holdings) {
      if (h.symbol == symbol) return h;
    }
    return null;
  }

  int heldQty(String symbol) => holdingOf(symbol)?.qty ?? 0;

  /// Returns an error message, or null when the order is allowed.
  String? validate(Side side, String symbol, int qty, int ltp) {
    if (side == Side.buy) {
      final cost = qty * ltp;
      if (cost > balance.value) {
        return 'Insufficient balance. Order needs ${formatPaise(cost)}, '
            'you have ${formatPaise(balance.value)}';
      }
    } else {
      final held = heldQty(symbol);
      if (qty > held) {
        return held == 0
            ? 'You do not hold any $symbol'
            : 'You hold only $held share${held == 1 ? '' : 's'} of $symbol';
      }
    }
    return null;
  }

  /// Executes a market order at [ltp] (the price at the moment of submission).
  Order place({
    required String symbol,
    required Side side,
    required int qty,
    required int ltp,
  }) {
    final error = qty <= 0 ? 'Quantity must be at least 1' : validate(side, symbol, qty, ltp);
    if (error != null) throw OrderException(error);

    final value = qty * ltp;
    final existing = holdingOf(symbol);

    if (side == Side.buy) {
      balance.value -= value;
      _upsert(Holding(
        symbol: symbol,
        qty: (existing?.qty ?? 0) + qty,
        invested: (existing?.invested ?? 0) + value,
      ));
    } else {
      balance.value += value;
      final left = existing!.qty - qty;
      if (left == 0) {
        holdings.removeWhere((h) => h.symbol == symbol);
      } else {
        // Cost basis shrinks proportionally; the average price is unchanged.
        _upsert(Holding(
          symbol: symbol,
          qty: left,
          invested: (existing.invested * left / existing.qty).round(),
        ));
      }
    }

    final order = Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      qty: qty,
      price: ltp,
      time: DateTime.now(),
    );
    orders.insert(0, order);
    _save();
    return order;
  }

  void _upsert(Holding h) {
    final i = holdings.indexWhere((x) => x.symbol == h.symbol);
    if (i >= 0) {
      holdings[i] = h;
    } else {
      holdings.add(h);
    }
  }

  void _save() {
    unawaited(_storage.write('balance', balance.value));
    unawaited(_storage.write('holdings', holdings.map((h) => h.toJson()).toList()));
    unawaited(_storage.write('orders', orders.map((o) => o.toJson()).toList()));
  }
}
