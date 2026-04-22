import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/di/injection.dart';
import '../cubit/tracking_cubit.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage>
    with WidgetsBindingObserver {
  static const _filterOptions = [5, 10, 15, 20];
  static final _timestampFormat = DateFormat('MMM d, yyyy h:mm:ss a');
  static final _wholeNumberFormat = NumberFormat.decimalPattern();
  static final _oneDecimalFormat = NumberFormat.decimalPatternDigits(
    decimalDigits: 1,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = getIt<TrackingCubit>();
    final isForeground = state == AppLifecycleState.resumed;

    if (!isForeground && cubit.state.isTracking) {
      cubit.stop();
    }

    cubit.lifecycleChanged(isForeground);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingCubit, TrackingState>(
      listenWhen: (previous, current) =>
          previous.message != current.message && current.message != null,
      listener: (context, state) {
        final text = state.message;
        if (text == null || text.isEmpty) {
          return;
        }

        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(text)));

        getIt<TrackingCubit>().clearMessage();
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detrack Foreground Tracker')),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.topCenter,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: state.isBusy
                            ? null
                            : () {
                                if (state.isTracking) {
                                  getIt<TrackingCubit>().stop();
                                  return;
                                }

                                getIt<TrackingCubit>().start();
                              },
                        icon: Icon(
                          state.isTracking
                              ? Icons.stop_circle
                              : Icons.play_arrow,
                        ),
                        label: Text(
                          state.isTracking ? 'Stop Tracking' : 'Start Tracking',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed:
                            state.isBusy ||
                                state.isTracking ||
                                state.points.isEmpty
                            ? null
                            : () {
                                getIt<TrackingCubit>().clear();
                              },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Clear Points'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (state.target != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      child: ListTile(
                        title: Text('Destination ID: ${state.target!.id}'),
                        subtitle: Text(
                          'Lat: ${state.target!.targetLat.toStringAsFixed(6)}, '
                          'Lng: ${state.target!.targetLng.toStringAsFixed(6)}',
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      const Text('Most recent:'),
                      const SizedBox(width: 12),
                      DropdownButton<int>(
                        value: state.filterLimit,
                        items: _filterOptions
                            .map(
                              (limit) => DropdownMenuItem<int>(
                                value: limit,
                                child: Text('$limit'),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          getIt<TrackingCubit>().changeFilter(value);
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.filteredPoints.isEmpty
                      ? const Center(
                          child: Text('No readings yet. Press Start Tracking.'),
                        )
                      : ListView.separated(
                          itemCount: state.filteredPoints.length,
                          separatorBuilder: (_, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final point = state.filteredPoints[index];

                            return ListTile(
                              title: Text(
                                _timestampFormat.format(point.timestamp),
                              ),
                              subtitle: Text(
                                'Lat: ${point.latitude.toStringAsFixed(6)}, '
                                'Lng: ${point.longitude.toStringAsFixed(6)}',
                              ),
                              trailing: Text(
                                _formatDistance(point.distance),
                                textAlign: TextAlign.end,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      final kilometers = meters / 1000;
      return '${_oneDecimalFormat.format(kilometers)} km';
    }

    return '${_wholeNumberFormat.format(meters.round())} m';
  }
}
