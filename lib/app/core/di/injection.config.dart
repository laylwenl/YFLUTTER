// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../network/dio_client.dart' as _i667;
import '../services/logger_service.dart' as _i141;
import '../services/storage_service.dart' as _i306;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.singleton<_i306.StorageService>(() => _i306.StorageService());
    gh.lazySingleton<_i141.LoggerService>(() => _i141.LoggerService());
    gh.lazySingleton<_i667.DioClient>(
        () => _i667.DioClient(gh<_i141.LoggerService>()));
    return this;
  }
}
