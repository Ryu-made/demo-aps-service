class EquipmentUtilization {
  final String name;
  final double utilization;

  const EquipmentUtilization({required this.name, required this.utilization});

  factory EquipmentUtilization.fromJson(Map<String, dynamic> json) =>
      EquipmentUtilization(
        name: json['name'] as String,
        utilization: (json['utilization'] as num).toDouble(),
      );
}

class DailyOrders {
  final String date;
  final int count;

  const DailyOrders({required this.date, required this.count});

  factory DailyOrders.fromJson(Map<String, dynamic> json) => DailyOrders(
        date: json['date'] as String,
        count: json['count'] as int,
      );
}

class ReportsSummary {
  final Map<String, int> orderStatusDistribution;
  final List<EquipmentUtilization> equipmentUtilization;
  final List<DailyOrders> dailyOrders;

  const ReportsSummary({
    required this.orderStatusDistribution,
    required this.equipmentUtilization,
    required this.dailyOrders,
  });

  factory ReportsSummary.fromJson(Map<String, dynamic> json) => ReportsSummary(
        orderStatusDistribution: (json['order_status_distribution']
                as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v as int)),
        equipmentUtilization: (json['equipment_utilization'] as List)
            .cast<Map<String, dynamic>>()
            .map(EquipmentUtilization.fromJson)
            .toList(),
        dailyOrders: (json['daily_orders'] as List)
            .cast<Map<String, dynamic>>()
            .map(DailyOrders.fromJson)
            .toList(),
      );
}
