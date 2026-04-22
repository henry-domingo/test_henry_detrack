part of 'tracking_cubit.dart';

class TrackingState extends Equatable {
  const TrackingState({
    required this.isTracking,
    required this.isForeground,
    required this.isBusy,
    required this.points,
    required this.filterLimit,
    this.target,
    this.message,
  });

  factory TrackingState.initial() {
    return const TrackingState(
      isTracking: false,
      isForeground: true,
      isBusy: false,
      points: [],
      filterLimit: 5,
    );
  }

  final bool isTracking;
  final bool isForeground;
  final bool isBusy;
  final List<LocationPoint> points;
  final int filterLimit;
  final TargetDestination? target;
  final String? message;

  List<LocationPoint> get filteredPoints {
    return points.take(filterLimit).toList(growable: false);
  }

  TrackingState copyWith({
    bool? isTracking,
    bool? isForeground,
    bool? isBusy,
    List<LocationPoint>? points,
    int? filterLimit,
    TargetDestination? target,
    String? message,
    bool clearMessage = false,
  }) {
    return TrackingState(
      isTracking: isTracking ?? this.isTracking,
      isForeground: isForeground ?? this.isForeground,
      isBusy: isBusy ?? this.isBusy,
      points: points ?? this.points,
      filterLimit: filterLimit ?? this.filterLimit,
      target: target ?? this.target,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [
    isTracking,
    isForeground,
    isBusy,
    points,
    filterLimit,
    target,
    message,
  ];
}
