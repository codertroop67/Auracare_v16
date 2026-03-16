import 'package:flutter/material.dart';
import 'package:myapp/models/reminder.dart';

class ReminderProvider with ChangeNotifier {
  final List<Reminder> _reminders = [];

  List<Reminder> get reminders => _reminders;

  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    notifyListeners();
  }

  void removeReminder(Reminder reminder) {
    _reminders.remove(reminder);
    notifyListeners();
  }
}
