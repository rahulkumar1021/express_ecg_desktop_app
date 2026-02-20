import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';
import '../../api/model/ecg_measurements_model.dart';
import '../../bloc/save_ecg/save_ecg_bloc.dart';
import '../../bloc/save_ecg/save_ecg_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_inkwell.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';
import '../common/container_decoration.dart';
import '../common/image_preview_dialog.dart';
import '../full_screen_error/full_screen_error.dart';
import '../home/home_screen.dart';

class SaveEcgScreen extends StatefulWidget {
  final Uint8List ecgImage;
  final PatientDataHive patientData;
  final List<String> rawEcg;
  final String deviceID;

  const SaveEcgScreen({
    super.key,
    required this.ecgImage,
    required this.patientData,
    required this.rawEcg, required this.deviceID,
  });

  @override
  State<SaveEcgScreen> createState() => _SaveEcgScreenState();
}

class _SaveEcgScreenState extends BaseState<SaveEcgBloc, SaveEcgScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitSaveEcgEvent(
        ecgImage: widget.ecgImage,
        patientData: widget.patientData,
        rawEcg: widget.rawEcg, deviceID: widget.deviceID));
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
      case AppRoutes.ecgImageDialog:
        final Uint8List ecgUImage = screen.data as Uint8List;
        showDialog(
            context: context,
            builder: (context) => ImagePreviewDialog(image: ecgUImage));
    }
  }
  bool get isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);



  @override
  Widget build(BuildContext context) {
    return BlocProvider<SaveEcgBloc>(
      create: (_) => bloc,
      child: BlocBuilder<SaveEcgBloc, SaveEcgData>(
        builder: (_, __) => Scaffold(
            backgroundColor: AppColors.grey,
            appBar: CommonAppBar(
              leading: InkWell(
                highlightColor: AppColors.transparent,
                child: Transform.scale(
                  scale: 0.3,
                  child: SvgPicture.asset(
                    Images.back,
                    colorFilter: const ColorFilter.mode(
                        AppColors.black, BlendMode.srcIn),
                  ),
                ),
                onTap: () => context.pop(true),
              ),
              title: AppLocalization.currentLocalization().previewECG,
              actions: [_ActionButtons(bloc: bloc), SizedBox(width: 2.w)],
            ),
            body: _MainContent(bloc: bloc, isMobile: isMobilePlatform)),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc, required this.isMobile});

  final SaveEcgBloc bloc;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return isMobile
            ? _MobileSaveEcgContent(bloc: bloc)
            : _WindowsSaveEcgContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!, onRetryTap: () {});
    }
  }
}

class _MobileSaveEcgContent extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MobileSaveEcgContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 1.h),
            _MobilePatientCard(bloc: bloc),
            SizedBox(height: 2.h),
            _MobileEcgGraphCard(bloc: bloc),
            SizedBox(height: 2.h),
            _MobileMeasurementsSection(bloc: bloc),
            SizedBox(height: 2.h),
            _MobileVitalsSection(bloc: bloc)
          ],
        ),
      ),
    );
  }
}

class _WindowsSaveEcgContent extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _WindowsSaveEcgContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PatientDetailsCard(bloc: bloc),
          SizedBox(height: 2.h),
          Expanded(child: _EcgGraphCard(bloc: bloc)),
        ],
      ),
    );
  }
}

class _MobilePatientCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MobilePatientCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final data = bloc.state.patientData;
    return Container(
      decoration: ContainerDecoration(
          radius: 1.5.h,
          backgroundColor: AppColors.white,
          borderColor: AppColors.grey),
      child: Padding(
        padding: EdgeInsets.all(2.h),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(0.5.h),
              decoration: ContainerDecoration(
                backgroundColor: AppColors.grey,
                radius: 1.h,
              ),
              child: Icon(
                Icons.person,
                size: 5.h,
                color: AppColors.primaryBlue1,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data.fName ?? ''} ${data.mName ?? ''} ${data.lName ?? ''}'
                        .trim(),
                    style: AppFontTextStyles.textStyleBold().copyWith(
                        fontSize: 15.sp, color: AppColors.regularTextColor),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                      '${data.age ?? ''} | ${data.genderName?.substring(0, 1) ?? ''}',
                      style: AppFontTextStyles.textStyleMedium().copyWith(
                          fontSize: 13.sp, color: AppColors.secondaryGrey3)),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: ContainerDecoration(
                  backgroundColor:
                      AppColors.primaryBlue1.withValues(alpha: 0.1),
                  radius: 1.h),
              child: Text(
                data.genderName ?? '',
                style: AppFontTextStyles.textStyleBold()
                    .copyWith(color: AppColors.primaryBlue1, fontSize: 13.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileEcgGraphCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MobileEcgGraphCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: () => bloc.add(ECGImageTapEvent(ecgImage: bloc.state.ecgImge)),
      child: Container(
        decoration: ContainerDecoration(
            radius: 1.5.h,
            backgroundColor: AppColors.white,
            borderColor: AppColors.grey.withValues(alpha: 0.3)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(1.5.h),
          child: Image.memory(
            bloc.state.ecgImge,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _MobileMeasurementsSection extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MobileMeasurementsSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final measurements = bloc.state.measurementsModel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Measurements',
          style: AppFontTextStyles.textStyleBold()
              .copyWith(fontSize: 15.sp, color: AppColors.regularTextColor),
        ),
        SizedBox(height: 1.5.h),
        _MobileMeasurementTile(
          label: AppLocalization.currentLocalization().hr,
          value: measurements![0].value.toString(),
          isFullWidth: true,
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().pr,
                value: measurements[1].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().qt,
                value: measurements[2].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().p,
                value: measurements[3].value.toString(),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().st,
                value: measurements[4].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().qtc,
                value: measurements[5].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().qrsDeg,
                value: measurements[6].value.toString(),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().rr,
                value: measurements[7].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().qrs,
                value: measurements[8].value.toString(),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: AppLocalization.currentLocalization().t,
                value: measurements[9].value.toString(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MobileMeasurementTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isFullWidth;

  const _MobileMeasurementTile({
    required this.label,
    required this.value,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
      decoration:
          ContainerDecoration(backgroundColor: AppColors.white, radius: 1.h),
      child: isFullWidth
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: 14.sp, color: AppColors.secondaryGrey3),
                ),
                Text(
                  value == '0.0' ? '0.0' : value,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: 15.sp, color: AppColors.regularTextColor),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: Platform.isWindows ? 11.sp : 12.sp,
                      color: AppColors.secondaryGrey3),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value == '0.0' ? '0.0' : value,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: Platform.isWindows ? 11.sp : 14.sp,
                      color: AppColors.regularTextColor),
                ),
              ],
            ),
    );
  }
}

