class ScheduleEntryCreate {
  final String orderId;
  final String equipmentId;
  final DateTime startTime;
  final DateTime endTime;
  final String itemName;

  const ScheduleEntryCreate({
    required this.orderId,
    required this.equipmentId,
    required this.startTime,
    required this.endTime,
    required this.itemName,
  });

  Map<String, dynamic> toJson() => {
    'order_id': orderId,
    'equipment_id': equipmentId,
    'start_time': startTime.toIso8601String(),
    'end_time': endTime.toIso8601String(),
    'item_name': itemName,
  };
}

class ScheduleEntry {
  final String id;
  final String orderId;
  final String equipmentId;
  final DateTime startTime;
  final DateTime endTime;
  final String itemName;

  const ScheduleEntry({
    required this.id,
    required this.orderId,
    required this.equipmentId,
    required this.startTime,
    required this.endTime,
    required this.itemName,
  });

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
    id: json['id'] as String,
    orderId: json['order_id'] as String,
    equipmentId: json['equipment_id'] as String,
    startTime: DateTime.parse(json['start_time'] as String),
    endTime: DateTime.parse(json['end_time'] as String),
    itemName: json['item_name'] as String,
  );

  Map<String, dynamic> toJson() => {
    // 'id': id,
    'order_id': orderId,
    'equipment_id': equipmentId,
    'start_time': startTime.toIso8601String(),
    'end_time': endTime.toIso8601String(),
    'item_name': itemName,
  };

  ScheduleEntry copyWith({
    String? id,
    String? orderId,
    String? equipmentId,
    DateTime? startTime,
    DateTime? endTime,
    String? itemName,
  }) => ScheduleEntry(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    equipmentId: equipmentId ?? this.equipmentId,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    itemName: itemName ?? this.itemName,
  );
}
