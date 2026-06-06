class DriverModel {
  final int    userId;
  final int    employeeId;
  final String name;

  const DriverModel({
    required this.userId,
    required this.employeeId,
    required this.name,
  });

  String get firstName => name.split(' ').first;
}
