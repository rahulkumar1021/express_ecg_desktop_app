
import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import 'save_ecg_contract.dart';

class SaveEcgBloc extends BaseBloc<SaveEcgEvent, SaveEcgData> {
  SaveEcgBloc() : super(initState) {
    on<InitSaveEcgEvent>(_initSaveEcgEvent);
    on<UpdateSaveEcgState>((event, emit) => emit(event.state));
  }

  static SaveEcgData get initState => (SaveEcgDataBuilder()
        ..state = ScreenState.loading
        ..ecgImge = Uint8List(0)
        ..errorMessage = '')
      .build();

  void _initSaveEcgEvent(InitSaveEcgEvent event, __) =>
      add(UpdateSaveEcgState(state.rebuild((u) => u
        ..ecgImge = event.ecgImage
        ..state = ScreenState.content)));
}
