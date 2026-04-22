import 'dart:math' as math;

import 'package:injectable/injectable.dart';

@lazySingleton
class DistanceCalculator {
  const DistanceCalculator();

  double haversineMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    const earthRadiusMeters = 6371000;

    final deltaLat = _toRadians(endLat - startLat);
    final deltaLng = _toRadians(endLng - startLng);

    final a =
        math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(_toRadians(startLat)) *
            math.cos(_toRadians(endLat)) *
            math.sin(deltaLng / 2) *
            math.sin(deltaLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  double _toRadians(double degree) => degree * math.pi / 180;
}
