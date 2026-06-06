class VehicleModel {
  final int    id;
  final String plate;
  final String name;
  final String internalNum;
  final double odometer;
  final String status;
  final String nextService;
  final String lastChecklist;

  const VehicleModel({
    required this.id,
    required this.plate,
    required this.name,
    required this.internalNum,
    required this.odometer,
    required this.status,
    required this.nextService,
    required this.lastChecklist,
  });

  bool get isOperative {
    final s = status.toLowerCase();
    return !s.contains('manten') && !s.contains('fuera') && (id != 0 || s.isEmpty);
  }

  String get formattedOdometer {
    if (odometer <= 0) return '---';
    return '${odometer.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')} km';
  }

  String get shortLastCheck =>
      lastChecklist.length >= 5 ? lastChecklist.substring(0, 5) : (lastChecklist.isNotEmpty ? lastChecklist : '---');
}
