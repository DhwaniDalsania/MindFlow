import 'dart:convert';
import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final String priority;

  TaskModel({required this.title, required this.priority});

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      title: json['title'] ?? '',
      priority: json['priority'] ?? 'Medium',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'priority': priority,
      };
}

@HiveType(typeId: 1)
class PlanResult {
  @HiveField(0)
  final List<TaskModel> tasks;

  @HiveField(1)
  final List<String> plan;

  @HiveField(2)
  final String insight;

  PlanResult({
    required this.tasks,
    required this.plan,
    required this.insight,
  });

  factory PlanResult.fromJson(Map<String, dynamic> json) {
    return PlanResult(
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((t) => TaskModel.fromJson(t))
          .toList(),
      plan: (json['plan'] as List<dynamic>? ?? [])
          .map((s) => s.toString())
          .toList(),
      insight: json['insight'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'plan': plan,
        'insight': insight,
      };

  String toJsonString() => jsonEncode(toJson());

  static PlanResult fromJsonString(String s) =>
      PlanResult.fromJson(jsonDecode(s));
}

enum ToneMode { supportive, strict, brutal, predict, storm }

extension ToneModeExtension on ToneMode {
  String get label {
    switch (this) {
      case ToneMode.supportive:
        return 'Supportive';
      case ToneMode.strict:
        return 'Strict';
      case ToneMode.brutal:
        return 'Brutal';
      case ToneMode.predict:
        return 'Predict';
      case ToneMode.storm:
        return 'Storm';
    }
  }

  String get emoji {
    switch (this) {
      case ToneMode.supportive:
        return '🌙';
      case ToneMode.strict:
        return '⚡';
      case ToneMode.brutal:
        return '🌑';
      case ToneMode.predict:
        return '☄️';
      case ToneMode.storm:
        return '⚡';
    }
  }

  String get systemPrompt {
    switch (this) {
      case ToneMode.supportive:
        return 'Tone: Be supportive, calm, and encouraging.';
      case ToneMode.strict:
        return 'Tone: Be strict and direct. Push the user to take action.';
      case ToneMode.brutal:
        return 'Tone: Be slightly sarcastic and brutally honest but not offensive.';
      case ToneMode.predict:
        return 'Tone: Be wildly creative, unconventional, and electrifying. Break the rules of conventional planning.';
      case ToneMode.storm:
        return 'Tone: Be intense, high-energy, and boundary-pushing. Unleash the storm.';
    }
  }
}
