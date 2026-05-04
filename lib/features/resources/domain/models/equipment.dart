enum EquipmentStatus { running, stopped, maintenance }

extension EquipmentStatusJson on EquipmentStatus {
  static EquipmentStatus fromString(String s) => switch (s) {
    'running' => EquipmentStatus.running,
    'stopped' => EquipmentStatus.stopped,
    'maintenance' => EquipmentStatus.maintenance,
    _ => EquipmentStatus.stopped,
  };

  String toJson() => name;
}

class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
  });

  final String id;
  final String name;
  final String category;
  final EquipmentStatus status;

  factory Equipment.fromJson(Map<String, dynamic> json) => Equipment(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    status: EquipmentStatusJson.fromString(json['status'] as String),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'status': status.toJson(),
  };

  Equipment copyWith({
    String? id,
    String? name,
    String? category,
    EquipmentStatus? status,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'Equipment(id: $id, name: $name, category: $category, status: $status)';
  }
}
