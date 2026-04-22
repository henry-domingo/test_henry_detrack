import '../../domain/entities/location_point.dart';

class LocationPointModel extends LocationPoint {
  const LocationPointModel({
    required super.timestamp,
    required super.latitude,
    required super.longitude,
    required super.distance,
  });

  factory LocationPointModel.fromMap(Map<String, dynamic> map) {
    return LocationPointModel(
      timestamp: DateTime.parse(map['timestamp'] as String),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      distance: (map['distance'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
    };
  }
}
