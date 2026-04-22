import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

class PermissionResult {
  const PermissionResult({required this.granted, this.message});

  final bool granted;
  final String? message;
}

@lazySingleton
class DeviceLocationService {
  const DeviceLocationService();

  Future<PermissionResult> requestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const PermissionResult(
        granted: false,
        message: 'Location service is disabled. Please enable GPS and retry.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const PermissionResult(
        granted: false,
        message: 'Location permission denied. Tracking cannot start.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      return const PermissionResult(
        granted: false,
        message:
            'Location permission denied forever. Open app settings to allow it.',
      );
    }

    return const PermissionResult(granted: true);
  }

  Future<Position> currentPosition() {
    return _resolvePosition();
  }

  Future<Position> _resolvePosition() async {
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null) {
      return lastKnown;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 4),
      ),
    );
  }
}
