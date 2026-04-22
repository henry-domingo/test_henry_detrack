import 'package:equatable/equatable.dart';

class LocationPoint extends Equatable {
  const LocationPoint({
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.distance,
  });

  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double distance;

  @override
  List<Object> get props => [timestamp, latitude, longitude, distance];
}
