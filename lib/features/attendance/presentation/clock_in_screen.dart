import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_model.dart';
import 'shift_schedule_screen.dart';

class ClockInScreen extends ConsumerStatefulWidget {
  const ClockInScreen({super.key});

  @override
  ConsumerState<ClockInScreen> createState() => _ClockInScreenState();
}

class _ClockInScreenState extends ConsumerState<ClockInScreen> {
  bool _isLoading = false;
  AttendanceModel? _lastAttendance;
  String? _errorMessage;
  bool _hasSelfie = false;

  double _currentLat = -6.2088;
  double _currentLng = 106.8456;

  void _takeSelfieMock() {
    setState(() {
      _hasSelfie = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Foto Selfie Terambil!'), backgroundColor: Colors.blue),
    );
  }

  void _handleClockIn() async {
    if (!_hasSelfie) {
      setState(() => _errorMessage = 'Wajib mengambil foto selfie sebelum Clock-In!');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final result = await repo.clockIn(_currentLat, _currentLng);
      setState(() {
        _lastAttendance = result;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Absensi Masuk Berhasil! Selamat Bekerja.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ABSENSI GEOLOCATION'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Jadwal Shift',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShiftScheduleScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Preview Kamera Selfie Mock
            Center(
              child: GestureDetector(
                onTap: _takeSelfieMock,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _hasSelfie ? Colors.green : Colors.deepOrange,
                      width: 3,
                    ),
                  ),
                  child: _hasSelfie
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 48),
                      SizedBox(height: 4),
                      Text('Selfie Ready', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  )
                      : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, size: 40, color: Colors.deepOrange),
                      SizedBox(height: 4),
                      Text('Ambil Selfie', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.location_on, size: 40, color: Colors.deepOrange),
                    const SizedBox(height: 8),
                    const Text('Validasi Radius Outlet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Posisi GPS: $_currentLat, $_currentLng', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 8),
                    Chip(
                      label: const Text('Radius Maksimal: 100 meter'),
                      backgroundColor: Colors.deepOrange.shade50,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            if (_lastAttendance != null)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    const Text('Status Hari Ini: HADIR', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    Text('Waktu Masuk: ${_lastAttendance!.clockInTime.hour}:${_lastAttendance!.clockInTime.minute.toString().padLeft(2, '0')} WIB'),
                  ],
                ),
              ),
            ElevatedButton.icon(
              icon: const Icon(Icons.fingerprint, size: 28),
              label: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('CLOCK-IN SEKARANG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              onPressed: _isLoading ? null : _handleClockIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}