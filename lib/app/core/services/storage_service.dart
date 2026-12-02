import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Hive-backed local storage. Values are plain Hive types (int / Map / List),
/// so no code generation or type adapters are needed. Corrupt data is treated
/// as "nothing saved" instead of crashing on launch.
class StorageService extends GetxService {
  StorageService();

  /// For tests: wrap an already-open box.
  StorageService.forBox(Box<dynamic> box) : _box = box;

  late final Box<dynamic> _box;

  Future<StorageService> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>('trade021');
    return this;
  }

  T? read<T>(String key, T Function(dynamic value) parse) {
    try {
      final raw = _box.get(key);
      if (raw == null) return null;
      return parse(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object value) => _box.put(key, value);
}
