import 'package:flutter/material.dart';

class Language {
  final int id;
  final String name;
  final String flag;
  final Locale locale;

  Language(this.id, this.name, this.flag, this.locale);

  static List<Language> languageList() {
    return <Language>[
      Language(1, 'English', 'assets/images/us_flag.png', const Locale('en', 'US')),
      Language(2, 'Bahasa Malaysia', 'assets/images/malaysia_flag.png', const Locale('ms', 'MY')),
    ];
  }

  static List<Locale> get allLocales =>
      languageList().map((lang) => lang.locale).toList();
}

class EmergencyContact {
  final String name;
  final String phone;

  EmergencyContact({required this.name, required this.phone});

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json['name'] as String,
        phone: json['phone'] as String,
      );
}
