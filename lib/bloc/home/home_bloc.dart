import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/event_bus.dart';
import '../../core/utils/enum.dart';
import '../../core/utils/routes.dart';
import 'home_contract.dart';

class HomeBloc extends BaseBloc<HomeEvent, HomeData> {
  HomeBloc(this._eventBus) : super(initState) {
    on<InitHomeEvent>(_initHomeTabScreenEvent);
    on<ImageTappedEvent>(_imageTappedEvent);
    on<LogoutConfirmationEvent>(_logoutConfirmationEvent);
    on<LogoutEvent>(_logoutEvent);
    on<HomeContainerTapEvent>(_homeContainerTapEvent);
    on<UpdateHomeState>((event, emit) => emit(event.state));
  }

  static HomeData get initState => (HomeDataBuilder()
        ..state = ScreenState.loading
        ..errorMessage = '')
      .build();

  final EventBus _eventBus;

  void _initHomeTabScreenEvent(_, __) => add(
        UpdateHomeState(
          state.rebuild((u) => u..state = ScreenState.content),
        ),
      );

  void _logoutConfirmationEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.logoutConfirmationDialog));

  void _logoutEvent(_, __) => _eventBus.sendEvent(SignOutBusEvent());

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
