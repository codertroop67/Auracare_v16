class FallEvent {
  final DateTime date;
  final String status;
  final double? latitude;
  final double? longitude;

  FallEvent({
    required this.date,
    required this.status,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'status': status,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory FallEvent.fromJson(Map<String, dynamic> json) => FallEvent(
        date: DateTime.parse(json['date']),
        status: json['status'],
        latitude: json['latitude'],
        longitude: json['longitude'],
      );
}
