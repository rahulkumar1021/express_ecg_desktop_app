import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_svg/svg.dart';

import 'package:gap/gap.dart';

import '../../bloc/save_ecg/save_ecg_bloc.dart';
import '../../bloc/save_ecg/save_ecg_contract.dart';

import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';

import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';
import '../common/container_decoration.dart';
import '../full_screen_error/full_screen_error.dart';
import '../../api/model/ecg_measurements_model.dart';
import '../home/home_screen.dart';

class SaveEcgScreen extends StatefulWidget {
  final Uint8List ecgImage;
  final PatientDataHive patientData;
  final List<String> rawEcg;

  const SaveEcgScreen(
      {super.key, required this.ecgImage, required this.patientData, required this.rawEcg});

  @override
  State<SaveEcgScreen> createState() => _SaveEcgScreenState();
}

class _SaveEcgScreenState extends BaseState<SaveEcgBloc, SaveEcgScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitSaveEcgEvent(
        ecgImage: widget.ecgImage, patientData: widget.patientData, rawEcg: widget.rawEcg));
  }

  @override
  void onViewEvent(ViewAction event) async {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _buildHandleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        _buildHandleActionEvent(event as NavigateScreen);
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

  void _buildHandleActionEvent(NavigateScreen screen) {
    switch (screen.target) {
      case AppRoutes.homeScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
            settings: RouteSettings(name: screen.target),
            builder: (context) => const HomeScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SaveEcgBloc>(
      create: (_) => bloc,
      child: BlocBuilder<SaveEcgBloc, SaveEcgData>(
        builder: (_, __) => Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: CommonAppBar(
              leading: InkWell(
                highlightColor: AppColors.transparent,
                child: Transform.scale(
                  scale: 0.3,
                  child: SvgPicture.asset(Images.back,
                    colorFilter: const ColorFilter.mode(
                        AppColors.black, BlendMode.srcIn),
                  ),
                ),
                onTap: () => context.pop(true),
              ),
              title: AppLocalization.currentLocalization().saveECG,
              actions: [
                _ActionButtons(bloc: bloc),
                const Gap(Dimens.spaceLarge)
              ],
            ),
            body: _MainContent(bloc: bloc)),
      ),
    );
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
        return _SaveEcgWindowsContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!, onRetryTap: () {});
    }
  }
}

class _SaveEcgWindowsContent extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _SaveEcgWindowsContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.padding2xSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Gap(Dimens.space2xSmall),
          _PatientDetailsCard(bloc: bloc),
          const Gap(Dimens.space4xSmall),
          Expanded(child: _EcgGraphCard(bloc: bloc)),
        ],
      ),
    );
  }
}

class _PatientDetailsCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _PatientDetailsCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final data = bloc.state.patientData;
    return Row(
      children: [
        Flexible(
          child: Container(
            decoration: ContainerDecoration(
                radius: Dimens.spaceSmall,
                backgroundColor: AppColors.transparent,
                borderColor: AppColors.primaryBlue1),
            child: Padding(
              padding: const EdgeInsets.all(Dimens.spaceXSmall),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(Dimens.space4xSmall),
                    decoration: ContainerDecoration(
                      backgroundColor: AppColors.transparent,
                      borderColor: AppColors.primaryBlue1,
                      radius: Dimens.spaceSmall,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: Dimens.icon2xMedium,
                      color: AppColors.primaryBlue1,
                    ),
                  ),
                  const Gap(Dimens.spaceXMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${data.fName ?? ''} ${data.mName ?? ''} ${data.lName ?? ''}'
                              .trim(),
                          style: AppFontTextStyles.textStyleBold().copyWith(
                              fontSize: Dimens.fontSizeTwenty,
                              color: AppColors.registeredPatientTextColor),
                        ),
                        Text(
                            '${AppLocalization.currentLocalization().age} ${data.age ?? ''}',
                            style: AppFontTextStyles.textStyleBold())
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimens.spaceXMedium,
                        vertical: Dimens.spaceXSmall),
                    decoration: ContainerDecoration(
                        backgroundColor:
                            AppColors.primaryBlue2.withValues(alpha: 0.1),
                        radius: Dimens.radius3xMedium),
                    child: Text(
                      data.genderName ?? '',
                      style: AppFontTextStyles.textStyleBold().copyWith(
                          color: AppColors.primaryBlue1,
                          fontSize: Dimens.fontSizeSixteen),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(Dimens.spaceXSmall),
        Flexible(flex: 3, child: _MeasurementsCard(bloc: bloc))
      ],
    );
  }
}

