import 'package:flutter/material.dart';
import '../domain/shift_model.dart';

class ShiftScheduleScreen extends StatelessWidget {
  const ShiftScheduleScreen({super.key});

  List<ShiftModel> _getDummyShifts() {
    return [
      ShiftModel(dayName: 'Senin', dateStr: '02 Nov', shiftName: 'Shift Pagi', timeRange: '08:00 - 16:00'),
      ShiftModel(dayName: 'Selasa', dateStr: '03 Nov', shiftName: 'Shift Pagi', timeRange: '08:00 - 16:00', isToday: true),
      ShiftModel(dayName: 'Rabu', dateStr: '04 Nov', shiftName: 'Shift Sore', timeRange: '15:00 - 23:00'),
      ShiftModel(dayName: 'Kamis', dateStr: '05 Nov', shiftName: 'OFF (LIBUR)', timeRange: '-'),
      ShiftModel(dayName: 'Jumat', dateStr: '06 Nov', shiftName: 'Shift Sore', timeRange: '15:00 - 23:00'),
      ShiftModel(dayName: 'Sabtu', dateStr: '07 Nov', shiftName: 'Shift Pagi', timeRange: '08:00 - 16:00'),
      ShiftModel(dayName: 'Minggu', dateStr: '08 Nov', shiftName: 'Shift Pagi', timeRange: '08:00 - 16:00'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final shifts = _getDummyShifts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('JADWAL SHIFT MINGGU INI'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shifts.length,
        itemBuilder: (context, index) {
          final shift = shifts[index];
          final isOff = shift.shiftName.contains('OFF');

          return Card(
            elevation: shift.isToday ? 3 : 1,
            color: shift.isToday ? Colors.deepOrange.shade50 : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: shift.isToday
                  ? const BorderSide(color: Colors.deepOrange, width: 2)
                  : BorderSide.none,
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isOff ? Colors.grey.shade300 : Colors.deepOrange.shade100,
                child: Icon(
                  isOff ? Icons.weekend : Icons.schedule,
                  color: isOff ? Colors.grey : Colors.deepOrange,
                ),
              ),
              title: Row(
                children: [
                  Text('${shift.dayName}, ${shift.dateStr}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (shift.isToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.deepOrange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('HARI INI',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
              subtitle: Text(shift.shiftName),
              trailing: Text(
                shift.timeRange,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOff ? Colors.grey : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}