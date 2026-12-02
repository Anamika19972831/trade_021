enum Side { buy, sell }

class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.qty,
    required this.price,
    required this.time,
  });
  final String id;
  final String symbol;
  final Side side;
  final int qty;
  final int price; // paise, LTP at submission
  final DateTime time;

  int get value => qty * price;

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'qty': qty,
        'price': price,
        'time': time.millisecondsSinceEpoch,
      };

  factory Order.fromJson(dynamic j) => Order(
        id: j['id'] as String,
        symbol: j['symbol'] as String,
        side: Side.values.byName(j['side'] as String),
        qty: j['qty'] as int,
        price: j['price'] as int,
        time: DateTime.fromMillisecondsSinceEpoch(j['time'] as int),
      );
}
