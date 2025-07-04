// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'injector.dart';

// **************************************************************************
// KiwiInjectorGenerator
// **************************************************************************

class _$Injector extends Injector {
  @override
  void _registerCache() {
    final KiwiContainer container = KiwiContainer();
    container.registerSingleton((c) => PreferenceStore());
  }

  @override
  void _registerMiscModules() {}
  @override
  void _registerApis() {
    final KiwiContainer container = KiwiContainer();
    container.registerSingleton((c) => UserApi(c<RestApiClient>()));
  }

  @override
  void _registerServices() {}
  @override
  void _registerBlocProviders() {
    final KiwiContainer container = KiwiContainer();
    container
      ..registerSingleton((c) => SecureStorageService())
      ..registerSingleton((c) => LoginService(c<UserApi>(), c<UserService>()))
      ..registerSingleton((c) => UserService(c<PreferenceStore>()))
      ..registerFactory(
          (c) => LoginBloc(c<LoginService>(), c<SecureStorageService>()))
      ..registerFactory((c) =>
          MainAppBloc(c<EventBus>(), c<BaseArchController>(), c<UserService>()))
      ..registerFactory((c) => FullScreenErrorBloc(c<NetworkInfoImpl>()));
  }
}
