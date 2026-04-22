// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:flutter_detrack_henryjr/core/di/app_module.dart' as _i578;
import 'package:flutter_detrack_henryjr/core/utils/distance_calculator.dart'
    as _i115;
import 'package:flutter_detrack_henryjr/data/datasources/local/location_local_data_source.dart'
    as _i995;
import 'package:flutter_detrack_henryjr/data/datasources/remote/attraction_remote_data_source.dart'
    as _i443;
import 'package:flutter_detrack_henryjr/data/repositories/tracking_repository_impl.dart'
    as _i1058;
import 'package:flutter_detrack_henryjr/data/services/device_location_service.dart'
    as _i257;
import 'package:flutter_detrack_henryjr/domain/repositories/tracking_repository.dart'
    as _i146;
import 'package:flutter_detrack_henryjr/presentation/cubit/tracking_cubit.dart'
    as _i706;
import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.lazySingleton<_i519.Client>(() => appModule.httpClient);
    gh.lazySingleton<_i115.DistanceCalculator>(
      () => const _i115.DistanceCalculator(),
    );
    gh.lazySingleton<_i995.LocationLocalDataSource>(
      () => _i995.LocationLocalDataSource(),
    );
    gh.lazySingleton<_i257.DeviceLocationService>(
      () => const _i257.DeviceLocationService(),
    );
    gh.lazySingleton<_i443.AttractionRemoteDataSource>(
      () => _i443.AttractionRemoteDataSource(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i146.TrackingRepository>(
      () => _i1058.TrackingRepositoryImpl(
        localDataSource: gh<_i995.LocationLocalDataSource>(),
        remoteDataSource: gh<_i443.AttractionRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i706.TrackingCubit>(
      () => _i706.TrackingCubit(
        repository: gh<_i146.TrackingRepository>(),
        locationService: gh<_i257.DeviceLocationService>(),
        distanceCalculator: gh<_i115.DistanceCalculator>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i578.AppModule {}
