import '../entities/location_point.dart';
import '../entities/target_destination.dart';

abstract class TrackingRepository {
  Future<TargetDestination> fetchNearestDestination();
  Future<void> saveLocationPoint(LocationPoint point);
  Future<List<LocationPoint>> fetchAllLocationPoints();
  Future<void> clearAllLocationPoints();
}
