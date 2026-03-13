import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/fall_event.dart';

class HistoryProvider with ChangeNotifier {
  List<FallEvent> _fallEvents = [];
  static const String _fallEventsKey = 'fall_events';

  HistoryProvider() {
    _loadFallEvents();
  }

  List<FallEvent> get fallEvents => _fallEvents;

  void _loadFallEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final fallEventsString = prefs.getString(_fallEventsKey);
    if (fallEventsString != null) {
      final List<dynamic> fallEventsJson = jsonDecode(fallEventsString);
      _fallEvents = fallEventsJson
          .map((json) => FallEvent.fromJson(json))
          .toList();
    }
    notifyListeners();
  }

  Future<void> addFallEvent(FallEvent event) async {
    _fallEvents.insert(0, event);
    await _saveFallEvents();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _fallEvents.clear();
    await _saveFallEvents();
    notifyListeners();
  }

  Future<void> _saveFallEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final fallEventsJson = _fallEvents.map((event) => event.toJson()).toList();
    await prefs.setString(_fallEventsKey, jsonEncode(fallEventsJson));
  }
}
