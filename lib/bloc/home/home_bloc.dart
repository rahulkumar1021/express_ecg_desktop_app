import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/event_bus.dart';
import '../../core/utils/enum.dart';
import '../../core/utils/routes.dart';
import '../../service/hive/hive_service.dart';
import 'home_contract.dart';

class HomeBloc extends BaseBloc<HomeEvent, HomeData> {
  HomeBloc(this._eventBus, this._hiveService) : super(initState) {
    on<InitHomeEvent>(_initHomeTabScreenEvent);
    on<ImageTappedEvent>(_imageTappedEvent);
    on<LogoutConfirmationEvent>(_logoutConfirmationEvent);
    on<LogoutEvent>(_logoutEvent);
    on<HomeContainerTapEvent>(_homeContainerTapEvent);
    on<UpdateHomeState>((event, emit) => emit(event.state));
  }

  static HomeData get initState => (HomeDataBuilder()
        ..state = ScreenState.loading
        ..errorMessage = ''
        ..loggedInEmail = '')
      .build();

  final EventBus _eventBus;
  final HiveService _hiveService;

  void _initHomeTabScreenEvent(_, __) => add(
        UpdateHomeState(
          state.rebuild(
            (u) => u
              ..state = ScreenState.content
              ..loggedInEmail = _hiveService.currentLoggedInEmail ?? '',
          ),
        ),
      );

  void _logoutConfirmationEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.logoutConfirmationDialog));

  void _logoutEvent(_, __) {
    _hiveService.clearLoggedInUser();
    _eventBus.sendEvent(SignOutBusEvent());
  }

  void _imageTappedEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.poweredBy));

  void _homeContainerTapEvent(HomeContainerTapEvent event, __) {
    switch (event.homeScreenContainerOption) {
      case HomeScreenContainer.registration:
        dispatchViewEvent(NavigateScreen(AppRoutes.registerPatientScreen));
      case HomeScreenContainer.captureECG:
        dispatchViewEvent(NavigateScreen(AppRoutes.captureECGScreen));
      case HomeScreenContainer.patients:
        dispatchViewEvent(NavigateScreen(AppRoutes.patientsReportsScreen));
    }
  }
}
