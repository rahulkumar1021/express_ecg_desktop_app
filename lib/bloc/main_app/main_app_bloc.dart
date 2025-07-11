import 'dart:io';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import '../../core/event_bus.dart';
import 'main_app_contract.dart';

class MainAppBloc extends BaseBloc<MainAppEvent, MainAppData> {
  MainAppBloc(this._eventBus) : super(initState) {
    on<InitEvent>(_initEvent);
    on<DisposeEvent>(_disposeEvent);
    on<InActiveEvent>(_inActiveEvent);
    on<AppResumedEvent>(_appResumedEvent);
    on<UpdateMainAppState>((event, emit) => emit(event.state));
  }

  final EventBus _eventBus;

  static MainAppData get initState =>
      (MainAppDataBuilder()..state = ScreenState.content).build();

  void _initEvent(_, __) => add(UpdateMainAppState(
      state.rebuild((updates) => updates..state = ScreenState.content)));

  void _inActiveEvent(_, __) => printLog(message: 'App is Inactive');

  void _appResumedEvent(_, __) => _eventBus.sendEvent(AppResumedBusEvent());

  void _disposeEvent(_, __) => exit(0);
}
