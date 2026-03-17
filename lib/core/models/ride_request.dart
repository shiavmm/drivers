class RideRequest {
  final String id;
  final String passengerId;
  final String? driverId;
  final String mode;
  final String status;
  final String originName;
  final String destinationName;
  final DateTime scheduledAt;
  final DateTime createdAt;
  final String? passengerName;

  RideRequest({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.mode,
    required this.status,
    required this.originName,
    required this.destinationName,
    required this.scheduledAt,
    required this.createdAt,
    this.passengerName,
  });

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'],
      passengerId: json['passenger_id'],
      driverId: json['driver_id'],
      mode: json['mode'],
      status: json['status'],
      originName: json['origin_name'] ?? 'Unknown',
      destinationName: json['destination_name'] ?? 'Unknown',
      scheduledAt: DateTime.parse(json['scheduled_at']),
      createdAt: DateTime.parse(json['created_at']),
      passengerName: json['profiles']?['full_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'passenger_id': passengerId,
      'driver_id': driverId,
      'mode': mode,
      'status': status,
      'origin_name': originName,
      'destination_name': destinationName,
      'scheduled_at': scheduledAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
