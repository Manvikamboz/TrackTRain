import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class StorageService {
  static const String _keyHabits = 'track_train_habits';
  static const String _keyExp = 'track_train_exp';
  static const String _keyGold = 'track_train_gold';
  static const String _keyPurchasedThemes = 'track_train_purchased_themes';
  static const String _keyActiveTheme = 'track_train_active_theme';

  // Load all habits from local storage
  static Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyHabits);
    if (jsonStr == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((item) {
        final habit = Habit.fromJson(item as Map<String, dynamic>);
        // Run a streak check and recalculate on load to ensure accuracy
        habit.recalculateStreak();
        return habit;
      }).toList();
    } catch (e) {
      debugPrint('Error loading habits: $e');
      return [];
    }
  }

  // Save all habits to local storage
  static Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> jsonList = habits.map((h) => h.toJson()).toList();
    await prefs.setString(_keyHabits, jsonEncode(jsonList));
  }

  // Experience Points (EXP)
  static Future<int> getExp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyExp) ?? 0;
  }

  static Future<void> addExp(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyExp) ?? 0;
    await prefs.setInt(_keyExp, current + amount);
  }

  // Gold
  static Future<int> getGold() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyGold) ?? 0;
  }

  static Future<void> addGold(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyGold) ?? 0;
    await prefs.setInt(_keyGold, current + amount);
  }

  static Future<bool> spendGold(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyGold) ?? 0;
    if (current >= amount) {
      await prefs.setInt(_keyGold, current - amount);
      return true;
    }
    return false;
  }

  // Purchased Themes
  static Future<List<String>> getPurchasedThemes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyPurchasedThemes) ?? ['mountains'];
  }

  static Future<void> purchaseTheme(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyPurchasedThemes) ?? ['mountains'];
    if (!list.contains(themeId)) {
      list.add(themeId);
      await prefs.setStringList(_keyPurchasedThemes, list);
    }
  }

  // Active Theme
  static Future<String> getActiveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveTheme) ?? 'mountains';
  }

  static Future<void> setActiveTheme(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActiveTheme, themeId);
  }
}

// Global debug printing helper to avoid dart:developer import
void debugPrint(String message) {
  // ignore: avoid_print
  print('[TrackTrain] $message');
}