class _EcgGraphCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _EcgGraphCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 1.1,
        child: Card(
          elevation: Dimens.space5xSmall,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimens.spaceSmall)),
          child: Padding(
            padding: const EdgeInsets.all(Dimens.paddingXSmall),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalization.currentLocalization().ecgGraph,
                    style: AppFontTextStyles.textStyleBold()),
                const Gap(Dimens.spaceXMedium),
                Container(
                  width: double.infinity,
                  decoration: ContainerDecoration(
                    borderColor: AppColors.grey,
                    radius: Dimens.spaceXSmall,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Dimens.space2xSmall),
                    child: Image.memory(
                      bloc.state.ecgImge,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasurementsCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MeasurementsCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final measurements = bloc.state.ecgMeasurements;

    return _MeasurementsGrid(measurements: measurements);
  }
}

class _MeasurementsGrid extends StatelessWidget {
  final EcgMeasurements measurements;

  const _MeasurementsGrid({required this.measurements});

  @override
  Widget build(BuildContext context) {
    final measurementItems = [
      _MeasurementItem(
          AppLocalization.currentLocalization().hr, measurements.hr.toString()),
      _MeasurementItem(
          AppLocalization.currentLocalization().pr, measurements.pr.toString()),
      _MeasurementItem(
          AppLocalization.currentLocalization().st, measurements.st.toString()),
      _MeasurementItem(
          AppLocalization.currentLocalization().rr, measurements.rr.toString()),
      _MeasurementItem(
          AppLocalization.currentLocalization().qt, measurements.qt.toString()),
      _MeasurementItem(AppLocalization.currentLocalization().qtc,
          measurements.qtc.toString()),
      _MeasurementItem(AppLocalization.currentLocalization().qrs,
          measurements.qrs.toString()),
      _MeasurementItem(AppLocalization.currentLocalization().p,
          measurements.pAxis.toString()),
      _MeasurementItem(AppLocalization.currentLocalization().qrsDeg,
          measurements.qrsAxis.toString()),
      _MeasurementItem(AppLocalization.currentLocalization().t,
          measurements.tAxis.toString()),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120, // Maximum width for each tile
        childAspectRatio: 1.5, // Adjust based on your content
        crossAxisSpacing: 25,
        mainAxisSpacing: 5,
      ),
      itemCount: measurementItems.length,
      itemBuilder: (context, index) {
        final item = measurementItems[index];
        return _MeasurementTile(
          label: item.label,
          value: item.value,
        );
      },
    );
  }
}

class _MeasurementItem {
  final String label;
  final String value;

  _MeasurementItem(this.label, this.value);
}

class _MeasurementTile extends StatelessWidget {
  final String label;
  final String value;

  const _MeasurementTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ContainerDecoration(
          backgroundColor: AppColors.grey, radius: Dimens.space2xSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
              child: Text(label, style: AppFontTextStyles.textStyleMedium())),
          const Gap(Dimens.space4xSmall),
          Flexible(
            child: Text(value == '0.0' ? '0.0' : value,
                style: AppFontTextStyles.textStyleBold()),
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _ActionButtons({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
        width: Dimens.containerXSmall,
        backgroundColor: AppColors.primaryBlue1,
        title: AppLocalization.currentLocalization().saveECG,
        onTap: () => bloc.add(SaveEcgTapEvent()));
  }
}
