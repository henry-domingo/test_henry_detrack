import 'package:injectable/injectable.dart';

import '../../domain/entities/location_point.dart';
import '../../domain/entities/target_destination.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/local/location_local_data_source.dart';
import '../datasources/remote/attraction_remote_data_source.dart';
import '../models/location_point_model.dart';

@LazySingleton(as: TrackingRepository)
class TrackingRepositoryImpl implements TrackingRepository {
  const TrackingRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  final LocationLocalDataSource localDataSource;
  final AttractionRemoteDataSource remoteDataSource;

  @override
  Future<TargetDestination> fetchNearestDestination() {
    return remoteDataSource.fetchNearestDestination();
  }

  @override
  Future<void> saveLocationPoint(LocationPoint point) {
    return localDataSource.insertPoint(
      LocationPointModel(
        timestamp: point.timestamp,
        latitude: point.latitude,
        longitude: point.longitude,
        distance: point.distance,
      ),
    );
  }

  @override
  Future<List<LocationPoint>> fetchAllLocationPoints() {
    return localDataSource.fetchPoints();
  }

  @override
  Future<void> clearAllLocationPoints() {
    return localDataSource.clearPoints();
  }
}
