class ShiftModel {
  final String dayName;
  final String dateStr;
  final String shiftName; // Shift Pagi / Shift Sore / Off
  final String timeRange;
  final bool isToday;

  ShiftModel({
    required this.dayName,
    required this.dateStr,
    required this.shiftName,
    required this.timeRange,
    this.isToday = false,
  });
}