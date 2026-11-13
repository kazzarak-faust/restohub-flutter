class AttendanceModel {
  final String id;
  final String userId;
  final DateTime clockInTime;
  final DateTime? clockOutTime;
  final double latitude;
  final double longitude;
  final bool isWithinGeofence;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.clockInTime,
    this.clockOutTime,
    required this.latitude,
    required this.longitude,
    required this.isWithinGeofence,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      clockInTime: DateTime.parse(json['clock_in_time'] as String),
      clockOutTime: json['clock_out_time'] != null
          ? DateTime.parse(json['clock_out_time'] as String)
          : null,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isWithinGeofence: json['is_within_geofence'] as bool? ?? true,
    );
  }
}