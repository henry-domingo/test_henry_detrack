import '../../domain/entities/target_destination.dart';

class TargetDestinationModel extends TargetDestination {
  const TargetDestinationModel({
    required super.id,
    required super.targetLat,
    required super.targetLng,
  });

  factory TargetDestinationModel.fromJson(Map<String, dynamic> json) {
    return TargetDestinationModel(
      id: json['id'] as String,
      targetLat: (json['target_lat'] as num).toDouble(),
      targetLng: (json['target_lng'] as num).toDouble(),
    );
  }
}