class _MobileVitalsSection extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _MobileVitalsSection({required this.bloc});

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'Vitals',
          style: AppFontTextStyles.textStyleBold().copyWith(
              fontSize: Platform.isWindows ? 13.sp : 15.sp,
              color: AppColors.regularTextColor),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: _MobileMeasurementTile(
                label:
                    '${AppLocalization.currentLocalization().systolic} (mmHg)',
                value: bloc.state.patientData.systolic ?? '0',
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label:
                    '${AppLocalization.currentLocalization().diastolic} (mmHg)',
                value: bloc.state.patientData.diastolic ?? '0',
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _MobileMeasurementTile(
                label: '${AppLocalization.currentLocalization().spo2} (%)',
                value: bloc.state.patientData.spo2 ?? '0',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PatientDetailsCard extends StatelessWidget {
  final SaveEcgBloc bloc;

  const _PatientDetailsCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final data = bloc.state.patientData;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(flex: 4, child: _MobileVitalsSection(bloc: bloc)),
            SizedBox(width: 2.w),
            Flexible(
              flex: 2,
              child: Container(
                decoration: ContainerDecoration(
                    radius: 1.5.h,
                    backgroundColor: AppColors.grey,
                    borderColor: AppColors.primaryBlue1),
                child: Padding(
                  padding: EdgeInsets.all(1.5.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(1.h),
                        decoration: ContainerDecoration(
                          backgroundColor: AppColors.transparent,
                          borderColor: AppColors.primaryBlue1,
                          radius: 1.h,
                        ),
                        child: Icon(
                          Icons.person,
                          size: 4.h,
                          color: AppColors.primaryBlue1,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${data.fName ?? ''} ${data.mName ?? ''} ${data.lName ?? ''}'
                                  .trim(),
                              style: AppFontTextStyles.textStyleBold().copyWith(
                                  fontSize: 12.sp,
                                  color: AppColors.registeredPatientTextColor),
                            ),
                            Text(
                                '${AppLocalization.currentLocalization().age} ${data.age ?? ''}',
                                style: AppFontTextStyles.textStyleBold()
                                    .copyWith(fontSize: 10.sp))
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 1.h),
                        decoration: ContainerDecoration(
                            backgroundColor:
                                AppColors.primaryBlue1.withValues(alpha: 0.1),
                            radius: 1.5.h),
                        child: Text(
                          data.genderName ?? '',
                          style: AppFontTextStyles.textStyleBold().copyWith(
                              color: AppColors.primaryBlue1, fontSize: 11.sp),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.w),
        Text(
          'Measurements',
          style: AppFontTextStyles.textStyleBold()
              .copyWith(fontSize: 13.sp, color: AppColors.regularTextColor),
        ),
        SizedBox(height: 1.h),
        _MeasurementsCard(bloc: bloc)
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
          color: AppColors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(1.5.h)),
          child: Padding(
            padding: EdgeInsets.all(1.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalization.currentLocalization().ecgGraph,
                    style: AppFontTextStyles.textStyleBold()
                        .copyWith(fontSize: 12.sp)),
                SizedBox(height: 2.h),
                Container(
                  width: double.infinity,
                  decoration: ContainerDecoration(
                    borderColor: AppColors.white,
                    radius: 1.h,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(1.h),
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
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 9.w,
        childAspectRatio: 1.5,
        crossAxisSpacing: 1.5.w,
        mainAxisSpacing: 1.h,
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
      decoration:
          ContainerDecoration(backgroundColor: AppColors.white, radius: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
              child: Text(label,
                  style: AppFontTextStyles.textStyleMedium()
                      .copyWith(fontSize: 10.sp))),
          SizedBox(height: 0.5.h),
          Flexible(
            child: Text(value == '0.0' ? '0.0' : value,
                style: AppFontTextStyles.textStyleBold()
                    .copyWith(fontSize: 11.sp)),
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
        width: Platform.isWindows ? 15.w : 20.w,
        backgroundColor: AppColors.primaryBlue1,
        title: AppLocalization.currentLocalization().saveECG,
        suffixWidget: AppInkWell(
            onTap: () => bloc.add(SaveEcgTapEvent()),
            child: const Icon(
              Icons.save,
              color: AppColors.white,
            )),
        onTap: () => bloc.add(SaveEcgTapEvent()));
  }
}
