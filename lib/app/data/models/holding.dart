/// [invested] is the total cost in paise, so no rounding drift accumulates;
/// the average price is derived from it.
class Holding {
  const Holding({required this.symbol, required this.qty, required this.invested});
  final String symbol;
  final int qty;
  final int invested;

  int get avgPrice => qty == 0 ? 0 : (invested / qty).round();

  Map<String, dynamic> toJson() =>
      {'symbol': symbol, 'qty': qty, 'invested': invested};

  factory Holding.fromJson(dynamic j) => Holding(
        symbol: j['symbol'] as String,
        qty: j['qty'] as int,
        invested: j['invested'] as int,
      );
}
