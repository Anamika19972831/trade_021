import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trade_021/app/core/services/portfolio_service.dart';
import 'package:trade_021/app/core/services/storage_service.dart';
import 'package:trade_021/app/core/utils/formatters.dart';
import 'package:trade_021/app/core/utils/validators.dart';
import 'package:trade_021/app/data/models/order.dart';

void main() {
  late Box<dynamic> box;
  late PortfolioService pf;

  setUpAll(() => Hive.init(Directory.systemTemp.createTempSync('hive_test').path));

  setUp(() async {
    box = await Hive.openBox<dynamic>('t${DateTime.now().microsecondsSinceEpoch}');
    pf = PortfolioService(storage: StorageService.forBox(box));
  });

  test('buy deducts qty x ltp and averages cost', () {
    final start = pf.balance.value;
    pf.place(symbol: 'ITC', side: Side.buy, qty: 10, ltp: 46505);
    pf.place(symbol: 'ITC', side: Side.buy, qty: 10, ltp: 46515);
    expect(pf.balance.value, start - 20 * 46510);
    expect(pf.holdingOf('ITC')!.avgPrice, 46510);
  });

  test('selling all removes the holding', () {
    pf.place(symbol: 'TCS', side: Side.buy, qty: 2, ltp: 385000);
    pf.place(symbol: 'TCS', side: Side.sell, qty: 2, ltp: 386000);
    expect(pf.holdingOf('TCS'), isNull);
  });

  test('blocks overselling and overspending', () {
    expect(() => pf.place(symbol: 'SBIN', side: Side.sell, qty: 1, ltp: 79000),
        throwsA(isA<OrderException>()));
    expect(() => pf.place(symbol: 'TCS', side: Side.buy, qty: 100000, ltp: 385000),
        throwsA(isA<OrderException>()));
  });

  test('state survives a restart (reload from the same Hive box)', () async {
    pf.place(symbol: 'INFY', side: Side.buy, qty: 3, ltp: 152000);
    await box.flush();
    final reloaded = PortfolioService(storage: StorageService.forBox(box));
    expect(reloaded.balance.value, pf.balance.value);
    expect(reloaded.holdingOf('INFY')!.qty, 3);
    expect(reloaded.orders.length, 1);
  });

  test('quantity parsing', () {
    expect(parseQty('1.5').error, isNotNull);
    expect(parseQty('-3').error, isNotNull);
    expect(parseQty('0').error, isNotNull);
    expect(parseQty('7').qty, 7);
  });

  test('money formatting uses Indian grouping', () {
    expect(formatPaise(123456789), '₹12,34,567.89');
    expect(formatPaise(-5, sign: true), '-₹0.05');
  });
}
