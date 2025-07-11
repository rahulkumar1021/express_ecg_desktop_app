import 'dart:async';

import 'package:flutter/material.dart';
import 'package:loop_page_view/loop_page_view.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import '../../core/utils/transition_duration.dart';
import '../../core/utils/utils_import.dart';
import 'home_contract.dart';

class HomeBloc extends BaseBloc<HomeEvent, HomeData> {
  HomeBloc() : super(initState) {
    on<InitHomeEvent>(_initHomeTabScreenEvent);
    on<TimerStartEvent>(_timerStartEvent);
    on<ImageTappedEvent>(_imageTappedEvent);
    on<CurrentIndexEvent>(_currentIndexEvent);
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
      final newCurrentIndex = (state.currentIndex < sliderItems.length - 1)
          ? state.currentIndex + 1
          : 0;
      state.scrollController?.animateToPage(
        newCurrentIndex,
        duration: TransitionDuration.verySlow,
        curve: Curves.easeInOut,
      );
      add(UpdateHomeState(
          state.rebuild((u) => u.currentIndex = newCurrentIndex)));
    });
    return timer;
  }

  void _imageTappedEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.poweredBy));

  void _currentIndexEvent(CurrentIndexEvent event, __) =>
      add(UpdateHomeState(state.rebuild((u) => u..currentIndex = event.index)));

  void _registerPatientTapEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.registerPatientScreen));

  void _homeContainerTapEvent(HomeContainerTapEvent event, __) {
    switch (event.homeScreenContainerOption) {
      case HomeScreenContainer.captureECG:
        dispatchViewEvent(NavigateScreen(AppRoutes.captureECGScreen));
        break;
      case HomeScreenContainer.patients:
        dispatchViewEvent(NavigateScreen(AppRoutes.patientsReportsScreen));
        break;
    }
  }

  void _timerDisposeEvent(_, __) => state.timer?.cancel();

  void _disposeEvent(_, __) {
    state.timer?.cancel();
    state.scrollController?.dispose();
  }
}
