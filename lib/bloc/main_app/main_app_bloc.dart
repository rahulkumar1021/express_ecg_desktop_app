import 'dart:io';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import '../../core/event_bus.dart';
import '../../core/utils/routes.dart';
import '../../service/main_app/user_service.dart';
import 'main_app_contract.dart';

class MainAppBloc extends BaseBloc<MainAppEvent, MainAppData> {
  MainAppBloc(this._eventBus, this._userService) : super(initState) {
    on<InitEvent>(_initEvent);
    on<DisposeEvent>(_disposeEvent);
    on<InActiveEvent>(_inActiveEvent);
    on<AppResumedEvent>(_appResumedEvent);
    on<UpdateMainAppState>((event, emit) => emit(event.state));
    _observeEventBus();
  }

  final EventBus _eventBus;
  final UserService _userService;

  static MainAppData get initState =>
      (MainAppDataBuilder()..state = ScreenState.loading).build();

  void _initEvent(_, __) async {
    // Wait a moment to ensure SharedPreferences is fully loaded
    await Future.delayed(const Duration(milliseconds: 100));

    // Always set isLoggedIn to false on app start (require re-login)
    await _userService.setIsLoggedIn(false);

    final isLoggedIn = _userService.isLoggedIn;

    printLog(message: '#### Init Event - isLoggedIn: $isLoggedIn');

    add(UpdateMainAppState(state.rebuild((u) => u
      ..isLoggedIn = isLoggedIn
      ..state = ScreenState.content)));
  }

  void _inActiveEvent(_, __) => printLog(message: 'App is Inactive');

  void _appResumedEvent(_, __) => _eventBus.sendEvent(AppResumedBusEvent());

  void _disposeEvent(_, __) async {
    // Clear login status when app is terminated
    await _userService.setIsLoggedIn(false);
    exit(0);
  }

  void _observeEventBus() =>
      _eventBus.events.listen(_handleBusEvents).bindToLifecycle(this);

  void _handleBusEvents(BusEvent it) async {
    switch (it.runtimeType) {
      case const (SignOutBusEvent):
        printLog(message: '#### SignOut Event Triggered');

        // Sign out the user
        await _userService.signOut();

        // Update the state FIRST to reflect logged out status
        add(UpdateMainAppState(state.rebuild((u) => u..isLoggedIn = false)));

        // Small delay to ensure state is updated
        await Future.delayed(const Duration(milliseconds: 50));

        // Then navigate to login screen
        dispatchViewEvent(NavigateScreen(AppRoutes.loginScreen));

        printLog(message: '#### After SignOut - isLoggedIn: ${_userService.isLoggedIn}');
    }
  }
}