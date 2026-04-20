class AmbulanceVehicle {
  final String id;
  final String vehicleNumber;
  final String type; // Basic, Advanced, ICU, Neonatal
  final String driverName;
  final String driverPhone;
  final String status; // available, on_duty, maintenance
  final String? notes;

  const AmbulanceVehicle({
    required this.id,
    required this.vehicleNumber,
    required this.type,
    required this.driverName,
    required this.driverPhone,
    required this.status,
    this.notes,
  });

  factory AmbulanceVehicle.fromMap(String id, Map<String, dynamic> map) {
    return AmbulanceVehicle(
      id: id,
      vehicleNumber: map['vehicleNumber'] ?? '',
      type: map['type'] ?? 'Basic',
      driverName: map['driverName'] ?? '',
      driverPhone: map['driverPhone'] ?? '',
      status: map['status'] ?? 'available',
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() => {
    'vehicleNumber': vehicleNumber,
    'type': type,
    'driverName': driverName,
    'driverPhone': driverPhone,
    'status': status,
    'notes': notes ?? '',
  };
}
