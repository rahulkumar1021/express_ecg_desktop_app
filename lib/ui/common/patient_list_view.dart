import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:gap/gap.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/utils_import.dart';
import '../../service/hive/model/patient_data_hive.dart';
import 'app_inkwell.dart';
import 'container_decoration.dart';
import 'svg_icon.dart';

class PatientListView extends StatelessWidget {
  final List<PatientDataHive> patientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const PatientListView({
    super.key,
    required this.patientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimens.space2xSmall),
      child: SingleChildScrollView(
        child: Wrap(
          direction: Axis.horizontal,
          alignment: WrapAlignment.start,
          children: List.generate(
              patientData.length,
              (index) => patientData[index].isVisible
                  ? PatientDetailContainer(
                      offlinePatientData: patientData[index],
                      onPatientTap: onPatientTap,
                      onRemovePatient: onRemovePatient,
                      isRegisteredPatient: isRegisteredPatient,
                    )
                  : const SizedBox()),
        ),
      ),
    );
  }
}

class PatientDetailContainer extends StatelessWidget {
  final PatientDataHive offlinePatientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const PatientDetailContainer({
    super.key,
    required this.offlinePatientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: Dimension(context).percentWidth(Dimens.bottomSheetXSmall),
          margin: const EdgeInsets.all(Dimens.space2xSmall),
          decoration: ContainerDecoration(
              radius: Dimens.radiusXSmall,
              borderColor: AppColors.registeredPatientContainerColor),
          child: ContainerTopView(
            offlinePatientData: offlinePatientData,
            onPatientTap: onPatientTap,
            onRemovePatient: onRemovePatient,
            isRegisteredPatient: isRegisteredPatient,
          ),
        ),
        Visibility(
          visible: !isRegisteredPatient,
          child: Positioned(
            top: -14,
            right: -14,
            child: IconButton(
              splashColor: AppColors.transparent,
              icon: const Icon(
                Icons.cancel_outlined,
                color: AppColors.primaryBlue1,
              ),
              onPressed: () => onRemovePatient(offlinePatientData),
            ),
          ),
        ),
      ],
    );
  }
}

class ContainerTopView extends StatelessWidget {
  final PatientDataHive offlinePatientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const ContainerTopView({
    super.key,
    required this.offlinePatientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: () => onPatientTap(offlinePatientData),
      child: Padding(
        padding: const EdgeInsets.all(Dimens.spaceSmall),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const AppSvgIcon(
                      Images.groupIcon,
                      width: Dimens.padding4xMedium,
                      height: Dimens.padding4xMedium,
                    ),
                    const Gap(Dimens.space3xSmall),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${offlinePatientData.fName} ${offlinePatientData.lName}',
                            style: AppFontTextStyles.textStyleMedium().copyWith(
                                fontSize: Dimens.fontSizeSixteen,
                                overflow: TextOverflow.visible),
                          ),
                          Text(
                            '${offlinePatientData.genderName} | ${offlinePatientData.age}',
                            style: AppFontTextStyles.textStyleMedium().copyWith(
                                fontSize: Dimens.fontSizeTwelve,
                                color: AppColors.registeredPatientTextColor,
                                overflow: TextOverflow.visible),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(
                color: AppColors.dividerColor,
                thickness: Dimens.dividerThicknessXSmall,
              ),
              isRegisteredPatient
                  ? IconButton(
                      icon: const Icon(
                        Icons.cancel_outlined,
                        color: AppColors.primaryBlue1,
                      ),
                      onPressed: () => onRemovePatient(offlinePatientData),
                    )
                  : Text(AppDateUtils().formatDateString(
                      offlinePatientData.dateTime.toString())),
            ],
          ),
        ),
      ),
    );
  }
}
