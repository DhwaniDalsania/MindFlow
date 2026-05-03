import 'package:hive/hive.dart';

part 'history_entry.g.dart';

@HiveType(typeId: 2)
class HistoryEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String tone; // ToneMode.name

  @HiveField(3)
  final String inputText;

  @HiveField(4)
  final String planResultJson; // PlanResult serialized as JSON string

  @HiveField(5)
  final bool stormMode;

  HistoryEntry({
    required this.id,
    required this.timestamp,
    required this.tone,
    required this.inputText,
    required this.planResultJson,
    this.stormMode = false,
  });
}
