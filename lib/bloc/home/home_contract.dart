import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../core/utils/enum.dart';

part 'home_contract.g.dart';

abstract class HomeData implements Built<HomeData, HomeDataBuilder> {
  factory HomeData([void Function(HomeDataBuilder) updates]) = _$HomeData;

  HomeData._();

  ScreenState get state;

  String? get errorMessage;

  String? get loggedInEmail;
}

abstract class HomeEvent {}

class InitHomeEvent extends HomeEvent {}

class LogoutConfirmationEvent extends HomeEvent {}

class LogoutEvent extends HomeEvent {}

class CheckWalletBalanceEvent extends HomeEvent {}

class ImageTappedEvent extends HomeEvent {}

class HomeContainerTapEvent extends HomeEvent {
  final HomeScreenContainer homeScreenContainerOption;

  HomeContainerTapEvent({required this.homeScreenContainerOption});
}

class UpdateHomeState extends HomeEvent {
  final HomeData state;

  UpdateHomeState(this.state);
}