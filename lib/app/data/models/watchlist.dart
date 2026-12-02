import 'package:trade_021/app/data/models/stock.dart';

class Watchlist {
  Watchlist({required this.id, required this.name, List<String>? symbols})
      : symbols = symbols ?? [];
  final String id;
  String name;
  final List<String> symbols;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(dynamic j) => Watchlist(
        id: j['id'] as String,
        name: j['name'] as String,
        symbols: (j['symbols'] as List).cast<String>().where(isKnownSymbol).toList(),
      );
}
