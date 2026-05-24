enum EquipmentStatus { running, stopped, maintenance }

class EquipmentCreate {
  final String name;
  final String category;
  final EquipmentStatus status;

  const EquipmentCreate({
    required this.name,
    required this.category,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'status': status.name,
  };
}

class Equipment {
  final String id;
  final String name;
  final String category;
  final EquipmentStatus status;

  const Equipment({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) => Equipment(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    status: EquipmentStatus.values.byName(json['status'] as String),
  );

  Map<String, dynamic> toJson() => {
    // 'id': id,
    'name': name,
    'category': category,
    'status': status.name,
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
