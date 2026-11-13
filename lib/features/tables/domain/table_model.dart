enum TableStatus { empty, occupied, waitingFood, readyToPay }

class TableModel {
  final String id;
  final String name;
  final String area;
  final int capacity;
  final TableStatus status;
  final String? currentOrderId;

  TableModel({
    required this.id,
    required this.name,
    required this.area,
    required this.capacity,
    required this.status,
    this.currentOrderId,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] as String,
      name: json['name'] as String,
      area: json['area'] as String? ?? 'Indoor',
      capacity: json['capacity'] as int? ?? 4,
      status: _parseStatus(json['status'] as String?),
      currentOrderId: json['current_order_id'] as String?,
    );
  }

  static TableStatus _parseStatus(String? status) {
    switch (status) {
      case 'occupied':
        return TableStatus.occupied;
      case 'waiting_food':
        return TableStatus.waitingFood;
      case 'ready_to_pay':
        return TableStatus.readyToPay;
      default:
        return TableStatus.empty;
    }
  }

  TableModel copyWith({
    TableStatus? status,
    String? currentOrderId,
  }) {
    return TableModel(
      id: id,
      name: name,
      area: area,
      capacity: capacity,
      status: status ?? this.status,
      currentOrderId: currentOrderId ?? this.currentOrderId,
    );
  }
}