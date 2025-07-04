import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

class SignOutBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is SignOutBusEvent;
  }
}

class AppResumedBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is AppResumedBusEvent;
  }
}

class SetDefaultHeadersBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is SetDefaultHeadersBusEvent;
  }
}

class ChangeCareProviderBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is ChangeCareProviderBusEvent;
  }
}

class ChangePasswordBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is ChangePasswordBusEvent;
  }
}

class CareProviderChangeBusEvent extends BusEvent {
  @override
  // ignore: hash_and_equals, avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is CareProviderChangeBusEvent;
  }
}
