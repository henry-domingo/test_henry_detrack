import 'package:equatable/equatable.dart';

class TargetDestination extends Equatable {
  const TargetDestination({
    required this.id,
    required this.targetLat,
    required this.targetLng,
  });

  final String id;
  final double targetLat;
  final double targetLng;

  @override
  List<Object> get props => [id, targetLat, targetLng];
}
