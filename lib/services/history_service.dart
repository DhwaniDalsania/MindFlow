import 'package:hive_flutter/hive_flutter.dart';
import '../models/history_entry.dart';
import '../models/task_model.dart';

class HistoryService {
  static const _boxName = 'chronicles';

  static Box<HistoryEntry> get _box => Hive.box<HistoryEntry>(_boxName);

  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<HistoryEntry>(_boxName);
    }
  }

  static Future<void> saveEntry({
    required String inputText,
    required ToneMode tone,
    required PlanResult result,
    bool stormMode = false,
  }) async {
    final entry = HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      tone: tone.name,
      inputText: inputText,
      planResultJson: result.toJsonString(),
      stormMode: stormMode,
    );
    await _box.put(entry.id, entry);
  }

  static List<HistoryEntry> getAllEntries() {
    final entries = _box.values.toList();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  static Future<void> deleteEntry(String id) async {
    await _box.delete(id);
  }

  static Future<void> clearAll() async {
    await _box.clear();
  }

  static int get count => _box.length;
}
