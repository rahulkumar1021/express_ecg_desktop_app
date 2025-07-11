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
      ..registerSingleton((c) => UserService(c<PreferenceStore>()))
      ..registerFactory((c) => MainAppBloc(c<EventBus>()))
      ..registerFactory((c) => FullScreenErrorBloc(c<NetworkInfoImpl>()));
  }
}
