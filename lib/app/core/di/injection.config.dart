// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:talker_flutter/talker_flutter.dart' as _i207;

import '../../data/providers/auth_provider.dart' as _i253;
import '../../data/providers/user_provider.dart' as _i754;
import '../../data/repositories/auth_repository.dart' as _i481;
import '../../data/repositories/user_repository.dart' as _i517;
import '../config/config_service.dart' as _i628;
import '../network/dio_client.dart' as _i667;
import '../services/logger_service.dart' as _i141;
import '../services/storage_service.dart' as _i306;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i207.Talker>(() => registerModule.talker);
    gh.lazySingleton<_i628.ConfigService>(() => _i628.ConfigService());
    gh.lazySingleton<_i481.AuthRepository>(() => _i481.AuthRepository());
    gh.lazySingleton<_i306.StorageService>(
        () => _i306.StorageService(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i667.DioClient>(() => _i667.DioClient(
          gh<_i207.Talker>(),
          gh<_i628.ConfigService>(),
        ));
    gh.lazySingleton<_i141.LoggerService>(
        () => _i141.LoggerService(gh<_i207.Talker>()));
    gh.lazySingleton<_i253.AuthProvider>(
        () => _i253.AuthProvider(gh<_i667.DioClient>()));
    gh.lazySingleton<_i754.UserProvider>(
        () => _i754.UserProvider(gh<_i667.DioClient>()));
    gh.lazySingleton<_i517.UserRepository>(
        () => _i517.UserRepository(gh<_i754.UserProvider>()));
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
