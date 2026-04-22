import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'presentation/cubit/tracking_cubit.dart';
import 'presentation/pages/tracking_page.dart';

class DetrackApp extends StatelessWidget {
  const DetrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrackingCubit>.value(
      value: getIt<TrackingCubit>(),
      child: MaterialApp(
        title: 'Detrack Tracker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const TrackingPage(),
      ),
    );
  }
}
