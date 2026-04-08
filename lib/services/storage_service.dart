import 'package:hive_flutter/hive_flutter.dart';
import '../models/expiry_item.dart';

class StorageService {
  static const String _boxName = 'expiry_items';
  static const int _freeItemLimit = 10;
  late Box<ExpiryItem> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ItemCategoryAdapter());
    Hive.registerAdapter(ExpiryItemAdapter());
    _box = await Hive.openBox<ExpiryItem>(_boxName);
  }

  List<ExpiryItem> getAllItems() {
    return _box.values.toList()
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
  }

  bool get isAtFreeLimit => _box.length >= _freeItemLimit;

  int get itemCount => _box.length;

  Future<void> addItem(ExpiryItem item) async {
    await _box.put(item.id, item);
  }

  Future<void> updateItem(ExpiryItem item) async {
    await item.save();
  }

  Future<void> deleteItem(String id) async {
    await _box.delete(id);
  }

  List<ExpiryItem> getItemsByStatus(ExpiryStatus status) {
    return getAllItems().where((item) => item.status == status).toList();
  }

  List<ExpiryItem> getItemsByCategory(ItemCategory category) {
    return getAllItems().where((item) => item.category == category).toList();
  }
}
