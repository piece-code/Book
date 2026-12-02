import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/adapters.dart';

class HiveHelper {
  static HiveHelper? _instance;

  HiveHelper._();

  static HiveHelper getInstance() {
    return _instance ??= HiveHelper._();
  }

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.openBox<String>(_searchHistory);
  }

  Future<void> addHistory(String query) async {
    final box = Hive.box<String>(_searchHistory);
    await box.add(query);
  }

  List<String> getAllHistory() {
    final box = Hive.box<String>(_searchHistory);
    return box.values.toList();
  }

  static const _searchHistory = 'search_history';
}