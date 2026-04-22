import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/utils/distance_calculator.dart';
import '../../data/services/device_location_service.dart';
import '../../domain/entities/location_point.dart';
import '../../domain/entities/target_destination.dart';
import '../../domain/repositories/tracking_repository.dart';

part 'tracking_state.dart';

@lazySingleton
class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit({
    required TrackingRepository repository,
    required DeviceLocationService locationService,
    required DistanceCalculator distanceCalculator,
  }) : _repository = repository,
       _locationService = locationService,
       _distanceCalculator = distanceCalculator,
       super(TrackingState.initial()) {
    load();
  }

  final TrackingRepository _repository;
  final DeviceLocationService _locationService;
  final DistanceCalculator _distanceCalculator;

  Timer? _timer;
  TargetDestination? _destination;

  Future<void> load() async {
    final points = await _repository.fetchAllLocationPoints();
    emit(state.copyWith(points: points));
  }

  Future<void> start() async {
    if (state.isTracking) {
      return;
    }

    emit(state.copyWith(isBusy: true, clearMessage: true));

    try {
      final permission = await _locationService.requestPermission();
      if (!permission.granted) {
        emit(
          state.copyWith(
            isBusy: false,
            message: permission.message ?? 'Location permission is required.',
          ),
        );
        return;
      }

      _destination = await _repository.fetchNearestDestination();

      emit(
        state.copyWith(
          isTracking: true,
          isBusy: false,
          target: _destination,
          message: 'Tracking started. Destination loaded from cloud function.',
        ),
      );

      if (state.isForeground) {
        _startTimer();
        await tick();
      }
    } catch (exception) {
      debugPrint('Error starting tracking: $exception');
      emit(
        state.copyWith(
          isBusy: false,
          message: 'Unable to start tracking. Please try again.',
        ),
      );
    }
  }

  Future<void> stop() async {
    if (!state.isTracking) {
      return;
    }

    _timer?.cancel();
    _timer = null;

    final points = await _repository.fetchAllLocationPoints();
    emit(
      state.copyWith(
        isTracking: false,
        points: points,
        message: 'Tracking stopped. Collected ${points.length} points.',
      ),
    );
  }

  Future<void> clear() async {
    final totalPoints = state.points.length;
    await _repository.clearAllLocationPoints();

    emit(
      state.copyWith(
        points: const [],
        message:
            'Cleared $totalPoints collection point${totalPoints == 1 ? '' : 's'}.',
      ),
    );
  }

  Future<void> tick() async {
    if (!state.isTracking || !state.isForeground || _destination == null) {
      return;
    }

    try {
      final current = await _locationService.currentPosition();

      final distance = _distanceCalculator.haversineMeters(
        startLat: current.latitude,
        startLng: current.longitude,
        endLat: _destination!.targetLat,
        endLng: _destination!.targetLng,
      );

      final point = LocationPoint(
        timestamp: DateTime.now(),
        latitude: current.latitude,
        longitude: current.longitude,
        distance: distance,
      );

      await _repository.saveLocationPoint(point);
      final points = await _repository.fetchAllLocationPoints();
      emit(state.copyWith(points: points));
    } catch (_) {
      emit(
        state.copyWith(
          message: 'Failed to get current location. Retrying on next interval.',
        ),
      );
    }
  }

  Future<void> lifecycleChanged(bool isForeground) async {
    emit(state.copyWith(isForeground: isForeground));

    if (!state.isTracking) {
      return;
    }

    if (isForeground) {
      _startTimer();
      await tick();
      return;
    }

    _timer?.cancel();
    _timer = null;
  }

  void changeFilter(int limit) {
    emit(state.copyWith(filterLimit: limit));
  }

  void clearMessage() {
    emit(state.copyWith(clearMessage: true));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => tick());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
