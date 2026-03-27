import 'package:flutter/material.dart';

enum ReminderType { medication, appointment, toComeAgain }

enum MedicationFrequency { once, twice, thrice }

enum HealthCheckType { blood_pressure, blood_sugar, heart_rate, weight }

class Reminder {
  final String title;
  final String? description;
  final DateTime startDate;
  final List<TimeOfDay> times;
  final ReminderType type;
  final String? medication;
  final MedicationFrequency? frequency;
  final bool isRecurring;
  final String? doctorName;
  final DateTime? appointmentDate;
  final TimeOfDay? appointmentTime;
  final String? clinicOrHospitalName;
  final String? location;
  final List<String>? reminderAlerts;
  final HealthCheckType? healthCheckType;
  final String? followUpPeriod; // e.g., "2"
  final String? followUpDuration; // e.g., "weeks"


  Reminder({
    required this.title,
    this.description,
    required this.startDate,
    required this.times,
    required this.type,
    this.medication,
    this.frequency,
    this.isRecurring = false,
    this.doctorName,
    this.appointmentDate,
    this.appointmentTime,
    this.clinicOrHospitalName,
    this.location,
    this.reminderAlerts,
    this.healthCheckType,
    this.followUpPeriod,
    this.followUpDuration,
  });
}
