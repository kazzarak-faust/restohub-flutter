enum TicketStatus { received, cooking, ready }

class TicketItemModel {
  final String id;
  final String name;
  final int quantity;
  final String? notes;

  TicketItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    this.notes,
  });

  factory TicketItemModel.fromJson(Map<String, dynamic> json) {
    return TicketItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      notes: json['notes'] as String?,
    );
  }
}

class TicketModel {
  final String id;
  final String orderId;
  final String tableName;
  final String station;
  final TicketStatus status;
  final DateTime createdAt;
  final List<TicketItemModel> items;

  TicketModel({
    required this.id,
    required this.orderId,
    required this.tableName,
    required this.station,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  int get elapsedMinutes => DateTime.now().difference(createdAt).inMinutes;

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      tableName: json['table_name'] as String? ?? 'Takeaway',
      station: json['station'] as String? ?? 'Dapur Utama',
      status: _parseStatus(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      items: (json['items'] as List)
          .map((item) => TicketItemModel.fromJson(item))
          .toList(),
    );
  }

  static TicketStatus _parseStatus(String? status) {
    switch (status) {
      case 'cooking':
        return TicketStatus.cooking;
      case 'ready':
        return TicketStatus.ready;
      default:
        return TicketStatus.received;
    }
  }

  TicketModel copyWith({TicketStatus? status}) {
    return TicketModel(
      id: id,
      orderId: orderId,
      tableName: tableName,
      station: station,
      status: status ?? this.status,
      createdAt: createdAt,
      items: items,
    );
  }
}