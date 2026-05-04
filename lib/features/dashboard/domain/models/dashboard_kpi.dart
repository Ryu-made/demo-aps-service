class DashboardKpi {
  final int totalOrders;
  final int inProgress;
  final int delayed;
  final double equipmentUtilization;

  const DashboardKpi({
    required this.totalOrders,
    required this.inProgress,
    required this.delayed,
    required this.equipmentUtilization,
  });

  factory DashboardKpi.fromJson(Map<String, dynamic> json) => DashboardKpi(
        totalOrders: json['total_orders'] as int,
        inProgress: json['in_progress'] as int,
        delayed: json['delayed'] as int,
        equipmentUtilization: (json['equipment_utilization'] as num).toDouble(),
      );
}
