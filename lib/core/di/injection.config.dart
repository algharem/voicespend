// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../data/repositories/settings_repository_impl.dart' as _i622;
import '../../features/settings/domain/repositories/settings_repository.dart'
    as _i674;
import '../services/logger_service.dart' as _i141;
import '../services/notification_service.dart' as _i941;

// initializes the registration of main-scope dependencies inside of GetIt
_i174.GetIt $initGetIt(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) {
  final gh = _i526.GetItHelper(
    getIt,
    environment,
    environmentFilter,
  );
  gh.singleton<_i941.NotificationService>(() => _i941.NotificationService());
  gh.singleton<_i141.AppLogger>(() => _i141.AppLogger());
  gh.factory<_i674.SettingsRepository>(
      () => _i622.SettingsRepositoryImpl(gh<_i141.AppLogger>()));
  return getIt;
}
