enum OrderStatus { scheduled, inProgress, completed, delayed }

extension OrderStatusJson on OrderStatus {
  static OrderStatus fromString(String s) => switch (s) {
    'scheduled' => OrderStatus.scheduled,
    'inProgress' => OrderStatus.inProgress,
    'completed' => OrderStatus.completed,
    'delayed' => OrderStatus.delayed,
    _ => OrderStatus.scheduled,
  };

  String toJson() => name;
}

class Order {
  const Order({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.status,
  });

  final String id;
  final String itemName;
  final int quantity;
  final OrderStatus status;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    itemName: json['item_name'] as String,
    quantity: json['quantity'] as int,
    status: OrderStatusJson.fromString(json['status'] as String),
  );

  Map<String, dynamic> toJson() => {
    'item_name': itemName,
    'quantity': quantity,
    'status': status.toJson(),
  };
}
