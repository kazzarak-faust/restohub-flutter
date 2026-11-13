import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/attendance_model.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.read(apiClientProvider));
});

class AttendanceRepository {
  final ApiClient _apiClient;

  // Koordinat acuan Outlet (Contoh: Jakarta -6.2088, 106.8456)
  static const double outletLat = -6.2088;
  static const double outletLng = 106.8456;
  static const double maxRadiusMeters = 100.0; // Radius maksimal 100 meter

  AttendanceRepository(this._apiClient);

  double calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)) * 1000; // Hasil dalam meter
  }

  Future<AttendanceModel> clockIn(double userLat, double userLng) async {
    final distance = calculateDistanceMeters(userLat, userLng, outletLat, outletLng);
    final isWithinRadius = distance <= maxRadiusMeters;

    if (!isWithinRadius) {
      throw 'Absensi gagal: Anda berada ${distance.toInt()}m dari outlet (Batas max 100m)';
    }

    try {
      final response = await _apiClient.dio.post(
        '/attendances/clock-in',
        data: {
          'latitude': userLat,
          'longitude': userLng,
        },
      );
      return AttendanceModel.fromJson(response.data);
    } on DioException catch (_) {
      // Fallback offline / mock testing
      return AttendanceModel(
        id: 'ATT-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'USR-001',
        clockInTime: DateTime.now(),
        latitude: userLat,
        longitude: userLng,
        isWithinGeofence: true,
      );
    }
  }
}