import 'dart:async';

import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:loop_page_view/loop_page_view.dart';

import '../../core/utils/enum.dart';

part 'home_contract.g.dart';

abstract class HomeData implements Built<HomeData, HomeDataBuilder> {
  factory HomeData([void Function(HomeDataBuilder) updates]) = _$HomeData;

  HomeData._();

  ScreenState get state;

  Timer? get timer;

  int get currentIndex;

  LoopPageController? get scrollController;

  String? get errorMessage;
}

abstract class HomeEvent {}

class SliderItem extends HomeEvent {
  final int index;
  final String imagePath;

  SliderItem({required this.index, required this.imagePath});
}

class InitHomeEvent extends HomeEvent {}

class TimerStartEvent extends HomeEvent {}

class CheckWalletBalanceEvent extends HomeEvent {}

class ImageTappedEvent extends HomeEvent {
  final SliderItem sliderItem;

  ImageTappedEvent({required this.sliderItem});
}

class CurrentIndexEvent extends HomeEvent {
  final int index;

  CurrentIndexEvent({required this.index});
}

class HomeContainerTapEvent extends HomeEvent {
  final HomeScreenContainer homeScreenContainerOption;

  HomeContainerTapEvent({required this.homeScreenContainerOption});
}

class RegisterPatientTapEvent extends HomeEvent {}

class DisposeEvent extends HomeEvent {}

class TimerDisposeEvent extends HomeEvent {}

class UpdateHomeState extends HomeEvent {
  final HomeData state;

  UpdateHomeState(this.state);
}
