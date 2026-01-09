import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/core/event_bus.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:loop_page_view/loop_page_view.dart';
import '../../core/event_bus.dart';
import '../../core/utils/enum.dart';
import '../../core/utils/images.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/transition_duration.dart';
import 'home_contract.dart';

class HomeBloc extends BaseBloc<HomeEvent, HomeData> {
  HomeBloc(this._eventBus) : super(initState) {
    on<InitHomeEvent>(_initHomeTabScreenEvent);
    on<TimerStartEvent>(_timerStartEvent);
    on<ImageTappedEvent>(_imageTappedEvent);
    on<CurrentIndexEvent>(_currentIndexEvent);
    on<LogoutConfirmationEvent>(_logoutConfirmationEvent);
    on<LogoutEvent>(_logoutEvent);
    on<HomeContainerTapEvent>(_homeContainerTapEvent);
    on<RegisterPatientTapEvent>(_registerPatientTapEvent);
    on<DisposeEvent>(_disposeEvent);
    on<TimerDisposeEvent>(_timerDisposeEvent);
    on<UpdateHomeState>((event, emit) => emit(event.state));
  }

  static HomeData get initState => (HomeDataBuilder()
        ..state = ScreenState.loading
        ..currentIndex = 0
        ..scrollController?.jumpToPage(0)
        ..scrollController = LoopPageController(
          initialPage: 0,
          scrollMode: LoopScrollMode.forwards,
          activationMode: LoopActivationMode.immediate,
        )
        ..errorMessage = '')
      .build();

  final EventBus _eventBus;

  final sliderItems = [
    SliderItem(index: 0, imagePath: Images.homePageSlider1),
    SliderItem(index: 1, imagePath: Images.homePageSlider2),
  ];

  void _initHomeTabScreenEvent(_, __) {
    final Timer timer = _startTimer();
    add(
      UpdateHomeState(
        state.rebuild(
          (u) => u
            ..state = ScreenState.content
            ..currentIndex = 0
            ..timer = timer
            ..scrollController = LoopPageController(
              initialPage: 0,
              scrollMode: LoopScrollMode.forwards,
              activationMode: LoopActivationMode.immediate,
            ),
        ),
      ),
    );
  }

  void _timerStartEvent(_, __) {
    final Timer timer = _startTimer();
    add(UpdateHomeState(
      state.rebuild((u) => u..timer = timer),
    ));
  }

  Timer _startTimer() {
    Timer timer = Timer.periodic(TransitionDuration.ultimateSlow, (timer) {
      final newCurrentIndex = (state.currentIndex < sliderItems.length - 1) ? state.currentIndex + 1 : 0;
      state.scrollController?.animateToPage(
        newCurrentIndex,
        duration: TransitionDuration.verySlow,
        curve: Curves.easeInOut,
      );
      add(UpdateHomeState(state.rebuild((u) => u.currentIndex = newCurrentIndex)));
    });
    return timer;
  }

  void _logoutConfirmationEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.logoutConfirmationDialog));

  void _logoutEvent(_, __) => _eventBus.sendEvent(SignOutBusEvent());

  void _imageTappedEvent(_, __) => dispatchViewEvent(NavigateScreen(AppRoutes.poweredBy));

  void _currentIndexEvent(CurrentIndexEvent event, __) =>
      add(UpdateHomeState(state.rebuild((u) => u..currentIndex = event.index)));

  void _registerPatientTapEvent(_, __) => dispatchViewEvent(NavigateScreen(AppRoutes.registerPatientScreen));

  void _homeContainerTapEvent(HomeContainerTapEvent event, __) {
    switch (event.homeScreenContainerOption) {
      case HomeScreenContainer.captureECG:
        dispatchViewEvent(NavigateScreen(AppRoutes.captureECGScreen));
      case HomeScreenContainer.patients:
        dispatchViewEvent(NavigateScreen(AppRoutes.patientsReportsScreen));
    }
  }

  void _timerDisposeEvent(_, __) => state.timer?.cancel();

  void _disposeEvent(_, __) {
    state.timer?.cancel();
    state.scrollController?.dispose();
  }
}
