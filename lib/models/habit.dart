import 'package:flutter/material.dart';

enum TrainType {
  steam,
  diesel,
  bullet,
  maglev,
  cyberpunk,
}

extension TrainTypeExtension on TrainType {
  String get name {
    switch (this) {
      case TrainType.steam:
        return 'Classic Steam';
      case TrainType.diesel:
        return 'Retro Diesel';
      case TrainType.bullet:
        return 'Shinkansen Bullet';
      case TrainType.maglev:
        return 'Apex Maglev';
      case TrainType.cyberpunk:
        return 'Cyber Rail';
    }
  }

  String get description {
    switch (this) {
      case TrainType.steam:
        return 'A nostalgic steam locomotive puffing glowing coals.';
      case TrainType.diesel:
        return 'A heavy-duty diesel freighter built for endurance.';
      case TrainType.bullet:
        return 'A sleek, aerodynamic speedster gliding on steel.';
      case TrainType.maglev:
        return 'A levitating, neon-lit supertrain of the near future.';
      case TrainType.cyberpunk:
        return 'A glowing, hacker-themed cargo hauler with hologram rails.';
    }
  }

  int get unlockStreakRequirement {
    switch (this) {
      case TrainType.steam:
        return 0; // Default
      case TrainType.diesel:
        return 3; // 3-day streak
      case TrainType.bullet:
        return 7; // 7-day streak
      case TrainType.maglev:
        return 14; // 14-day streak
      case TrainType.cyberpunk:
        return 30; // 30-day streak
    }
  }
}

class Habit {
  final String id;
  final String title;
  final String description;
  final String category;
  final Color primaryColor;
  final TrainType trainType;
  final String frequency; // 'daily', 'weekdays', 'weekends'
  final TimeOfDay? reminderTime;
  final DateTime createdAt;
  
  // History is stored as DateTimes normalized to local midnight
  final List<DateTime> completionHistory;
  
  int currentStreak;
  int bestStreak;
  DateTime? lastCompletedDate;

  Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.primaryColor,
    required this.trainType,
    required this.frequency,
    this.reminderTime,
    required this.createdAt,
    List<DateTime>? completionHistory,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastCompletedDate,
  }) : completionHistory = completionHistory ?? [];

  // Helper to normalize DateTime to date-only (midnight)
  static DateTime normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Check if habit is completed on a specific day
  bool isCompletedOn(DateTime date) {
    final normalized = normalizeDate(date);
    return completionHistory.any((d) => normalizeDate(d).isAtSameMomentAs(normalized));
  }

  // Check if completed today
  bool get isCompletedToday {
    return isCompletedOn(DateTime.now());
  }

  // Check if completed yesterday
  bool get isCompletedYesterday {
    return isCompletedOn(DateTime.now().subtract(const Duration(days: 1)));
  }

  // Check if the streak was broken (meaning it was not completed today AND not completed yesterday)
  bool get isStreakBroken {
    if (completionHistory.isEmpty) return false;
    final today = normalizeDate(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    
    // Find the latest completed date
    DateTime latest = completionHistory.reduce((a, b) => a.isAfter(b) ? a : b);
    latest = normalizeDate(latest);

    return latest.isBefore(yesterday) && latest.isBefore(today);
  }

  // Toggle completion for today
  void toggleToday() {
    final today = normalizeDate(DateTime.now());
    if (isCompletedToday) {
      // Remove today from history
      completionHistory.removeWhere((d) => normalizeDate(d).isAtSameMomentAs(today));
      recalculateStreak();
    } else {
      // Add today
      completionHistory.add(today);
      recalculateStreak();
    }
  }

  // Recalculate streak based on history
  void recalculateStreak() {
    if (completionHistory.isEmpty) {
      currentStreak = 0;
      lastCompletedDate = null;
      return;
    }

    // Sort history chronologically
    final sortedDates = completionHistory.map((d) => normalizeDate(d)).toList()..sort();
    lastCompletedDate = sortedDates.last;

    final today = normalizeDate(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    // If the latest completion is before yesterday, streak is 0
    if (lastCompletedDate!.isBefore(yesterday) && lastCompletedDate!.isBefore(today)) {
      currentStreak = 0;
    } else {
      // Walk backwards to count consecutive days
      int streakCount = 1;
      DateTime currentCheck = lastCompletedDate!;

      for (int i = sortedDates.length - 2; i >= 0; i--) {
        final prevDate = sortedDates[i];
        final difference = currentCheck.difference(prevDate).inDays;

        if (difference == 1) {
          streakCount++;
          currentCheck = prevDate;
        } else if (difference > 1) {
          // Streak broken at this point
          break;
        }
        // difference == 0 means duplicate entry, which we skip
      }
      currentStreak = streakCount;
    }

    // Update best streak
    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }
  }

  // Convert to JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'colorHex': primaryColor.value.toRadixString(16),
      'trainType': trainType.index,
      'frequency': frequency,
      'reminderTime': reminderTime != null ? '${reminderTime!.hour}:${reminderTime!.minute}' : null,
      'createdAt': createdAt.toIso8601String(),
      'completionHistory': completionHistory.map((d) => d.toIso8601String()).toList(),
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
    };
  }

  // Parse from JSON Map
  factory Habit.fromJson(Map<String, dynamic> json) {
    final String? reminderTimeStr = json['reminderTime'];
    TimeOfDay? reminder;
    if (reminderTimeStr != null) {
      final parts = reminderTimeStr.split(':');
      reminder = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    final colorVal = int.parse(json['colorHex'] ?? 'ff4a00e0', radix: 16);

    final historyList = (json['completionHistory'] as List?)
            ?.map((item) => DateTime.parse(item as String))
            .toList() ??
        [];

    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      category: json['category'] ?? 'fitness',
      primaryColor: Color(colorVal),
      trainType: TrainType.values[json['trainType'] ?? 0],
      frequency: json['frequency'] ?? 'daily',
      reminderTime: reminder,
      createdAt: DateTime.parse(json['createdAt']),
      completionHistory: historyList,
      currentStreak: json['currentStreak'] ?? 0,
      bestStreak: json['bestStreak'] ?? 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.parse(json['lastCompletedDate'])
          : null,
    );
  }
}
