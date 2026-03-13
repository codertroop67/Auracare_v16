import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/classes.dart';

class SettingsProvider with ChangeNotifier {
  double _countdownDuration = 10.0;
  List<EmergencyContact> _contacts = [];

  static const String _countdownKey = 'countdown_duration';
  static const String _contactsKey = 'emergency_contacts';

  SettingsProvider() {
    _loadCountdownDuration();
    _loadContacts();
  }

  double get countdownDuration => _countdownDuration;
  List<EmergencyContact> get contacts => _contacts;

  void _loadCountdownDuration() async {
    final prefs = await SharedPreferences.getInstance();
    _countdownDuration = prefs.getDouble(_countdownKey) ?? 10.0;
    notifyListeners();
  }

  void updateCountdownDuration(double newDuration) async {
    final prefs = await SharedPreferences.getInstance();
    _countdownDuration = newDuration;
    await prefs.setDouble(_countdownKey, newDuration);
    notifyListeners();
  }

  void _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsString = prefs.getString(_contactsKey);
    if (contactsString != null) {
      final List<dynamic> contactsJson = jsonDecode(contactsString);
      _contacts = contactsJson
          .map((json) => EmergencyContact.fromJson(json))
          .toList();
    }
    notifyListeners();
  }

  Future<void> addContact(EmergencyContact contact) async {
    _contacts.add(contact);
    await _saveContacts();
    notifyListeners();
  }

  Future<void> removeContact(EmergencyContact contact) async {
    _contacts.remove(contact);
    await _saveContacts();
    notifyListeners();
  }

  Future<void> _saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = _contacts.map((contact) => contact.toJson()).toList();
    await prefs.setString(_contactsKey, jsonEncode(contactsJson));
  }
}
