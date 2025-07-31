import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';


import '../../bloc/save_ecg/save_ecg_bloc.dart';
import '../../bloc/save_ecg/save_ecg_contract.dart';
import '../../core/utils/colors.dart';
import '../../localization/app_localization.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../full_screen_error/full_screen_error.dart';

class SaveEcgScreen extends StatefulWidget {
  final Uint8List ecgImage;
  const SaveEcgScreen({super.key, required this.ecgImage});

  @override
  State<SaveEcgScreen> createState() => _SaveEcgScreenState();
}

class _SaveEcgScreenState extends BaseState<SaveEcgBloc, SaveEcgScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitSaveEcgEvent(ecgImage: widget.ecgImage));
  }

  @override
  void onViewEvent(ViewAction event) async {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _buildHandleMessage(event as DisplayMessage);
    }
  }

  void _buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.showToast(AppToast(message: message ?? ''));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SaveEcgBloc>(
        create: (_) => bloc,
        child: BlocBuilder<SaveEcgBloc, SaveEcgData>(
            builder: (_, __) => Scaffold(
                backgroundColor: AppColors.backgroundColor,
                appBar: AppBar(
                    title:
                        Text(AppLocalization.currentLocalization().saveECG)),
                body: _MainContent(bloc: bloc))));
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final SaveEcgBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return _SaveEcgContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!, onRetryTap: () {});
    }
  }
}

class _SaveEcgContent extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _SaveEcgContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      bloc.state.ecgImge,
      width: double.infinity,
    );
  }
}
