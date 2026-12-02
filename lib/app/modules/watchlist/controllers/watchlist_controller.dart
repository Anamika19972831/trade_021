import 'dart:async';
import 'package:get/get.dart';
import 'package:trade_021/app/core/routes/app_routes.dart';
import 'package:trade_021/app/core/services/storage_service.dart';
import 'package:trade_021/app/data/models/stock.dart';
import 'package:trade_021/app/data/models/watchlist.dart';
import 'package:trade_021/app/modules/trade/models/trade_args.dart';

class WatchlistController extends GetxController {
  WatchlistController({StorageService? storage})
      : _storage = storage ?? Get.find<StorageService>();

  static const _key = 'watchlists';
  final StorageService _storage;

  final lists = <Watchlist>[].obs;
  final selectedId = RxnString();

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read<List<Watchlist>>(
        _key, (j) => (j as List).map(Watchlist.fromJson).toList());
    lists.assignAll(saved ??
        [
          Watchlist(
            id: _newId(),
            name: 'My watchlist',
            symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
          ),
        ]);
    selectedId.value = lists.isEmpty ? null : lists.first.id;
  }

  Watchlist? get selected {
    final id = selectedId.value;
    for (final l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  void select(String id) => selectedId.value = id;

  void create(String name) {
    final list = Watchlist(id: _newId(), name: _clean(name, 'Watchlist ${lists.length + 1}'));
    lists.add(list);
    selectedId.value = list.id;
    _commit();
  }

  void rename(String id, String name) {
    final list = _find(id);
    if (list == null) return;
    list.name = _clean(name, list.name);
    _commit();
  }

  void delete(String id) {
    lists.removeWhere((l) => l.id == id);
    if (selectedId.value == id) {
      selectedId.value = lists.isEmpty ? null : lists.first.id;
    }
    _commit();
  }

  void addSymbol(String id, String symbol) {
    final list = _find(id);
    if (list == null || list.symbols.contains(symbol) || !isKnownSymbol(symbol)) return;
    list.symbols.add(symbol);
    _commit();
  }

  void removeSymbol(String id, String symbol) {
    _find(id)?.symbols.remove(symbol);
    _commit();
  }

  void reorder(String id, int oldIndex, int newIndex) {
    final list = _find(id);
    if (list == null) return;
    if (newIndex > oldIndex) newIndex -= 1;
    list.symbols.insert(newIndex, list.symbols.removeAt(oldIndex));
    _commit();
  }

  void openTicket(String symbol) =>
      Get.toNamed(AppRoutes.trade, arguments: TradeArgs(symbol: symbol));

  Watchlist? _find(String id) {
    for (final l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  String _clean(String name, String fallback) {
    final t = name.trim();
    return t.isEmpty ? fallback : t;
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  /// Persist, then tell Obx widgets: watchlists are mutated in place, so the
  /// reactive list needs an explicit refresh.
  void _commit() {
    unawaited(_storage.write(_key, lists.map((l) => l.toJson()).toList()));
    lists.refresh();
  }
}
